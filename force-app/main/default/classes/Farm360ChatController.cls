/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Site chat: forwards a farmer's message to the Farm360 Assistant agent (custom invocable action
 * generateAiAgentResponse/Farm360_Assistant) and returns the agent's reply text and session id.
 *
 * without sharing: called by the public site guest user. This class reads and returns no records; it only
 * relays text. The agent's own actions run as the agent user and enforce their own checks (case lookups
 * need case number AND phone).
 */
public without sharing class Farm360ChatController {
    public static final String AGENT_NAME = 'Farm360_Assistant';
    public static final String SORRY = 'Sorry, Farm360 cannot reply right now. Please try again in a minute.';
    private static final Integer MAX_LEN = 1000;
    private static final Pattern SESSION_ID = Pattern.compile('[A-Za-z0-9-]{8,64}');

    public class ChatReply {
        @AuraEnabled
        public Boolean ok = false;
        @AuraEnabled
        public String sessionId;
        @AuraEnabled
        public String reply;
    }

    /** Seam for tests: the real agent can't be invoked from an Apex test. */
    public interface Gateway {
        Map<String, Object> send(String message, String sessionId);
    }

    public class ActionGateway implements Gateway {
        public Map<String, Object> send(String message, String sessionId) {
            Invocable.Action action = Invocable.Action.createCustomAction('generateAiAgentResponse', AGENT_NAME);
            action.setInvocationParameter('userMessage', message);
            if (String.isNotBlank(sessionId)) {
                action.setInvocationParameter('sessionId', sessionId);
            }
            Invocable.Action.Result result = action.invoke()[0];
            if (!result.isSuccess()) {
                List<String> errors = new List<String>();
                for (Invocable.Action.Error e : result.getErrors()) {
                    errors.add(e.getMessage());
                }
                throw new ChatException(String.join(errors, '; '));
            }
            return result.getOutputParameters();
        }
    }

    public class ChatException extends Exception {
    }

    @TestVisible
    private static Gateway gateway = new ActionGateway();

    @AuraEnabled
    public static ChatReply sendMessage(String message, String sessionId) {
        ChatReply res = new ChatReply();
        String text = message == null ? '' : message.trim();
        if (text.length() == 0) {
            res.reply = 'Please type a message.';
            return res;
        }
        text = text.left(MAX_LEN);
        // Only pass through a well-formed session id; anything else starts a new conversation.
        String sid = (sessionId != null && SESSION_ID.matcher(sessionId).matches()) ? sessionId : null;
        try {
            Map<String, Object> out = gateway.send(text, sid);
            res.sessionId = (String) out.get('sessionId');
            res.reply = extractText(out.get('agentResponse'));
            res.ok = String.isNotBlank(res.reply);
            if (!res.ok) {
                res.reply = SORRY;
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Farm360 chat failed: ' + e.getTypeName() + ': ' + e.getMessage());
            res.ok = false;
            res.sessionId = sid;
            res.reply = SORRY;
        }
        return res;
    }

    private static final Integer MAX_MESSAGES = 80;
    private static final Pattern CASE_NUMBER = Pattern.compile('\\b\\d{8}\\b');
    private static final Pattern PHONE = Pattern.compile('\\+?\\d[\\d\\s-]{8,14}\\d');

    public class ChatLine {
        public String role; // 'user' or 'agent'
        public String text;
    }

    /**
     * Writes a summary of the conversation to Case.Chat_Summary__c. Only cases whose case number appears
     * in the chat AND whose Farmer_Phone__c the farmer typed in the chat are updated (same rule as the
     * agent's case lookups), so a visitor can't write to someone else's case.
     * @return number of cases updated (0 when the chat has no matching case yet)
     */
    @AuraEnabled
    public static Integer saveSummary(String transcriptJson) {
        try {
            List<ChatLine> lines = parseTranscript(transcriptJson);
            Set<String> caseNumbers = new Set<String>();
            Set<String> phones = new Set<String>();
            for (ChatLine l : lines) {
                Matcher cm = CASE_NUMBER.matcher(l.text);
                while (cm.find()) {
                    caseNumbers.add(cm.group());
                }
                if (l.role == 'user') {
                    Matcher pm = PHONE.matcher(l.text);
                    while (pm.find()) {
                        String p = Farm360CaseService.normalizePhone(pm.group());
                        if (p != null) {
                            phones.add(p);
                        }
                    }
                }
            }
            if (caseNumbers.isEmpty() || phones.isEmpty()) {
                return 0;
            }
            List<Case> cases = [
                SELECT Id, CaseNumber
                FROM Case
                WHERE CaseNumber IN :caseNumbers AND Farmer_Phone__c IN :phones AND RecordType.DeveloperName = 'Crop_Issue'
                LIMIT 5
            ];
            for (Case c : cases) {
                c.Chat_Summary__c = buildSummary(lines, c.CaseNumber);
            }
            update cases;
            return cases.size();
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Farm360 chat summary failed: ' + e.getTypeName() + ': ' + e.getMessage());
            return 0;
        }
    }

    private static List<ChatLine> parseTranscript(String transcriptJson) {
        List<ChatLine> out = new List<ChatLine>();
        if (String.isBlank(transcriptJson)) {
            return out;
        }
        List<ChatLine> all = (List<ChatLine>) JSON.deserialize(transcriptJson, List<ChatLine>.class);
        for (ChatLine l : all) {
            if (l != null && String.isNotBlank(l.text) && (l.role == 'user' || l.role == 'agent')) {
                l.text = l.text.left(2000);
                out.add(l);
            }
            if (out.size() == MAX_MESSAGES) {
                break;
            }
        }
        return out;
    }

    @TestVisible
    private static String buildSummary(List<ChatLine> lines, String caseNumber) {
        List<String> farmer = new List<String>();
        String diagnosis;
        String weather;
        Boolean escalated = false;
        Integer userCount = 0;
        Integer agentCount = 0;
        for (ChatLine l : lines) {
            if (l.role == 'user') {
                userCount++;
                farmer.add(l.text.normalizeSpace().left(300));
                continue;
            }
            agentCount++;
            String lower = l.text.toLowerCase();
            if (lower.contains('agronomist') && (lower.contains('now with') || lower.contains('sent') || lower.contains('escalat') || lower.contains('review'))) {
                escalated = true;
            }
            for (String sentence : l.text.split('(?<=[.!?])\\s+|\\n+')) {
                String s = sentence.normalizeSpace();
                String sl = s.toLowerCase();
                if (diagnosis == null && (sl.contains('likely') || sl.contains('looks like') || sl.contains('probably') || sl.contains('suspected issue'))) {
                    diagnosis = s.left(300);
                }
                Boolean sprayAdvice = sl.contains('spray') && (sl.contains('rain') || sl.contains('safe') || sl.contains('delay'));
                if (weather == null && (sprayAdvice || sl.contains('no heavy rain') || sl.contains('rain likely') || sl.contains('rain is expected'))) {
                    weather = s.left(300);
                }
            }
        }
        List<String> out = new List<String>{
            'Farm360 chat summary (updated ' + System.now().format('yyyy-MM-dd HH:mm', 'Asia/Kolkata') + ' IST)',
            'Case: ' + caseNumber,
            'Farmer said: ' + String.join(farmer, ' / ').left(1500),
            'Diagnosis: ' + (diagnosis == null ? 'not given in chat' : diagnosis),
            'Weather advice: ' + (weather == null ? 'not given in chat' : weather),
            'Sent to agronomist in chat: ' + (escalated ? 'Yes' : 'No'),
            'Messages: ' + (userCount + agentCount) + ' (farmer ' + userCount + ', Farm360 ' + agentCount + ')'
        };
        return String.join(out, '\n').left(10000);
    }

    /** The agent returns {"type":"Text","value":"..."} (or a list of those); fall back to the raw text. */
    @TestVisible
    private static String extractText(Object raw) {
        if (raw == null) {
            return null;
        }
        String s = String.valueOf(raw).trim();
        if (!(s.startsWith('{') || s.startsWith('['))) {
            return s;
        }
        try {
            Object parsed = JSON.deserializeUntyped(s);
            List<Object> parts = parsed instanceof List<Object> ? (List<Object>) parsed : new List<Object>{ parsed };
            List<String> texts = new List<String>();
            for (Object p : parts) {
                if (p instanceof Map<String, Object>) {
                    Object v = ((Map<String, Object>) p).get('value');
                    if (v != null) {
                        texts.add(String.valueOf(v));
                    }
                }
            }
            return texts.isEmpty() ? s : String.join(texts, '\n\n');
        } catch (Exception e) {
            return s;
        }
    }
}