/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Public site data for the outbreak banner: Approved alerts from the last 7 days.
 * without sharing: alerts are owned by agronomists / Agronomist_Queue and site guests can't own records or
 * be shared records, so sharing would always hide them. Safe because it returns only Approved alerts and
 * only non-personal fields (crop, district, message) - never Case, Contact or farmer data.
 */
public without sharing class Farm360AlertController {
    public static final Integer WINDOW_DAYS = 7;

    public class AlertView {
        @AuraEnabled
        public String crop;
        @AuraEnabled
        public String district;
        @AuraEnabled
        public String message;
    }

    @AuraEnabled(cacheable=true)
    public static List<AlertView> getActiveAlerts(String district) {
        List<AlertView> result = new List<AlertView>();
        try {
            Datetime since = System.now().addDays(-WINDOW_DAYS);
            List<Outbreak_Alert__c> alerts;
            if (String.isBlank(district) || district.trim().equalsIgnoreCase('All')) {
                alerts = [
                    SELECT Crop__c, District__c, Alert_Message__c
                    FROM Outbreak_Alert__c
                    WHERE Status__c = 'Approved' AND CreatedDate >= :since AND Alert_Message__c != NULL
                    ORDER BY CreatedDate DESC
                    LIMIT 5
                ];
            } else {
                String d = district.trim();
                alerts = [
                    SELECT Crop__c, District__c, Alert_Message__c
                    FROM Outbreak_Alert__c
                    WHERE Status__c = 'Approved' AND CreatedDate >= :since AND Alert_Message__c != NULL AND District__c = :d
                    ORDER BY CreatedDate DESC
                    LIMIT 5
                ];
            }
            for (Outbreak_Alert__c a : alerts) {
                AlertView v = new AlertView();
                v.crop = a.Crop__c;
                v.district = a.District__c;
                v.message = a.Alert_Message__c;
                result.add(v);
            }
        } catch (Exception e) {
            // Public banner: fail quietly and show nothing.
            result.clear();
        }
        return result;
    }
}