/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360OutbreakTest {
    private static Farm360CreateCaseAction.Request req(String phone) {
        Farm360CreateCaseAction.Request r = new Farm360CreateCaseAction.Request();
        r.farmerName = 'Farmer ' + phone.right(1);
        r.farmerPhone = phone;
        r.crop = 'Tomato';
        r.district = 'Pune';
        r.symptoms = 'Dark water-soaked patches on leaves';
        r.suspectedIssue = 'Late Blight';
        r.severity = 'Medium';
        r.confidence = 'High';
        return r;
    }

    private static void report(List<String> phones) {
        List<Farm360CreateCaseAction.Request> reqs = new List<Farm360CreateCaseAction.Request>();
        for (String p : phones) {
            reqs.add(req(p));
        }
        for (Farm360CreateCaseAction.Result res : Farm360CreateCaseAction.createCases(reqs)) {
            Assert.isNotNull(res.caseNumber, res.message);
        }
    }

    @IsTest
    static void threeDistinctFarmersCreateOneDraft() {
        Test.startTest();
        report(new List<String>{ '+91 90000 00001', '+91 90000 00002' });
        Assert.areEqual(0, [SELECT COUNT() FROM Outbreak_Alert__c], 'below threshold');
        report(new List<String>{ '+91 90000 00003' });
        report(new List<String>{ '+91 90000 00004' }); // 4th farmer updates, never duplicates
        Test.stopTest();

        List<Outbreak_Alert__c> alerts = [SELECT Status__c, Farmer_Count__c, Crop__c, District__c, Suspected_Issue__c, OwnerId FROM Outbreak_Alert__c];
        Assert.areEqual(1, alerts.size());
        Assert.areEqual('Draft', alerts[0].Status__c);
        Assert.areEqual(4, alerts[0].Farmer_Count__c);
        Assert.areEqual('Late Blight', alerts[0].Suspected_Issue__c);
        Assert.areEqual(Farm360CaseService.agronomistQueueId(), alerts[0].OwnerId);
    }

    @IsTest
    static void sameFarmerThreeTimesCreatesNone() {
        Test.startTest();
        report(new List<String>{ '+91 90000 00005', '9000000005', '+919000000005' });
        Test.stopTest();

        Assert.areEqual(3, [SELECT COUNT() FROM Case]);
        Assert.areEqual(0, [SELECT COUNT() FROM Outbreak_Alert__c]);
    }

    @IsTest
    static void approvalSetsMessage() {
        Outbreak_Alert__c a = new Outbreak_Alert__c(Crop__c = 'Tomato', District__c = 'Nashik', Suspected_Issue__c = 'Early Blight', Farmer_Count__c = 3, Status__c = 'Draft');
        insert a;

        Test.startTest();
        a.Status__c = 'Approved';
        update a;
        Test.stopTest();

        Assert.areEqual(
            'Early Blight cases are rising in Nashik for Tomato this week. Check your crop and ask Farm360 if you see symptoms.',
            [SELECT Alert_Message__c FROM Outbreak_Alert__c WHERE Id = :a.Id].Alert_Message__c
        );
    }
}