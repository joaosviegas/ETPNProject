# Step 4 - Process automation with agents (group 14)

| File | Contents |
|---|---|
| `ETPN-G14-L2-happy-path.bpmn` | Level-2 model of the happy path (João). |
| `L2_model_notes.md`, `L2_workbook_values.md` | Design notes and the values typed into the workbook (João). |
| `ETPN-G14-L2-workbook.xlsx` | The workbook from step 1 of `bpmn_bimp_workbench.html`, filled with `L2_workbook_values.md` (plus the review override below). |
| `ETPN-G14-sim_auto.zip` | Deliverable: the automation package generated in step 2 (no errors, no warnings), the workbook and the BIMP results. |
| `bimp/` | The four BIMP models, the upload-ready copies, `bimp_results.md` (five runs per scenario: means, ranges and every run) and `bimp_runs.json` (raw values of the 20 runs). |
| `agents_catalogue.md` | The eight agents (AG1-AG8) of Part 4(c). |
| `part4_activity_allocation.csv` | One row per task of `Step3_TOBE.bpmn` with its executor (Part 4(b)). |
| `part4_capacity_model.py`, `part4_capacity.xlsx` | Capacity with agents on top of the Part 3(d) central scenario (Part 4(e)). |

Change to `L2_workbook_values.md`: in the two scenarios without agents, `Flow_Review` = 0 and `Flow_NoReview` = 1 (no separate L1 review when L1 already classifies every ticket).

## Full TO-BE with agents (`deliverables/ETPN-G14-TO-BE.bpmn`)

The TO-BE to submit is the Part 3 model (`Step3/Step3_TOBE.bpmn`) with the agents of Part 4, as Exhibit 9 asks ("the exception paths of the agents belong to the full TO-BE model of Part 4"):

- the six activities an agent executes are Script Tasks: Validate Request Data (AG1), Match Known Solution (AG3), Assess Request & Draft Estimate (AG8), Record Outcome & Draft Knowledge (AG7), Register Vendor Submission (AG4), Register Problem (AG7); two new Script Tasks come before the person's task: Draft Change Risk & Rollback (AG5, before the three Assess ... Change tasks) and Triage Security Alerts (AG6, before Analyse Security Alert);
- each has a timer boundary event (no answer in 2 minutes) and an error boundary event; both lead, through a merge gateway, to whoever does the work without the agent (new tasks: Record Outcome Without Draft, Submit Vendor Case);
- low confidence: the agent writes it and the next gateway or person tests it (AG1: branch "Low confidence, application, on-call or manual review");
- a non-interrupting event sub-process "Security Incident Caused by an Agent" (Infrastructure L3 & Security lane): Stop Agent & Preserve Logs, Analyse Agent Incident & Revert Action, Significant incident? → Page CISO & Start NIS2 Deadlines, Return Agent to Shadow Mode.

The layout of the Part 3 model is unchanged. If `Step3_TOBE.bpmn` changes, regenerate the file (needs `pip install lxml`):

    python3 deliverables/Step4/build_tobe_agents.py deliverables/Step3/Step3_TOBE.bpmn deliverables/ETPN-G14-TO-BE.bpmn

The script stops with an error if an element it edits has been renamed or removed.
