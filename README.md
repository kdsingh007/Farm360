# Farm360AI

**An AI crop doctor and early outbreak warnings for small tomato farmers, built on Salesforce Agentforce.**

Small tomato farmers lose crops because expert advice is slow, costly or far away, and local outbreaks are
spotted too late. Farm360 is a free, mobile-first website for farmers in Nashik, Pune, Ahmednagar and
Satara (Maharashtra, India). A farmer describes the problem in plain words and chats with the
**Farm360 Assistant** agent:

1. The agent asks short follow-up questions.
2. It diagnoses only from reviewed Knowledge articles.
3. It checks the weather before suggesting any spray.
4. It records every problem as a tracked case and sends serious or uncertain cases to an agronomist.

When 3 or more verified farmers report the same issue in one district within 7 days, Farm360 drafts an
outbreak alert. Once an agronomist approves it, the alert appears as a banner on the public site.
WEBSITE LINK: https://orgfarm-ed95857737-dev-ed.develop.my.site.com/agent/

## Architecture

```mermaid
flowchart LR
    Site["Farm360 site<br/>(Experience Cloud LWR, guest)"] --> Chat["farm360Chat (LWC)"]
    Chat --> CC["Farm360ChatController"]
    CC --> Agent["Farm360 Assistant<br/>(Agentforce)"]

    Agent --> K["Answer Questions with Knowledge"]
    Agent --> W["Get Weather Outlook"]
    Agent --> CR["Create Crop Case"]
    Agent --> CS["Get Case Status"]
    Agent --> E["Escalate To Agronomist"]

    K --> KB[("Knowledge:<br/>8 Tomato articles")]
    W --> OM["Open-Meteo API"]
    CR --> Case[("Case: Crop_Issue")]
    CS --> Case
    E --> Q["Agronomist_Queue"]
    CR -- "High severity or<br/>Low confidence" --> Q

    Case --> Trig["CaseTrigger"]
    Trig --> Check{"3+ verified farmers,<br/>same issue and district,<br/>within 7 days?"}
    Check -- yes --> Alert[("Outbreak_Alert__c<br/>Draft")]
    Alert --> Approve["Agronomist approves"]
    Approve --> Banner["farm360AlertBanner"]
    Banner --> Site
    Site --> Lib["Knowledge library<br/>(Farm360LibraryController)"]
```

## What's in the repo

All metadata lives in `force-app/main/default`.

| Area | Components |
| --- | --- |
| **Data model** | Case fields (Crop, District, Symptoms, Suspected Issue, Severity, Confidence, Treatment Advised, Weather Note, Farmer Phone, Phone Verified, Outcome, Chat Summary), Case record type `Crop_Issue`, `Outbreak_Alert__c`, `District__mdt` with coordinates for 4 districts, Knowledge fields (Crop, Symptoms, Treatment, Weather Caution, Escalate If), `Agronomist_Queue` |
| **Agent** | Bot, Agent Script bundle and planner bundle for `Farm360_Assistant`. Topics: crop diagnosis and case follow-up |
| **Agent actions (invocable Apex)** | `Farm360WeatherService` (Get Weather Outlook), `Farm360CreateCaseAction` (Create Crop Case), `Farm360CaseStatusAction` (Get Case Status, which also records the outcome), `Farm360EscalateAction` (Escalate To Agronomist), and the shared logic in `Farm360CaseService` |
| **Outbreak detection** | `CaseTrigger` → `CaseTriggerHandler` → `Farm360OutbreakService` creates Draft alerts. `OutbreakAlertTrigger` → `OutbreakAlertTriggerHandler` writes the alert message on approval |
| **Site** | Experience Cloud LWR site `Farm360AI`, with LWCs `farm360Header`, `farm360Hero`, `farm360AlertBanner`, `farm360Chat`, `farm360HowItWorks`, `farm360SolvedProblems`, `farm360LibraryLink`, `farm360TrustNotice` and `farm360Footer`. Apex: `Farm360AlertController`, `Farm360ChatController`, `Farm360LibraryController` |
| **Weather** | External Credential `WeatherNoAuth` and Named Credential `Open_Meteo` |
| **Chat channel** | Messaging channel and Embedded Service deployment `Farm360_Web_Chat` |
| **Security** | Permission sets `Farm360_Agent_Access`, `Farm360_Agent_Tools`, `Farm360_Agronomist`, `Farm360_Guest_Alerts`, and the site guest profile `Farm360AI Profile` |
| **Content and scripts** | `data/articles.json` holds the 8 Tomato articles. `scripts/apex/seed-knowledge.apex` publishes them. `demo-reset.apex` and `demo-seed.apex` reset and seed the demo data |

