# Farm360AI – hackathon submission

| Field | Answer |
| --- | --- |
| Team name | `<TEAM NAME>` |
| Repository link | `<REPO URL>` |
| Live site URL | `<SITE URL>` |

## Project title

Farm360 – AI crop doctor and district outbreak alerts for small farmers

## Industry track

Agriculture

## Problem statement

Small tomato farmers in Maharashtra often can't reach an agronomist quickly or cheaply when a crop problem appears. They guess at treatments, overspray, or act too late, and losses spread. A disease outbreak in a district is usually noticed only after many farms are hit, because nobody connects the individual reports.

## Intended users

- **Smallholder tomato farmers** in Nashik, Pune, Ahmednagar and Satara, using a basic smartphone.
- **Agronomists** who review serious or uncertain cases and approve outbreak alerts.
- **Farmer Producer Organisations (FPOs)** and partners, who get anonymous district trends.

## Solution overview

Farm360 is a free, mobile-first website with an Agentforce agent. A farmer describes the problem in plain words. The agent asks short follow-up questions and diagnoses only from reviewed Knowledge articles. It checks the weather before suggesting any spray, then gives simple numbered steps using product types, never brands or doses. Every problem becomes a tracked case. High-severity or low-confidence cases go straight to an agronomist queue. When 3 or more verified farmers report the same issue in one district within 7 days, a draft outbreak alert is created; once an agronomist approves it, it appears as a banner on the public site.

## Key features

- **Diagnosis:** conversational diagnosis grounded in 8 reviewed Tomato Knowledge articles.
- **Weather-aware advice:** a live 48-hour rain outlook (Open-Meteo) before any spray recommendation.
- **Tracked cases:** a case for every problem, with a case number the farmer can quote later.
- **Escalation:** automatic escalation to Agronomist_Queue when severity is High or confidence is Low.
- **Case status:** secure lookup by case number and phone together, plus treatment outcome recording.
- **Outbreak detection:** district-level detection with agronomist approval before anything goes public.
- **Mobile-first site:** works at 360px width, with an alert banner, Knowledge library and privacy notice.
- **Privacy:** guests have no access to Case or Contact data; companies see only anonymous district trends.

## Tech stack

- **Salesforce Platform:** Apex, Lightning Web Components, custom metadata, permission sets.
- **Agentforce:** an agent with invocable Apex actions and Answer Questions with Knowledge.
- **Experience Cloud:** LWR public site with guest access and a custom chat component.
- **Service Cloud:** Cases, Omni-Channel and the Agronomist_Queue queue.
- **Salesforce Knowledge:** 8 Tomato crop-problem articles.
- **Open-Meteo:** forecast API, with no key, through a Named Credential.
- **Development tools:** Salesforce CLI, and Claude Code as AI coding assistant. Knowledge content was drafted with AI and reviewed by the team.

## Agent workflow

1. The farmer opens the site and starts a chat (the farm360Chat window, which talks to Farm360 Assistant through Farm360ChatController).
2. The agent asks for any missing crop, district, symptoms and percentage of the field affected, at most two questions at a time.
3. **Answer Questions with Knowledge** finds the matching article. The suspected issue is set to the article's exact title; if nothing matches, confidence is Low.
4. **Get Weather Outlook** runs before any spray advice, and its advice is included in the reply.
5. The agent gives numbered treatment steps using product types only.
6. The agent asks for the farmer's name and phone, then calls **Create Crop Case** and shares the case number. High severity or Low confidence routes the case to Agronomist_Queue.
7. Later, the farmer gives the case number and phone. **Get Case Status** reports progress and records Resolved or Not Resolved. **Escalate To Agronomist** hands the case to a human on request.
8. In the background, CaseTrigger runs the outbreak check. Draft alerts wait for agronomist approval before they appear on the site banner.

## Setup

See [README.md](../README.md#setup):
- deploy the project;
- create the data library, assign permission sets, activate the agent and publish the site;
- run `seed-knowledge`, `demo-reset` and `demo-seed`, in that order.
