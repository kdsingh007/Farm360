// DEMO RESET: deletes demo Cases (phones +91 90000 00001 to 00009), their Contacts, and ALL Outbreak_Alert__c.
// Run: sf apex run --target-org <your-org-alias> --file scripts/apex/demo-reset.apex
// Create Crop Case stores phones as +91XXXXXXXXXX ("+91 90000 00001" -> "+919000000001"); the spaced form is matched too.
// Tasks on the deleted Cases are deleted with them.

List<Case> demoCases = [
    SELECT Id, ContactId
    FROM Case
    WHERE Farmer_Phone__c LIKE '+91900000000%' OR Farmer_Phone__c LIKE '+91 90000 0000%'
];
Set<Id> contactIds = new Set<Id>();
for (Case c : demoCases) {
    if (c.ContactId != null) {
        contactIds.add(c.ContactId);
    }
}
// Only delete Contacts that also carry a demo phone, so a real farmer is never removed.
List<Contact> demoContacts = [
    SELECT Id
    FROM Contact
    WHERE Id IN :contactIds AND (Phone LIKE '+91900000000%' OR Phone LIKE '+91 90000 0000%')
];
List<Outbreak_Alert__c> alerts = [SELECT Id FROM Outbreak_Alert__c];

delete demoCases;
delete demoContacts;
delete alerts;

System.debug(LoggingLevel.WARN, 'Deleted ' + demoCases.size() + ' cases, ' + demoContacts.size() + ' contacts, ' + alerts.size() + ' outbreak alerts.');
