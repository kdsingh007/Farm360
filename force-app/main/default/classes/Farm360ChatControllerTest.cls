/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360ChatControllerTest {
    private class Stub implements Farm360ChatController.Gateway {
        String lastMessage;
        String lastSession;
        Boolean fail = false;
        public Map<String, Object> send(String message, String sessionId) {
            lastMessage = message;
            lastSession = sessionId;
            if (fail) {
                throw new Farm360ChatController.ChatException('agent unavailable');
            }
            return new Map<String, Object>{
                'sessionId' => '01a221c7-7e0d-767e-9278-4479307dd522',
                'agentResponse' => '{"type":"Text","value":"What stage is your tomato crop at?"}'
            };
        }
    }

    @IsTest
    static void relaysMessageAndUnpacksReply() {
        Stub stub = new Stub();
        Farm360ChatController.gateway = stub;

        Farm360ChatController.ChatReply res = Farm360ChatController.sendMessage('  Spots on my tomato leaves  ', '01a221c7-aaaa-bbbb');

        Assert.isTrue(res.ok);
        Assert.areEqual('What stage is your tomato crop at?', res.reply);
        Assert.areEqual('01a221c7-7e0d-767e-9278-4479307dd522', res.sessionId);
        Assert.areEqual('Spots on my tomato leaves', stub.lastMessage, 'Trimmed');
        Assert.areEqual('01a221c7-aaaa-bbbb', stub.lastSession);
    }

    private static String transcript(String phone, String caseNumber) {
        return JSON.serialize(new List<Map<String, String>>{
            new Map<String, String>{ 'role' => 'agent', 'text' => 'Namaste! Which crop has a problem, and what do you see?' },
            new Map<String, String>{ 'role' => 'user', 'text' => 'Spots with rings on tomato leaves. Nashik.' },
            new Map<String, String>{ 'role' => 'agent', 'text' => 'Your tomato crop likely has Early Blight. No heavy rain is expected, so spraying is safe.' },
            new Map<String, String>{ 'role' => 'user', 'text' => 'Ramesh Patil, ' + phone },
            new Map<String, String>{ 'role' => 'agent', 'text' => 'Your case number is ' + caseNumber + '.' }
        });
    }

    @IsTest
    static void summarySavedOnlyWhenCaseAndPhoneMatch() {
        Case c = new Case(
            RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Crop_Issue').getRecordTypeId(),
            Subject = 'Test',
            Farmer_Phone__c = '+919000000007'
        );
        insert c;
        String caseNumber = [SELECT CaseNumber FROM Case WHERE Id = :c.Id].CaseNumber;

        Assert.areEqual(0, Farm360ChatController.saveSummary(transcript('90000 00008', caseNumber)), 'Wrong phone: no write');
        Assert.isNull([SELECT Chat_Summary__c FROM Case WHERE Id = :c.Id].Chat_Summary__c);

        Assert.areEqual(1, Farm360ChatController.saveSummary(transcript('90000 00007', caseNumber)));
        String summary = [SELECT Chat_Summary__c FROM Case WHERE Id = :c.Id].Chat_Summary__c;
        Assert.isTrue(summary.contains('Case: ' + caseNumber), summary);
        Assert.isTrue(summary.contains('Diagnosis: Your tomato crop likely has Early Blight.'), summary);
        Assert.isTrue(summary.contains('Weather advice: No heavy rain is expected, so spraying is safe.'), summary);
        Assert.isTrue(summary.contains('Sent to agronomist in chat: No'), summary);
        Assert.isTrue(summary.contains('Messages: 5 (farmer 2, Farm360 3)'), summary);

        Assert.areEqual(0, Farm360ChatController.saveSummary('not json'), 'Bad input is ignored');
    }

    @IsTest
    static void failuresAndBadInputAreFriendly() {
        Stub stub = new Stub();
        stub.fail = true;
        Farm360ChatController.gateway = stub;

        Farm360ChatController.ChatReply res = Farm360ChatController.sendMessage('Hello', 'bad id; drop table');
        Assert.isFalse(res.ok);
        Assert.areEqual(Farm360ChatController.SORRY, res.reply);
        Assert.isNull(stub.lastSession, 'Malformed session id is not passed on');

        Farm360ChatController.ChatReply blank = Farm360ChatController.sendMessage('   ', null);
        Assert.isFalse(blank.ok);
        Assert.areEqual('Please type a message.', blank.reply);

        Assert.areEqual('a\n\nb', Farm360ChatController.extractText('[{"type":"Text","value":"a"},{"type":"Text","value":"b"}]'));
        Assert.areEqual('plain text', Farm360ChatController.extractText('plain text'));
    }
}