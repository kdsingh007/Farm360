/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Detects outbreaks: when enough distinct verified farmers report the same issue for the same crop in one
 * district within the window, keeps exactly one Draft/Approved Outbreak_Alert__c per group up to date.
 */
public with sharing class Farm360OutbreakService {
    /** Distinct verified farmers needed before an agronomist is asked to review an outbreak alert. */
    public static final Integer THRESHOLD = 3;
    /** Look-back window in days; matches how long alerts are shown on the public site. */
    public static final Integer WINDOW_DAYS = 7;

    public static void evaluate(Set<Id> caseIds) {
        if (caseIds == null || caseIds.isEmpty()) {
            return;
        }
        // Groups touched by the new cases.
        Set<String> keys = new Set<String>();
        Set<String> crops = new Set<String>();
        Set<String> districts = new Set<String>();
        Set<String> issues = new Set<String>();
        for (Case c : [
            SELECT Crop__c, District__c, Suspected_Issue__c
            FROM Case
            WHERE Id IN :caseIds AND RecordType.DeveloperName = 'Crop_Issue' AND Phone_Verified__c = TRUE
                AND Suspected_Issue__c != NULL AND Crop__c != NULL AND District__c != NULL
        ]) {
            if (String.isBlank(c.Suspected_Issue__c)) {
                continue;
            }
            keys.add(key(c.Crop__c, c.District__c, c.Suspected_Issue__c));
            crops.add(c.Crop__c);
            districts.add(c.District__c);
            issues.add(c.Suspected_Issue__c);
        }
        if (keys.isEmpty()) {
            return;
        }

        // ONE aggregate query: distinct farmers per group in the window.
        Datetime since = System.now().addDays(-WINDOW_DAYS);
        Map<String, Integer> farmerCount = new Map<String, Integer>();
        Map<String, AggregateResult> groupRow = new Map<String, AggregateResult>();
        for (AggregateResult ar : [
            SELECT Crop__c crop, District__c district, Suspected_Issue__c issue, COUNT_DISTINCT(ContactId) farmers
            FROM Case
            WHERE RecordType.DeveloperName = 'Crop_Issue' AND Phone_Verified__c = TRUE AND CreatedDate >= :since
                AND Crop__c IN :crops AND District__c IN :districts AND Suspected_Issue__c IN :issues
            GROUP BY Crop__c, District__c, Suspected_Issue__c
        ]) {
            String k = key((String) ar.get('crop'), (String) ar.get('district'), (String) ar.get('issue'));
            Integer n = (Integer) ar.get('farmers');
            // The IN filters form a cross product; keep only the groups the new cases belong to.
            if (keys.contains(k) && n >= THRESHOLD) {
                farmerCount.put(k, n);
                groupRow.put(k, ar);
            }
        }
        if (farmerCount.isEmpty()) {
            return;
        }

        // Existing live alerts for these groups (one query), so we never create duplicates.
        Map<String, Outbreak_Alert__c> existing = new Map<String, Outbreak_Alert__c>();
        for (Outbreak_Alert__c a : [
            SELECT Id, Crop__c, District__c, Suspected_Issue__c, Farmer_Count__c
            FROM Outbreak_Alert__c
            WHERE Status__c IN ('Draft', 'Approved') AND CreatedDate >= :since
                AND Crop__c IN :crops AND District__c IN :districts AND Suspected_Issue__c IN :issues
            ORDER BY CreatedDate
        ]) {
            String k = key(a.Crop__c, a.District__c, a.Suspected_Issue__c);
            if (!existing.containsKey(k)) {
                existing.put(k, a);
            }
        }

        List<Outbreak_Alert__c> toUpsert = new List<Outbreak_Alert__c>();
        for (String k : farmerCount.keySet()) {
            Integer n = farmerCount.get(k);
            Outbreak_Alert__c a = existing.get(k);
            if (a != null) {
                if (a.Farmer_Count__c != n) {
                    toUpsert.add(new Outbreak_Alert__c(Id = a.Id, Farmer_Count__c = n));
                }
            } else {
                AggregateResult ar = groupRow.get(k);
                toUpsert.add(
                    new Outbreak_Alert__c(
                        Crop__c = (String) ar.get('crop'),
                        District__c = (String) ar.get('district'),
                        Suspected_Issue__c = (String) ar.get('issue'),
                        Farmer_Count__c = n,
                        Status__c = 'Draft',
                        OwnerId = Farm360CaseService.agronomistQueueId()
                    )
                );
            }
        }
        upsert toUpsert;
    }

    private static String key(String crop, String district, String issue) {
        return (crop + '|' + district + '|' + issue).toLowerCase();
    }
}