/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Agent action "Get Case Status": looks up a case by case number AND phone, and optionally records the outcome.
 * Not Resolved re-escalates to Agronomist_Queue. Never throws to the agent.
 */
public with sharing class Farm360CaseStatusAction {
    public class Request {
        @InvocableVariable(label='Case Number' description='Case number the farmer was given, e.g. 00001001.' required=true)
        public String caseNumber;
        @InvocableVariable(label='Farmer Phone' description='Mobile number the case was created with. Must match the case.' required=true)
        public String farmerPhone;
        @InvocableVariable(label='Outcome' description='Optional. Only set when the farmer says how the treatment went: Resolved or Not Resolved.')
        public String outcome;
    }

    public class Result {
        @InvocableVariable(label='Status' description='Case status: Advised, Escalated or Resolved. Blank if not found.')
        public String status;
        @InvocableVariable(label='Suspected Issue' description='The diagnosis on the case.')
        public String suspectedIssue;
        @InvocableVariable(label='Treatment Advised' description='The treatment that was advised.')
        public String treatmentAdvised;
        @InvocableVariable(label='Message' description='Short message to relay to the farmer.')
        public String message;
    }

    @InvocableMethod(
        label='Get Case Status'
        description='Looks up a farmer case using the case number and the phone number together. Optionally records the treatment outcome (Resolved or Not Resolved); Not Resolved sends the case to an agronomist.'
    )
    public static List<Result> getStatus(List<Request> requests) {
        List<Result> results = new List<Result>();
        try {
            List<String> numbers = new List<String>();
            List<String> phones = new List<String>();
            for (Request r : requests) {
                numbers.add(r.caseNumber);
                phones.add(r.farmerPhone);
            }
            List<Case> found = Farm360CaseService.findCases(numbers, phones);
            List<Case> toUpdate = new List<Case>();

            for (Integer i = 0; i < requests.size(); i++) {
                Result res = new Result();
                results.add(res);
                Case c = found[i];
                if (c == null) {
                    res.message = Farm360CaseService.NOT_FOUND;
                    continue;
                }
                String rawOutcome = requests[i].outcome;
                String outcome = Farm360CaseService.matchPicklist(Case.Outcome__c, rawOutcome);
                if (String.isNotBlank(rawOutcome) && outcome == null) {
                    res.message = 'Please tell us if the problem is Resolved or Not Resolved.';
                } else if (outcome == 'Resolved') {
                    c.Outcome__c = outcome;
                    c.Status = 'Resolved';
                    toUpdate.add(c);
                    res.message = 'Great news! Case ' + c.CaseNumber + ' is marked resolved.';
                } else if (outcome == 'Not Resolved') {
                    c.Outcome__c = outcome;
                    Farm360CaseService.escalate(c, 'Treatment did not work');
                    toUpdate.add(c);
                    res.message = 'Sorry it did not work. Case ' + c.CaseNumber + ' is now with an agronomist who will follow up.';
                } else {
                    res.message = 'Case ' + c.CaseNumber + ' is ' + c.Status + '.';
                }
                res.status = c.Status;
                res.suspectedIssue = c.Suspected_Issue__c;
                res.treatmentAdvised = c.Treatment_Advised__c;
            }
            update toUpdate;
        } catch (Exception e) {
            results.clear();
            for (Request r : requests) {
                Result res = new Result();
                res.message = 'Sorry, we could not check your case right now. Please try again in a few minutes.';
                results.add(res);
            }
        }
        return results;
    }
}