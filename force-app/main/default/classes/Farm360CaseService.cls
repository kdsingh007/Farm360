/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Shared logic for the Farm360 agent actions: farmer contacts, secure case lookup, escalation.
 * Phones are stored in one canonical form (+91XXXXXXXXXX) so lookups can match exactly.
 */
public with sharing class Farm360CaseService {
    public static final String FARMER_ACCOUNT = 'Farm360 Farmers';
    public static final String QUEUE_NAME = 'Agronomist_Queue';
    public static final String NOT_FOUND = 'No case found for that case number and phone.';

    private static Id queueId;

    /** Digits-only phone with country code; 10-digit numbers get +91. Returns null if not a valid mobile. */
    public static String normalizePhone(String phone) {
        if (String.isBlank(phone)) {
            return null;
        }
        String digits = phone.replaceAll('[^0-9]', '');
        if (digits.length() == 10) {
            digits = '91' + digits;
        }
        return (digits.length() == 12 && digits.startsWith('91')) ? '+' + digits : null;
    }

    /** Agents often drop leading zeros: "1001" -> "00001001". */
    public static String normalizeCaseNumber(String caseNumber) {
        if (String.isBlank(caseNumber)) {
            return null;
        }
        String cn = caseNumber.trim();
        return (cn.isNumeric() && cn.length() < 8) ? cn.leftPad(8, '0') : cn;
    }

    public static Contact findOrCreateFarmer(String name, String phone) {
        return findOrCreateFarmers(new Map<String, String>{ normalizePhone(phone) => name }).get(normalizePhone(phone));
    }

    /** phone (canonical) -> name. Returns phone -> Contact, inserting missing farmers in one DML. */
    public static Map<String, Contact> findOrCreateFarmers(Map<String, String> nameByPhone) {
        Id accountId = farmerAccountId();
        Map<String, Contact> result = new Map<String, Contact>();
        for (Contact c : [SELECT Id, AccountId, Phone FROM Contact WHERE AccountId = :accountId AND Phone IN :nameByPhone.keySet()]) {
            result.put(c.Phone, c);
        }
        List<Contact> toInsert = new List<Contact>();
        for (String phone : nameByPhone.keySet()) {
            if (!result.containsKey(phone)) {
                String name = String.isBlank(nameByPhone.get(phone)) ? 'Farmer ' + phone.right(4) : nameByPhone.get(phone).trim();
                Contact c = new Contact(AccountId = accountId, LastName = name.left(80), Phone = phone);
                toInsert.add(c);
                result.put(phone, c);
            }
        }
        insert toInsert;
        return result;
    }

    /** Returns the case only when BOTH case number and phone match; otherwise null. */
    public static Case findCase(String caseNumber, String phone) {
        return findCases(new List<String>{ caseNumber }, new List<String>{ phone })[0];
    }

    /** Bulk version: result list is parallel to the inputs (null where no match). */
    public static List<Case> findCases(List<String> caseNumbers, List<String> phones) {
        Set<String> numbers = new Set<String>();
        for (String cn : caseNumbers) {
            numbers.add(normalizeCaseNumber(cn));
        }
        Map<String, Case> byNumber = new Map<String, Case>();
        for (Case c : [
            SELECT Id, CaseNumber, Status, Description, Farmer_Phone__c, Suspected_Issue__c, Treatment_Advised__c, Outcome__c, OwnerId
            FROM Case
            WHERE CaseNumber IN :numbers AND RecordType.DeveloperName = 'Crop_Issue'
        ]) {
            byNumber.put(c.CaseNumber, c);
        }
        List<Case> result = new List<Case>();
        for (Integer i = 0; i < caseNumbers.size(); i++) {
            Case c = byNumber.get(normalizeCaseNumber(caseNumbers[i]));
            String phone = normalizePhone(phones[i]);
            result.add(c != null && phone != null && c.Farmer_Phone__c == phone ? c : null);
        }
        return result;
    }

    /** Routes the case to Agronomist_Queue in memory; the caller saves it (keeps DML out of loops). */
    public static Case escalate(Case c, String reason) {
        c.OwnerId = agronomistQueueId();
        c.Status = 'Escalated';
        // Always IST: agronomists and farmers are in India, whatever the running (agent) user's time zone is.
        String note = 'Escalated ' + System.now().format('yyyy-MM-dd HH:mm', 'Asia/Kolkata') + ' IST: ' + (String.isBlank(reason) ? 'Farmer requested an agronomist' : reason);
        c.Description = String.isBlank(c.Description) ? note : c.Description + '\n' + note;
        return c;
    }

    public static Id agronomistQueueId() {
        if (queueId == null) {
            queueId = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = :QUEUE_NAME LIMIT 1].Id;
        }
        return queueId;
    }

    private static Id farmerAccountId() {
        List<Account> accts = [SELECT Id FROM Account WHERE Name = :FARMER_ACCOUNT LIMIT 1];
        if (!accts.isEmpty()) {
            return accts[0].Id;
        }
        Account a = new Account(Name = FARMER_ACCOUNT);
        insert a;
        return a.Id;
    }

    /** Case-insensitive match against active picklist values; returns the exact API value or null. */
    public static String matchPicklist(Schema.SObjectField field, String value) {
        if (String.isBlank(value)) {
            return null;
        }
        for (Schema.PicklistEntry pe : field.getDescribe().getPicklistValues()) {
            if (pe.isActive() && pe.getValue().equalsIgnoreCase(value.trim())) {
                return pe.getValue();
            }
        }
        return null;
    }
}