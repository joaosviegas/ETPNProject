# L2 model notes (ETPN-G14-L2-happy-path.bpmn)

Level-2 happy-path model of an infrastructure incident, built to Exhibit 9 for `bpmn_bimp_workbench.html`. Values for the workbook are in `L2_workbook_values.md`.

## 1. Shape of the model

One pool and one process, 32 nodes: 17 activities, 10 exclusive gateways, 1 message start event, 2 named end events and 2 intermediate message catch events. The 17 activities include one Receive Task. There are 37 sequence flows and 66 data associations. The `default` attribute is set on each of the 6 splits, and the 4 merges are separate gateways.

| Lane | Contents |
|---|---|
| Systems and agents | start, end events, waits, 4 agents, 8 system/rule tasks and gateways |
| L1 – Unified Service Desk | Review Classification |
| L2 – Infrastructure Operations | Confirm Diagnosis & Approve Action, Resolve Incident (L2), Action type? and resolve merge |
| L3 – Infrastructure L3 & Security | Resolve Incident (L3) |

**Happy path chosen:** the route where the engineer approves a known runbook. The brief's Part 4(f) example is "an incident raised on the portal and resolved at the second level", showing where a person approves and which agent, script or person acts. Both the runbook and the manual route fit it; I chose the runbook route because it shows all three executors. The default flows of the gateways follow the manual route (the most common, 0.75), so the happy path is not the default path. If you prefer the manual route, flip the flags of Resolve Incident (L2) and Execute Approved Runbook, and drop the vendor-response read from Resolve Incident (L2), because the manual route never writes `VendorCase`. The route: Create Ticket → Classify & Enrich → Collect Evidence → Diagnose & Match → Assign Resolver → Confirm & Approve → Execute Approved Runbook → Run Verification → Draft Knowledge → Record Outcome & Notify → Await Acceptance → Close Ticket. Everything else is marked "Happy path: No" in the Activities sheet. These are the information loop, classification review, L3 resolution, vendor case and manual L2 resolution. They keep simulation data only, but I still gave them forms, prompts and services, so the package is complete if you later move the happy path.

## 2. Design choices

