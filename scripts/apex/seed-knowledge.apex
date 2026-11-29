// GENERATED from data/articles.json – do not edit by hand; regenerate instead.
// Seeds and publishes the Farm360 Tomato Knowledge articles. Titles that already exist are skipped.
// Run: sf apex run --target-org <your-org-alias> --file scripts/apex/seed-knowledge.apex
// IsVisibleInApp is not createable in this org (describe: createable=false); Lightning Knowledge sets it.

// title | urlName | symptoms (HTML) | treatment (HTML) | weather caution | escalate if
List<List<String>> articles = new List<List<String>>{
    new List<String>{
        'Early Blight',
        'early-blight',
        '<ul><li>brown spots with rings on lower leaves</li><li>yellow area around the spots</li><li>lower leaves drying and falling off</li><li>dark sunken patch on fruit near the stalk</li></ul>',
        '<ol><li>Pick off and destroy spotted lower leaves; do not leave them in the field.</li><li>Water at the base of the plant in the morning, not over the leaves, and keep space between plants for air flow.</li><li>Spray a copper-based or other protective fungicide recommended for tomato, covering both sides of the leaves.</li><li>Next season, do not plant tomato, potato, chilli or brinjal in the same field.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not spray if rain is expected within a few hours or when the wind is strong.',
        'Spots spread to upper leaves or fruit even after spraying.'
    },
    new List<String>{
        'Late Blight',
        'late-blight',
        '<ul><li>large dark wet-looking patches on leaves</li><li>white fuzzy growth under leaves in the morning</li><li>black patches on stems</li><li>hard brown greasy patches on fruit</li><li>plants dying quickly in cool wet weather</li></ul>',
        '<ol><li>Uproot and destroy badly affected plants at once; do not compost them.</li><li>Stake plants, remove extra lower leaves and avoid wetting the leaves when watering.</li><li>Spray a fungicide recommended for late blight on tomato; protect healthy plants nearby as well.</li><li>After harvest, remove all crop waste and do not plant tomato or potato in that field next season.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not spray just before rain, as it washes the fungicide off; cool, cloudy, wet days are when the disease spreads fastest.',
        'The disease reaches new plants within 2-3 days.'
    },
    new List<String>{
        'Leaf Curl Virus',
        'leaf-curl-virus',
        '<ul><li>leaves curling upward and cupping</li><li>small crinkled yellow leaves</li><li>plant stunted and bushy</li><li>very few flowers or fruits</li></ul>',
        '<ol><li>There is no cure for an infected plant; uproot and destroy curled plants early so they do not spread the virus.</li><li>Control whitefly, which carries the virus: put up yellow sticky traps and spray a neem-based product or an insecticide recommended for whitefly.</li><li>Keep the field and borders free of weeds.</li><li>Next season, use a virus-tolerant variety and raise seedlings under insect-proof net.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not spray in strong wind or in the hot midday sun.',
        'More than 10% of plants show leaf curl.'
    },
    new List<String>{
        'Bacterial Wilt',
        'bacterial-wilt',
        '<ul><li>plant wilting suddenly while leaves stay green</li><li>plant droops in the afternoon and recovers at night</li><li>brown colour inside the stem when cut</li><li>milky liquid comes out of cut stem in water</li></ul>',
        '<ol><li>Uproot wilted plants with the soil around the roots and destroy them away from the field.</li><li>No spray cures this disease; clean tools and do not let water from the affected patch flow to healthy plants.</li><li>Improve drainage and avoid waterlogging.</li><li>Grow non-host crops such as cereals in this field for the next seasons, and avoid tomato, brinjal, chilli and potato there.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not flood-irrigate after heavy rain, because standing water spreads the bacteria.',
        'Wilting spreads to neighbouring plants within a week.'
    },
    new List<String>{
        'Fruit Borer',
        'fruit-borer',
        '<ul><li>round holes in tomato fruits</li><li>green caterpillar inside the fruit</li><li>fruits rotting with droppings near the hole</li><li>holes in flower buds</li></ul>',
        '<ol><li>Pick and destroy bored fruits and any caterpillars you see.</li><li>Put up pheromone traps to check moth numbers, and bird perches in the field.</li><li>When young caterpillars are seen, spray a biological product such as a Bt-based or NPV-based spray.</li><li>If damage keeps increasing, use an insecticide recommended for tomato fruit borer.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Spray in the early morning or evening, not in strong wind or when rain is expected.',
        'More than 10% of fruits have borer holes.'
    },
    new List<String>{
        'Whitefly',
        'whitefly',
        '<ul><li>tiny white insects fly up when leaves are shaken</li><li>small white insects under the leaves</li><li>sticky leaves with black coating</li><li>leaves turning yellow</li></ul>',
        '<ol><li>Put up yellow sticky traps across the field.</li><li>Remove weeds and heavily infested lower leaves.</li><li>Spray a neem-based product or insecticidal soap, covering the underside of the leaves.</li><li>If numbers stay high, use an insecticide recommended for whitefly, and do not use the same type again and again.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not spray in the hot midday sun or in strong wind; spray in the early morning or evening.',
        'Leaf curling appears on plants along with whitefly, which can mean a virus.'
    },
    new List<String>{
        'Blossom End Rot',
        'blossom-end-rot',
        '<ul><li>dark sunken patch at the bottom of fruit</li><li>black leathery bottom on tomatoes</li><li>wet-looking spot at the bottom of green fruit</li></ul>',
        '<ol><li>This is not a disease; it comes from too little calcium reaching the fruit, mostly due to uneven watering. Water regularly and evenly, without letting the soil dry out and then flooding it.</li><li>Spread mulch around plants to keep soil moisture even.</li><li>Do not give too much nitrogen fertiliser; get a soil test and add a calcium source only if the test shows it is needed.</li><li>Remove affected fruits; they will not recover.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not apply fertiliser just before heavy rain, as it gets washed away.',
        'New fruits keep rotting 2 weeks after watering has been made regular.'
    },
    new List<String>{
        'Nitrogen Deficiency',
        'nitrogen-deficiency',
        '<ul><li>older lower leaves turning pale yellow</li><li>whole plant light green</li><li>slow growth with thin stems</li><li>small leaves and few fruits</li></ul>',
        '<ol><li>Get a soil test to confirm what the soil is short of.</li><li>Add well-rotted farmyard manure or compost.</li><li>Apply a nitrogen fertiliser in small split doses instead of all at once.</li><li>Do not give too much nitrogen, as the plant then makes leaves instead of fruit.</li></ol><p>Follow the product label and your local agriculture officer.</p>',
        'Do not apply nitrogen fertiliser just before heavy rain or on waterlogged soil.',
        'Yellowing spreads to the new top leaves or does not improve 2 weeks after feeding.'
    }
};

