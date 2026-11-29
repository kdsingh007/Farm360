// DEMO SEED: 2 Advised Nashik Early Blight cases + 2 Resolved Pune cases, created through the same
// Create Crop Case logic the agent uses (canonical phone, farmer Contact, verified).
// Run demo-reset.apex first; running this twice creates duplicates.
// Run: sf apex run --target-org <your-org-alias> --file scripts/apex/demo-seed.apex

Farm360CreateCaseAction.Request sunita = new Farm360CreateCaseAction.Request();
sunita.farmerName = 'Sunita Pawar';
sunita.farmerPhone = '+91 90000 00001';
sunita.symptoms = 'Brown spots with rings on lower leaves, leaves turning yellow.';

Farm360CreateCaseAction.Request ganesh = new Farm360CreateCaseAction.Request();
ganesh.farmerName = 'Ganesh Shinde';
ganesh.farmerPhone = '+91 90000 00002';
ganesh.symptoms = 'Ringed brown spots on older leaves, lower leaves drying.';

for (Farm360CreateCaseAction.Request r : new List<Farm360CreateCaseAction.Request>{ sunita, ganesh }) {
    r.crop = 'Tomato';
    r.district = 'Nashik';
    r.suspectedIssue = 'Early Blight';
    r.severity = 'Medium';
    r.confidence = 'High';
    r.treatmentAdvised = '1. Remove spotted lower leaves. 2. Water at the base. 3. Spray a copper-based fungicide when no rain is expected.';
}

Farm360CreateCaseAction.Request punePatil = new Farm360CreateCaseAction.Request();
punePatil.farmerName = 'Ramesh Patil';
punePatil.farmerPhone = '+91 90000 00004';
punePatil.suspectedIssue = 'Fruit Borer';
punePatil.symptoms = 'Round holes in fruits with caterpillars inside.';
punePatil.treatmentAdvised = '1. Pick and destroy bored fruits. 2. Set pheromone traps. 3. Spray a Bt-based biological product.';

Farm360CreateCaseAction.Request puneKale = new Farm360CreateCaseAction.Request();
puneKale.farmerName = 'Meena Kale';
puneKale.farmerPhone = '+91 90000 00005';
puneKale.suspectedIssue = 'Whitefly';
puneKale.symptoms = 'Tiny white insects under leaves, sticky leaves.';
puneKale.treatmentAdvised = '1. Put up yellow sticky traps. 2. Spray a neem-based product under the leaves.';

for (Farm360CreateCaseAction.Request r : new List<Farm360CreateCaseAction.Request>{ punePatil, puneKale }) {
    r.crop = 'Tomato';
    r.district = 'Pune';
    r.severity = 'Low';
    r.confidence = 'High';
}

List<Farm360CreateCaseAction.Request> requests = new List<Farm360CreateCaseAction.Request>{ sunita, ganesh, punePatil, puneKale };
List<Farm360CreateCaseAction.Result> created = Farm360CreateCaseAction.createCases(requests);

// Close the two Pune cases as Resolved through Get Case Status, the same way the agent records an outcome.
List<Farm360CaseStatusAction.Request> outcomes = new List<Farm360CaseStatusAction.Request>();
for (Integer i = 2; i < 4; i++) {
    Farm360CaseStatusAction.Request o = new Farm360CaseStatusAction.Request();
    o.caseNumber = created[i].caseNumber;
    o.farmerPhone = requests[i].farmerPhone;
    o.outcome = 'Resolved';
    outcomes.add(o);
}
for (Farm360CaseStatusAction.Result r : Farm360CaseStatusAction.getStatus(outcomes)) {
    System.debug(LoggingLevel.WARN, r.message);
}

for (Integer i = 0; i < requests.size(); i++) {
    System.debug(LoggingLevel.WARN, requests[i].farmerName + ' ' + requests[i].farmerPhone + ' -> case ' + created[i].caseNumber + ' (' + created[i].message + ')');
}
