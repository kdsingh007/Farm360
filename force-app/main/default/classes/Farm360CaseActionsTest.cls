/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
@IsTest
private class Farm360CaseActionsTest {
    private static Farm360CreateCaseAction.Result create(String severity, String confidence) {
        Farm360CreateCaseAction.Request r = new Farm360CreateCaseAction.Request();
        r.farmerName = 'Ramesh Patil';
        r.farmerPhone = '+91 90000 00001';
        r.crop = 'tomato';
        r.district = 'Nashik';
        r.symptoms = 'Brown rings on lower leaves';
        r.suspectedIssue = 'Early Blight';
        r.severity = severity;
        r.confidence = confidence;
        r.treatmentAdvised = 'Remove affected leaves; spray mancozeb.';
        r.weatherNote = 'Low rain chance, spray in the morning.';
        return Farm360CreateCaseAction.createCases(new List<Farm360CreateCaseAction.Request>{ r })[0];
    }

    @IsTest
    static void createsAdvisedCase() {
        Farm360CreateCaseAction.Result res = create('Medium', 'High');

        Assert.isNotNull(res.caseNumber, res.message);
        Assert.isFalse(res.wasEscalated);
        Case c = [SELECT Status, Subject, Crop__c, Farmer_Phone__c, Phone_Verified__c, Contact.Account.Name, RecordType.DeveloperName FROM Case];
        Assert.areEqual('Advised', c.Status);
        Assert.areEqual('Tomato – Early Blight – Nashik', c.Subject);
        Assert.areEqual('Tomato', c.Crop__c);
        Assert.areEqual('+919000000001', c.Farmer_Phone__c);
        Assert.isTrue(c.Phone_Verified__c);
        Assert.areEqual('Crop_Issue', c.RecordType.DeveloperName);
        Assert.areEqual(Farm360CaseService.FARMER_ACCOUNT, c.Contact.Account.Name);
    }

    @IsTest
    static void highSeverityEscalates() {
        Farm360CreateCaseAction.Result res = create('High', 'High');

        Assert.isTrue(res.wasEscalated);
        Case c = [SELECT Status, OwnerId, Description FROM Case];
        Assert.areEqual('Escalated', c.Status);
        Assert.areEqual(Farm360CaseService.agronomistQueueId(), c.OwnerId);
        Assert.isTrue(c.Description.contains('High severity'));
    }

    @IsTest
    static void invalidPicklistCreatesNoCase() {
        Farm360CreateCaseAction.Result res = create('Extreme', 'High');

        Assert.isNull(res.caseNumber);
        Assert.areEqual(0, [SELECT COUNT() FROM Case]);
    }

    @IsTest
    static void wrongPhoneNotFound() {
        String caseNumber = create('Low', 'High').caseNumber;

        Farm360CaseStatusAction.Request s = new Farm360CaseStatusAction.Request();
        s.caseNumber = caseNumber;
        s.farmerPhone = '+91 90000 00002';
        Farm360CaseStatusAction.Result statusRes = Farm360CaseStatusAction.getStatus(new List<Farm360CaseStatusAction.Request>{ s })[0];
        Assert.areEqual(Farm360CaseService.NOT_FOUND, statusRes.message);
        Assert.isNull(statusRes.status);

        Farm360EscalateAction.Request e = new Farm360EscalateAction.Request();
        e.caseNumber = caseNumber;
        e.farmerPhone = '9000000002';
        e.reason = 'Want an expert';
        Assert.areEqual(Farm360CaseService.NOT_FOUND, Farm360EscalateAction.escalate(new List<Farm360EscalateAction.Request>{ e })[0].message);
        Assert.areEqual('Advised', [SELECT Status FROM Case].Status);
    }

    @IsTest
    static void outcomeResolvedClosesCase() {
        String caseNumber = create('Low', 'High').caseNumber;

        Farm360CaseStatusAction.Request s = new Farm360CaseStatusAction.Request();
        s.caseNumber = caseNumber.replaceFirst('^0+', ''); // agent may drop leading zeros
        s.farmerPhone = '9000000001';
        s.outcome = 'Resolved';
        Farm360CaseStatusAction.Result res = Farm360CaseStatusAction.getStatus(new List<Farm360CaseStatusAction.Request>{ s })[0];

        Assert.areEqual('Resolved', res.status, res.message);
        Assert.areEqual('Early Blight', res.suspectedIssue);
        Case c = [SELECT Status, Outcome__c, IsClosed FROM Case];
        Assert.areEqual('Resolved', c.Outcome__c);
        Assert.isTrue(c.IsClosed);
    }

    @IsTest
    static void escalateActionRoutesToQueue() {
        String caseNumber = create('Low', 'High').caseNumber;

        Farm360EscalateAction.Request e = new Farm360EscalateAction.Request();
        e.caseNumber = caseNumber;
        e.farmerPhone = '+91 90000 00001';
        e.reason = 'Leaves still yellow';
        Farm360EscalateAction.escalate(new List<Farm360EscalateAction.Request>{ e });

        Case c = [SELECT Status, OwnerId FROM Case];
        Assert.areEqual('Escalated', c.Status);
        Assert.areEqual(Farm360CaseService.agronomistQueueId(), c.OwnerId);
    }
}