- **Lane "Systems and agents".** The workbench does not need every node in a lane: only User Task lanes become Teams, which I checked by running its own `readModel()`. I still followed the invoice example and put the non-human nodes in a top lane. I used your name "Systems and agents" instead of the example's "AI agents and systems"; the name has no effect.
- **Waits.** "Customer Responds" and "Vendor Responds" are intermediate message catch events, as in the teacher's AS-IS model. "Await Customer Acceptance" is a Receive Task, as you asked. Each wait has a data output association. The workbench reads catch-event associations as direct children, so I put `dataOutput`, `dataOutputAssociation` and `outputSet` there in schema order.
- **7-day tacit acceptance.** No timer or boundary event is allowed, so the wait's duration is the mix of reply (38%) and 7 days (62%), computed in `L2_workbook_values.md`. In the automation package the ITSM timer signals the wait with `Ticket.acceptance` = tacit.
- **Conditions** are `xsi:type="tFormalExpression"` with single-quoted strings, as in the invoice example (`${Ticket.route == 'L3'}`); your brief wrote double quotes, and both are valid JUEL. Booleans are unquoted.
- **"Classification needs review?"** follows another gateway directly, with no activity in between. This is the "direct condition" of Exhibit 10, valid because Classify & Enrich writes `Ticket.needsReview` on every path that reaches it (checked below). The same holds for "Resolver level?" (right after Assign Resolver, which writes `Ticket.route`) and "Action type?" (after Confirm & Approve).
- **Assign Resolver is a Business Rule Task**, not an agent (AI Act Annex III, Exhibit 11). The rule uses only ticket data, not engineer characteristics or performance.
- **Merge gateways are named** ("info merge", "review merge", "resolve merge", "final work merge") so that bpmnlint's `label-required` has no reports.
- **Rework after failed verification** goes back to Resolve Incident (L2) for every case, including L3 and runbook cases. This is a stated simplification: the L2 engineer reworks. Rework repeats the work at full duration (the Teacher's approximation; Exhibit 7 says 50%).
- **Agents and risk.** No agent approves or acts on client systems. Approval is at "Confirm Diagnosis & Approve Action" (L2 engineer, who also approves a vendor escalation). Runbooks run only after that approval.
- **L3 capacity.** The director's ≈40% is left out of the L3 team (2 people: L3-NET, L3-DC). With the 15% project time, 2 × 0.85 = 1.7, rounded to 2.

## 3. Additions beyond your list (please confirm)

1. **Confirm Diagnosis & Approve Action also writes `Diagnosis [confirmed]`**, besides `Action [approved]`. The gateway "Action type?" tests `Diagnosis.proposedAction`, the engineer may change it, and the task's form cites it; the workbench requires the object to be associated with the task (rule 5).
2. **Execute Approved Runbook also writes `Ticket [resolved]`** (`Ticket.resolutionNotes`, `Ticket.status`). Without that, the runbook route would reach "Run Verification Checks" with no resolved ticket, and `Ticket.resolutionNotes` would not be written on every path. The Runbook Executor derives the notes from `Action.executionLog`.
3. **Extra writes to the Unified ITSM Records store** by Create Ticket, Request Customer Information and Close Ticket, because each creates or changes a record (Exhibit 11, check 2). Record Outcome & Notify Customer reads the store and also reads `Verification [done]`.
4. **Data store attributes.** Exhibit 9 rule 4 needs attributes for every data store, and the brief gives none. I added one or two for each of the five stores (in `L2_workbook_values.md`, section 13).
5. **Two extra Ticket states:** "on hold" and "client answered", and the state "completed" for the return from the client.
6. **Ticket.channel and Ticket.description** are written by Create Ticket (as you specified), and the description is rewritten by Customer Responds. I did not mark them "Data Input".
7. **Calibration of Resolve Incident (L2).** Resolve L2 is not the plain 38.1 / 42.5 mix of the teacher. I removed the diagnosis share (the evidence saving of Part 3) from it, because the Diagnose task now carries it; see section 5.

## 4. Validation

All checks ran on the final file. The scripts and the rendered diagram are not part of the deliverables.

### 4.1 Parsing and lint

- **XML:** well-formed.
- **bpmn-moddle:** 0 warnings (the invoice example also gives 0).
- **bpmnlint** (`bpmnlint:recommended`): 19 reports, 0 errors, 19 warnings. All 19 are `no-overlapping-elements` ("Element is outside of parent boundary") for the data objects and data stores. I placed them in a row above the pool, as the invoice example does; the same rule gives 10 warnings on `process.bpmn`. No other rule reports anything, so the data objects and stores were left outside the pool on purpose.
- **Workbench parser:** I loaded the workbench page in jsdom and ran its own `readModel()` on the model, and on `process.bpmn` as a control. For this model it returns 19 rows (the 17 activities, including the Receive Task, and the 2 message catch events), the 4 lanes and all 10 gateways with their defaults and conditions. It also returns the reads and writes with states stripped, and 0 manual tasks. The parse has the same shape as for the invoice example. The Resources sheet will get its Teams only from the three User Task lanes, so "Systems and agents" adds no resource.

### 4.2 Exhibit 9 checks that can be made on the model

| Check | Result |
|---|---|
| Exactly one start event; one pool, one process | pass |
| No manualTask, subProcess, boundaryEvent, eventBasedGateway, parallelGateway, inclusive gateway, link, timer or error event; no send tasks or throw events | pass |
| Every activity and wait has ≥ 1 data association | pass |
| Every User Task is in a person lane; every non-person node is in "Systems and agents"; every node is in a lane | pass |
| No gateway with > 1 incoming and > 1 outgoing | pass |
| Every split has exactly one default; every non-default flow has a name and a `${Object.attribute == value}` condition on the tested attribute; the default flows have none | pass |
| Every node reachable from the start and able to reach an end event | pass |
| Every end event named | pass |
| Every node, flow, lane, data object, data store and data association has DI; no two node or data shapes overlap | pass |

Total reported problems: 0.

### 4.3 Rules 6 and 7 (data flow, by script plus by hand)

The script computes, for each node, the attributes written on every path that reaches it (loops included), from the table of reads and writes in `L2_workbook_values.md` (section 13). The tests of the gateways:

| Gateway | Tests | Written by | Written on every path? |
|---|---|---|---|
| Information complete? | `Ticket.infoComplete` | Agent_ClassifyEnrich (first pass and again after the client's answer) | yes |
| Classification needs review? | `Ticket.needsReview` | Agent_ClassifyEnrich | yes (also after the loop) |
| Resolver level? | `Ticket.route` | Rule_AssignResolver | yes |
| Action type? | `Diagnosis.proposedAction` | Agent_DiagnoseMatch, possibly changed by Task_ConfirmApprove | yes |
| Service verified? | `Verification.passed` | Task_RunVerification | yes |
| Accepted? | `Ticket.acceptance` | Wait_AwaitAcceptance | yes |

Reads on the happy path (rule 6): every attribute read by the 12 happy-path activities is written earlier. This includes `Ticket.resolutionNotes`, read by Run Verification, Draft Knowledge and Record Outcome, which on this route is written by Execute Approved Runbook (see addition 2). On the other branches it is written by Resolve L2 or Resolve L3.

One conditional read: Resolve Incident (L2) shows `VendorCase.vendorResponse`, which is written only on the vendor path. The form field is optional and the activity is not on the happy path.

Rules 3, 5, 9, 10 and 13 of the page: rule 5 was checked by script on the markdown (every attribute cited in a prompt or form exists in the data model and its object is associated with that activity). Rules 9, 10 and 13 were checked by reading the tables: each agent has a prompt, hand-over conditions and at least 2 tests; each User Task has a form with a write field; the three User Task lanes are Teams in the Resources sheet. I did not run step 2 of the page with a filled workbook, so the page's own report has not been seen; the checks above reproduce its rules.

## 5. Assumptions and open points

1. **Verification (resolved).** With agents, "Run Verification Checks" is read-only scripts. Without agents it is overridden to the L2 engineer, Tri(2,5,15) (Exhibit 7, Teacher), so the comparison with the redesign is not optimistic.
2. **Runbook credit (resolved).** The two Part 3 statements agree. In Part 3, "Match Known Solution" (`Activity_1ugrpye`, 25% × 90%) is a match that the engineer applies by hand, and "no credit for runbook execution" means no automated execution. So 0.22 holds in every scenario. Without agents, Execute Approved Runbook is overridden to L2 at Tri(5,10,30): the engineer applies the solution by hand.
3. **Vendor share (resolved).** 0.03, as in the Teacher's AS-IS (6% of hardware tickets over all L2 tickets).
4. **Review rate (0.15)** and **Confirm & Approve Tri(2,5,10)** are our estimates; Exhibit 7 gives neither. The L3 share (0.15) is the Teacher's estimate.
5. **Without agents, Resolve L3** keeps 43.9 / 59.5, so the L3 cases get the diagnosis effort at L2 (Tri(2,6,12)), where the Teacher's AS-IS has it inside the L3 value (53.3). The difference is under 3 minutes on 15% of cases.
6. **Draft Knowledge without agents (resolved)** goes to Systems with FIXED 0. In the full TO-BE `t_resolve` is a Service Task, and specialists write articles only for verified L3 solutions. Putting 5 min per case on L3 would have added about 40 hours a month to a two-person team that Part 3 never planned for.
7. **Prepare Vendor Case** has no human review in this model: the engineer approves the escalation at "Confirm Diagnosis & Approve Action" and the ITSM sends the case. The agent's exception path (incomplete case) belongs to the full TO-BE, as Exhibit 9 says.
8. **Layout.** The data objects and stores are in a row above the pool, as in the invoice example, so the dotted associations are long and cross each other. Move them in Camunda Modeler if you want a cleaner picture; nothing in the model depends on their position. I checked the layout in a rendered image; I did not open the file in Camunda Modeler itself.
9. **Location.** The three files are in `report/Step4/`.

## 6. Allocation list for Part 4(b)

| Executor | Element id | Name | Lane | Happy path |
|---|---|---|---|---|
| AI agent (Script Task) | Agent_ClassifyEnrich | Classify & Enrich Ticket | Systems and agents | Yes |
| AI agent | Agent_DiagnoseMatch | Diagnose & Match Known Error | Systems and agents | Yes |
| AI agent | Agent_PrepareVendorCase | Prepare Vendor Case | Systems and agents | No |
| AI agent | Agent_DraftKnowledge | Draft Knowledge Article | Systems and agents | Yes |
| Person (User Task) | Task_ReviewClassification | Review Classification | L1 – Unified Service Desk | No |
| Person | Task_ConfirmApprove | Confirm Diagnosis & Approve Action | L2 – Infrastructure Operations | Yes |
| Person | Task_ResolveL2 | Resolve Incident (L2) | L2 – Infrastructure Operations | No |
| Person | Task_ResolveL3 | Resolve Incident (L3) | L3 – Infrastructure L3 & Security | No |
| System (Service Task) | Task_CreateTicket | Create Ticket | Systems and agents | Yes |
| System | Task_RequestInfo | Request Customer Information | Systems and agents | No |
| System | Task_CollectEvidence | Collect Evidence | Systems and agents | Yes |
| System | Task_ExecuteRunbook | Execute Approved Runbook | Systems and agents | Yes |
| System | Task_RunVerification | Run Verification Checks | Systems and agents | Yes |
| System | Task_RecordNotify | Record Outcome & Notify Customer | Systems and agents | Yes |
| System | Task_CloseTicket | Close Ticket | Systems and agents | Yes |
| Decision table (Business Rule Task) | Rule_AssignResolver | Assign Resolver | Systems and agents | Yes |
| Wait (message catch) | Wait_CustomerResponds | Customer Responds | Systems and agents | No |
| Wait (message catch) | Wait_VendorResponds | Vendor Responds | Systems and agents | No |
| Wait (Receive Task) | Wait_AwaitAcceptance | Await Customer Acceptance | Systems and agents | Yes |

Counts: 4 agents, 4 User Tasks, 7 Service Tasks, 1 rule, 3 waits.

## 7. Mapping to the full TO-BE (`Step3_TOBE_final.bpmn`)

Names differ where the L2 model merges or renames steps. I kept the names you gave and list the TO-BE source here. The TO-BE is split into lanes whose ids and names do not match one to one; the lane names are matched by name.

| L2 model (id) | Full TO-BE task (name, id) | Remark |
|---|---|---|
| Start_IncidentRaised | "Request received" `se_phone` / portal start | the L2 model has a single portal start |
| Task_CreateTicket | Create Ticket `Activity_1jmdbl6` | same step |
| Agent_ClassifyEnrich | Retrieve Client & Contract Details `Activity_1dvcr6t`, Assess Initial Severity & Coverage `Activity_SetPriority`, Validate Request Data `Activity_051ttsu` | one agent does what the TO-BE splits into a lookup, a rule and L1 validation |
| Task_RequestInfo | Request Customer Information `Activity_098wwr3` | same name |
| Wait_CustomerResponds | Customer Responds `Event_1k1r21j` | same name; in the full model the deadline mechanism (`Start_DeadlineDue`, `Task_SendDeadlineNotification`) handles reminders |
| Task_ReviewClassification | Triage & Complete Request `ta_triage` | the L1 classification review path |
| Task_CollectEvidence | new in the L2 model | part of the effort inside Resolve Infrastructure Ticket `t_work_l2` in the TO-BE |
| Agent_DiagnoseMatch | Match Known Solution `Activity_1ugrpye` | the TO-BE step is a Service Task; here an agent proposes it |
| Rule_AssignResolver | Enrich & Assign Case `t_assign` | the TO-BE routing gateway "Next handling action?" `g_route` |
| Task_ResolveL3 | Resolve Complex Ticket `t_work_l3` | |
| Task_ConfirmApprove | new in the L2 model | the engineer's decision inside `t_work_l2` and after Match Known Solution |
| Task_ExecuteRunbook | new in the L2 model | runbook execution is not drawn in the TO-BE |
| Agent_PrepareVendorCase | Register Vendor Submission `t_vendor_l2` | |
| Wait_VendorResponds | External Support Response Received `ice_vendor_l2` | |
| Task_ResolveL2 | Resolve Infrastructure Ticket `t_work_l2` | |
| Task_RunVerification | no separate task: the "Verified" outcomes of `t_work_l2` / `t_work_l3` (link VERIFIED_OUTCOME) | new as an explicit step |
| Agent_DraftKnowledge | Record Outcome & Draft Knowledge `t_resolve` (draft half) | publication: Publish Validated Runbook `Activity_0hvcln9`, Publish Validated Known Error `Activity_07k0h5f`, off this path |
| Task_RecordNotify | Record Outcome & Draft Knowledge `t_resolve` (record half), Notify Customer `t_notify` | |
| Wait_AwaitAcceptance | Customer Accepts `ice_accept`, Customer Rejects `ice_reject`, 7 days without reply `ice_7d` | an event-based choice in the TO-BE |
| Task_CloseTicket | Close Case `t_close` | |
| End_Closed | Closed `ee_closed` | |
| End_Rejected | Resolution rejected `Event_0rzzkxg` (reopen: Reopen Case `t_reopen`) | |

Lanes: "Systems and agents" ↔ Unified ITSM Platform `l_ciso`; "L1 – Unified Service Desk" ↔ same name `l_cab`; "L2 – Infrastructure Operations" ↔ "Infrastructure Operations" `Lane_1y1mxvs` (the TO-BE also has "L2 – Technical Operations" `l_sm`); "L3 – Infrastructure L3 & Security" ↔ "Infrastructure L3 & Security" `Lane_1l1qc5m`.

Not in the L2 model (full TO-BE only): dispatcher and rounds, on-call, changes, security and NIS2 reporting, problem management, settlement, surveys, deadline mechanism and the exception paths of the agents.