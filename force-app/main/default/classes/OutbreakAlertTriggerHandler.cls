/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Outbreak_Alert__c trigger logic. When an agronomist approves an alert, writes the public banner message.
 */
public with sharing class OutbreakAlertTriggerHandler {
    public static void beforeUpdate(List<Outbreak_Alert__c> alerts, Map<Id, Outbreak_Alert__c> oldMap) {
        for (Outbreak_Alert__c a : alerts) {
            if (a.Status__c == 'Approved' && oldMap.get(a.Id).Status__c != 'Approved') {
                a.Alert_Message__c = buildMessage(a);
            }
        }
    }

    public static String buildMessage(Outbreak_Alert__c a) {
        String msg = a.Suspected_Issue__c + ' cases are rising in ' + a.District__c + ' for ' + a.Crop__c +
            ' this week. Check your crop and ask Farm360 if you see symptoms.';
        return msg.left(255);
    }
}