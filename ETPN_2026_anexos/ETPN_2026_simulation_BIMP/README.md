# Simulation with BIMP and the automation package (Exhibit 9)

`bpmn_bimp_workbench.html` opens in any browser and works offline; your files never leave your computer.

1. Step 1: load your BPMN model and download the workbook, with one row per activity.
2. Fill in the yellow cells of the workbook (Exhibit 9) and save it as .xlsx. In the Agents sheet, name in Context documents the files each agent needs, such as the catalogue files of Exhibit 3.
3. Step 2: load the same model, the filled workbook and those context documents. You get one BIMP model per scenario and the automation package as a zip file, with each document in the context/ folder of the agents that cite it.
4. Upload each BIMP model to https://bimp.cs.ut.ee/simulator/; the scenario is already embedded.

## The AS-IS, ready to simulate (`asis/`)

| Folder | File | Contents |
|---|---|---|
| `tessera/` | `tessera_asis_bimp_model.bpmn` | Simulation copy of `tessera_asis_enunciado.bpmn` |
| | `tessera_asis_bimp_workbook.xlsx` | Its workbook, filled in with the parameters of Exhibit 7 |
| | `tessera_infrastructure_as-is__*_bimp.bpmn` | The BIMP models the page generated: the 2025 volume and 10% more |
| `helix/` | `helix_asis_bimp_model.bpmn`, `helix_asis_bimp_workbook.xlsx`, `helix_applications_as-is__*_bimp.bpmn` | The same for `helix_docflow_asis_enunciado.bpmn` |

BIMP simulates one start event and no event sub-processes. The simulation copies therefore differ from the models of `case_data/models` in three ways only: one start event followed by a gateway "Channel?" that splits the cases by channel; no client pool and no message flows; no event sub-processes (problem management and monthly reporting, which are not triggered by each ticket). Everything else, including the defects you assess in Part 1, is unchanged.

The sheet **Sources** of each workbook says where every value comes from: Exhibit 7 as given, derived from Exhibit 7 (with the calculation), or an estimate where Exhibit 7 gives none. Replace the estimates with your own and justify them in the report. Known approximations:

* BIMP gives each activity one resource and one duration. Where Exhibit 7 gives several durations for one activity (Work on Ticket at L1 and L2), the workbook uses one distribution with the same mean and standard deviation.
* Team sizes are whole numbers: L2 has 4 for 4.6 people less 15% on projects; L3 has 2 for 2.4 less 15%; the applications engineers 4 for 4.4.
* The CISO works only from 17:00 to 18:00 and the CAB only on Tuesdays 10:00-12:00, so their queues reproduce the waits of Exhibit 7; the dispatcher's rounds and the evening window of changes for 24x7 clients are timers.
* Cases arrive on business hours only; on-call cases then wait for the on-call timetable.
* Rework after a failed verification repeats the work at full duration (Exhibit 7: 50%).
* Waits for the client and vendors are elapsed time, so cycle times include them.

To change a scenario, edit the workbook and generate again in step 2 with the simulation copy of the model. The warnings that step 2 lists about data associations and gateway conditions concern the automation package, not the simulation.
