/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360AlertControllerTest {
    @IsTest
    static void onlyApprovedAlertsReturn() {
        insert new List<Outbreak_Alert__c>{
            new Outbreak_Alert__c(Crop__c = 'Tomato', District__c = 'Pune', Suspected_Issue__c = 'Late Blight',
                Farmer_Count__c = 3, Status__c = 'Approved', Alert_Message__c = 'Late Blight cases are rising in Pune.'),
            new Outbreak_Alert__c(Crop__c = 'Tomato', District__c = 'Nashik', Suspected_Issue__c = 'Early Blight',
                Farmer_Count__c = 3, Status__c = 'Draft', Alert_Message__c = 'Draft message must not show.')
        };

        List<Farm360AlertController.AlertView> all = Farm360AlertController.getActiveAlerts('All');
        Assert.areEqual(1, all.size());
        Assert.areEqual('Pune', all[0].district);
        Assert.areEqual('Tomato', all[0].crop);
        Assert.areEqual('Late Blight cases are rising in Pune.', all[0].message);

        Assert.areEqual(1, Farm360AlertController.getActiveAlerts('Pune').size());
        Assert.areEqual(1, Farm360AlertController.getActiveAlerts(null).size());
        Assert.areEqual(0, Farm360AlertController.getActiveAlerts('Nashik').size(), 'Draft alert must not be returned');
    }
}