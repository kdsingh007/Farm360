/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
trigger OutbreakAlertTrigger on Outbreak_Alert__c (before update) {
    OutbreakAlertTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
}