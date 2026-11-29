/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Agent action "Create Crop Case": records the farmer's diagnosed crop problem as a tracked Crop_Issue case.
 * Escalates to Agronomist_Queue when severity is High or confidence is Low. Never throws to the agent.
 */
public with sharing class Farm360CreateCaseAction {
    public class Request {
        @InvocableVariable(label='Farmer Name' description='Farmer full name as they gave it.' required=true)
        public String farmerName;
        @InvocableVariable(label='Farmer Phone' description='Farmer mobile number, e.g. +91 90000 00001. Needed later to check the case.' required=true)
        public String farmerPhone;
        @InvocableVariable(label='Crop' description='Crop affected. One of: Tomato, Paddy, Onion.' required=true)
        public String crop;
        @InvocableVariable(label='District' description='Farmer district. One of: Nashik, Pune, Ahmednagar, Satara.' required=true)
        public String district;
        @InvocableVariable(label='Symptoms' description='Symptoms the farmer described, in plain words, including answers to follow-up questions.' required=true)
        public String symptoms;
        @InvocableVariable(label='Suspected Issue' description='Diagnosis from Knowledge, using the article title, e.g. Early Blight.' required=true)
        public String suspectedIssue;
        @InvocableVariable(label='Severity' description='How serious the problem is. One of: Low, Medium, High.' required=true)
        public String severity;
        @InvocableVariable(label='Confidence' description='How confident you are in the diagnosis. One of: High, Medium, Low.' required=true)
        public String confidence;
        @InvocableVariable(label='Treatment Advised' description='The treatment steps you gave the farmer.')
        public String treatmentAdvised;
        @InvocableVariable(label='Weather Note' description='Weather advice from Get Weather Outlook, e.g. rain chance and spray timing.')
        public String weatherNote;
    }

    public class Result {
        @InvocableVariable(label='Case Number' description='Case number to give the farmer. Blank if the case was not created.')
        public String caseNumber;
        @InvocableVariable(label='Was Escalated' description='True when the case was sent to an agronomist for review.')
        public Boolean wasEscalated = false;
        @InvocableVariable(label='Message' description='Short message to relay to the farmer.')
        public String message;
    }

    @InvocableMethod(
        label='Create Crop Case'
        description='Creates a tracked crop issue case after you have diagnosed the problem. Escalates to an agronomist when severity is High or confidence is Low. Returns the case number to give the farmer.'
    )
    public static List<Result> createCases(List<Request> requests) {
        List<Result> results = new List<Result>();
        Map<Integer, Request> valid = new Map<Integer, Request>();
        Map<String, String> nameByPhone = new Map<String, String>();

        for (Integer i = 0; i < requests.size(); i++) {
            Request r = requests[i];
            Result res = new Result();
            results.add(res);
            String phone = Farm360CaseService.normalizePhone(r.farmerPhone);
            String crop = Farm360CaseService.matchPicklist(Case.Crop__c, r.crop);
            String district = Farm360CaseService.matchPicklist(Case.District__c, r.district);
            String severity = Farm360CaseService.matchPicklist(Case.Severity__c, r.severity);
            String confidence = Farm360CaseService.matchPicklist(Case.Confidence__c, r.confidence);
            if (phone == null) {
                res.message = 'Please share a valid 10-digit mobile number so we can track your case.';
            } else if (crop == null) {
                res.message = 'Sorry, we support Tomato, Paddy and Onion. Which of these is your crop?';
            } else if (district == null) {
                res.message = 'Sorry, we currently cover Nashik, Pune, Ahmednagar and Satara. Which district are you in?';
            } else if (severity == null || confidence == null) {
                res.message = 'Severity must be Low, Medium or High and confidence High, Medium or Low. Please try again.';
            } else {
                r.farmerPhone = phone;
                r.crop = crop;
                r.district = district;
                r.severity = severity;
                r.confidence = confidence;
                valid.put(i, r);
                nameByPhone.put(phone, r.farmerName);
            }
        }
        if (valid.isEmpty()) {
            return results;
        }

        try {
            Map<String, Contact> farmers = Farm360CaseService.findOrCreateFarmers(nameByPhone);
            Id rtId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Crop_Issue').getRecordTypeId();
            Map<Integer, Case> casesByIndex = new Map<Integer, Case>();
            for (Integer i : valid.keySet()) {
                Request r = valid.get(i);
                Contact farmer = farmers.get(r.farmerPhone);
                Case c = new Case(
                    RecordTypeId = rtId,
                    Status = 'Advised',
                    Origin = 'Web',
                    Subject = (r.crop + ' – ' + r.suspectedIssue + ' – ' + r.district).left(255),
                    ContactId = farmer.Id, // AccountId is read-only on Case; Salesforce derives it from the Contact
                    Crop__c = r.crop,
                    District__c = r.district,
                    Symptoms__c = r.symptoms,
                    Suspected_Issue__c = r.suspectedIssue == null ? null : r.suspectedIssue.left(100),
                    Severity__c = r.severity,
                    Confidence__c = r.confidence,
                    Treatment_Advised__c = r.treatmentAdvised,
                    Weather_Note__c = r.weatherNote == null ? null : r.weatherNote.left(255),
                    Farmer_Phone__c = r.farmerPhone,
                    Phone_Verified__c = true // DEMO ONLY: replaced by OTP
                );
                if (r.severity == 'High' || r.confidence == 'Low') {
                    Farm360CaseService.escalate(c, r.severity == 'High' ? 'High severity' : 'Low diagnosis confidence');
                    results[i].wasEscalated = true;
                }
                casesByIndex.put(i, c);
            }
            insert casesByIndex.values();

            Map<Id, Case> saved = new Map<Id, Case>([SELECT Id, CaseNumber FROM Case WHERE Id IN :casesByIndex.values()]);
            for (Integer i : casesByIndex.keySet()) {
                Result res = results[i];
                res.caseNumber = saved.get(casesByIndex.get(i).Id).CaseNumber;
                res.message = res.wasEscalated
                    ? 'Your case ' + res.caseNumber + ' is created and an agronomist will review it soon.'
                    : 'Your case ' + res.caseNumber + ' is created. Follow the advice and tell us the outcome.';
            }
        } catch (Exception e) {
            for (Integer i : valid.keySet()) {
                results[i].caseNumber = null;
                results[i].wasEscalated = false;
                results[i].message = 'Sorry, we could not save your case right now. Please try again in a few minutes.';
            }
        }
        return results;
    }
}