## Setup

You need a Developer Edition org with Agentforce, Knowledge, Experience Cloud and Data Cloud enabled.

1. Deploy the metadata:
   ```sh
   sf project deploy start --source-dir force-app --target-org <your-org-alias>
   ```
   The site and bot files use placeholder usernames (`your-admin-username@example.com`,
   `your-agent-user@example.com`). Replace them with real users in your org before deploying, and add
   your agronomists to `Agronomist_Queue` afterwards.
2. Seed and publish the Knowledge articles:
   ```sh
   sf apex run --file scripts/apex/seed-knowledge.apex --target-org <your-org-alias>
   ```
3. In Setup, create an Agentforce data library on the Knowledge articles named
   `Farm360_Tomato_Knowledge`. Then assign `Farm360_Agent_Access` and `Farm360_Agent_Tools` to the agent
   user, and activate the agent.
4. Assign `Farm360_Guest_Alerts` to the site guest user, then publish the site.
5. Load the demo data:
   ```sh
   sf apex run --file scripts/apex/demo-reset.apex --target-org <your-org-alias>
   sf apex run --file scripts/apex/demo-seed.apex  --target-org <your-org-alias>
   ```
   Demo data uses only the phones +91 90000 00001 to +91 90000 00009. `demo-reset` deletes only those
   cases, plus all outbreak alerts.

Run the tests:

```sh
sf apex run test --class-names Farm360CaseActionsTest --class-names Farm360OutbreakTest \
  --class-names Farm360WeatherServiceTest --class-names Farm360AlertControllerTest \
  --class-names Farm360LibraryControllerTest --class-names Farm360ChatControllerTest \
  --result-format human --code-coverage --target-org <your-org-alias>
```

## Security

- **Guest access:** the site guest profile can read Knowledge and nothing else. It has no access to
  Case, Contact, Account or `Outbreak_Alert__c`.
  - Alerts reach the site only through `Farm360AlertController`, which returns Approved alerts from the
    last 7 days.
  - The chat and library controllers return no Case or Contact data.
  - Each `without sharing` class documents why in a comment.
- **Case lookups** must match both the case number and the farmer's phone, so a farmer can never see
  another farmer's case.
- **Phone verification:** `Phone_Verified__c` is **demo only**. A real release must set it only after
  an OTP check.
- **Agent actions** never throw. They return a friendly message instead.
- The agent gives product types only, never brand names or doses.

## Tools and third-party components

- **Salesforce Platform:** Apex, Lightning Web Components, Experience Cloud, Knowledge, Service Cloud
  and Omni-Channel.
- **Agentforce:** the agent, its Apex actions and Answer Questions with Knowledge.
- **[Open-Meteo](https://open-meteo.com):** free weather forecast API with no key.
- **Salesforce CLI** and **Claude Code** (AI coding assistant), used to write code, metadata and docs.
- **Knowledge content:** drafted with AI and reviewed by the team. It is not a substitute for advice
  from a local agriculture officer.

## Business model

Farm360 is free for farmers. Organisations that benefit from healthier crops and early warnings pay
for it:

- **Farmer Producer Organisations** subscribe to serve and monitor their members.
- **Agri-input companies** sponsor the service. They see anonymous district-level trends, never
  farmers' personal data.
- **Crop insurers** pay for verified, early outbreak signals.

## Future work

- OTP phone verification.
- Rate limiting.
- Scheduled follow-ups asking whether the treatment worked.
- WhatsApp channel.
- Voice input and output.
- Marathi and Hindi.
- Photo-based diagnosis.
- Agronomist and FPO dashboards.
