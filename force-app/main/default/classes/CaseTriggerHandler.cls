/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Case trigger logic. After insert, checks the new crop cases for a district outbreak.
 * Outbreak detection is a side effect: it must never block the farmer's case from saving.
 */
public with sharing class CaseTriggerHandler {
    @TestVisible
    private static Boolean isRunning = false;

    public static void afterInsert(Set<Id> caseIds) {
        if (isRunning) {
            return;
        }
        isRunning = true;
        try {
            Farm360OutbreakService.evaluate(caseIds);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Farm360 outbreak check failed: ' + e.getMessage() + '\n' + e.getStackTraceString());
        } finally {
            isRunning = false;
        }
    }
}