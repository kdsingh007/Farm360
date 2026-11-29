/**
 * @author Kuldeep Singh
 * @created 20 November 2026
 * @lastModified 29 November 2026
 */
/**
 * Agent action "Escalate To Agronomist": sends an existing case (case number AND phone must match)
 * to Agronomist_Queue with the farmer's reason. Never throws to the agent.
 */
public with sharing class Farm360EscalateAction {
    public class Request {
        @InvocableVariable(label='Case Number' description='Case number the farmer was given, e.g. 00001001.' required=true)
        public String caseNumber;
        @InvocableVariable(label='Farmer Phone' description='Mobile number the case was created with. Must match the case.' required=true)
        public String farmerPhone;
        @InvocableVariable(label='Reason' description='Why the farmer wants an agronomist, in their words.' required=true)
        public String reason;
    }

    public class Result {
        @InvocableVariable(label='Message' description='Short message to relay to the farmer.')
        public String message;
    }

    @InvocableMethod(
        label='Escalate To Agronomist'
        description='Sends an existing farmer case to a human agronomist. Needs the case number and the phone number it was created with, plus the reason.'
    )
    public static List<Result> escalate(List<Request> requests) {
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
                } else {
                    toUpdate.add(Farm360CaseService.escalate(c, requests[i].reason));
                    res.message = 'Case ' + c.CaseNumber + ' is now with an agronomist who will contact you soon.';
                }
            }
            update toUpdate;
        } catch (Exception e) {
            results.clear();
            for (Request r : requests) {
                Result res = new Result();
                res.message = 'Sorry, we could not reach an agronomist right now. Please try again in a few minutes.';
                results.add(res);
            }
        }
        return results;
    }
}