Set<String> titles = new Set<String>();
for (List<String> a : articles) {
    titles.add(a[0]);
}
Set<String> existing = new Set<String>();
for (Knowledge__kav k : [SELECT Title FROM Knowledge__kav WHERE Title IN :titles AND Language = 'en_US']) {
    existing.add(k.Title);
}

List<Knowledge__kav> toInsert = new List<Knowledge__kav>();
for (List<String> a : articles) {
    if (existing.contains(a[0])) {
        System.debug(LoggingLevel.WARN, 'SKIPPED (exists): ' + a[0]);
        continue;
    }
    toInsert.add(new Knowledge__kav(
        Title = a[0],
        UrlName = a[1],
        Crop__c = 'Tomato',
        Symptoms__c = a[2],
        Treatment__c = a[3],
        Weather_Caution__c = a[4],
        Escalate_If__c = a[5],
        IsVisibleInPkb = true,
        IsVisibleInCsp = true
    ));
}
insert toInsert;

// publishArticle has no bulk variant: one call per article (8 at most).
for (Knowledge__kav k : [SELECT KnowledgeArticleId, Title FROM Knowledge__kav WHERE Id IN :toInsert]) {
    KbManagement.PublishingService.publishArticle(k.KnowledgeArticleId, true);
    System.debug(LoggingLevel.WARN, 'PUBLISHED: ' + k.Title);
}
System.debug(LoggingLevel.WARN, 'Inserted and published ' + toInsert.size() + ', skipped ' + existing.size() + '.');
