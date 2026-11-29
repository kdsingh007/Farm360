/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
trigger CaseTrigger on Case (after insert) {
    CaseTriggerHandler.afterInsert(Trigger.newMap.keySet());
}