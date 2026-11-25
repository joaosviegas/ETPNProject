# Worked example: invoice approval (Exhibit 10)

| File | Contents |
|---|---|
| `process.bpmn` | The level-2 model: three agents, three systems, two user tasks, the wait for the bank |
| `invoice_automation_workbook.xlsx` | The workbook the page built from `process.bpmn`, filled in as Exhibit 10 describes |
| `context/` | The documents the three agents cite in the Context documents column: `extraction-fields.md`, `validation-rules.md`, `payment-policy.md` |
| `invoice_automation.zip` | The automation package the page generated from the files above |

To see the page at work: open `bpmn_bimp_workbench.html` and, in step 2, load `process.bpmn`, `invoice_automation_workbook.xlsx` and the three files of `context/`. The page reports no errors and no warnings, and the zip it generates is the same as `invoice_automation.zip`.
