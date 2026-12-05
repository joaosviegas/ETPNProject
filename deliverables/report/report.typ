// ETPN 2026/2027 -- Project report, Group 14
// Deliverable name: ETPN-G14-report.pdf (max. 25 pages, figures included; Parts 1-4)

// Set to false to hide every grey placeholder note.
#let show-todos = true

#let todo(body) = if show-todos {
  block(
    width: 100%, inset: 8pt, radius: 2pt,
    fill: luma(242), stroke: (paint: luma(160), thickness: 0.6pt, dash: "dashed"),
    text(size: 9.5pt, fill: luma(80), style: "italic", body),
  )
}

#let figure-box(label, height: 6cm) = block(
  width: 100%, height: height,
  stroke: (paint: luma(160), thickness: 0.6pt, dash: "dashed"),
  align(center + horizon, text(size: 10pt, fill: luma(100), style: "italic", label)),
)

// Grid table with a bold, repeated header row.
#let grid-table(columns: (), header: (), ..cells) = {
  set text(size: 9.5pt)
  set par(justify: false)
  table(
    columns: columns,
    inset: 5pt,
    align: left + top,
    stroke: 0.5pt,
    table.header(..header.map(h => strong(h))),
    ..cells,
  )
}

// ---------------------------------------------------------------- template
#let project(
  group-number: "14",
  logo: image("ist_logo.png", width: 100%),
  //logo: none,
  students: (
    (number: "107482", name: "Pedro Henrique Ventura dos Santos Pais"),
    (number: "120490", name: "Miguel Ângelo Gonçalves da Silva"),
    (number: "123598", name: "Junzun He"),
    (number: "120206", name: "Afonso Betâmio de Almeida Castanheira Henriques"),
    (number: "109685", name: "João Sérgio Abreu Viegas"),
    (number: "120202", name: "Sara Domingues do Nascimento"),
    // Add one more line here for each extra member.
  ),
  year: "2026/2027",
  body,
) = {
  set document(
    title: "ETPN Project Report -- Group " + group-number,
    author: "Group " + group-number,
  )

  set text(font: "Liberation Serif", size: 11pt, lang: "en")
  set par(first-line-indent: 0pt, justify: false, leading: 0.48em)

  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set block(above: 1.5em, below: 1em)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set block(above: 1.2em, below: 0.8em)
  show heading.where(level: 3): set text(size: 11pt, weight: "bold")
  show heading.where(level: 3): set block(above: 1em, below: 0.7em)

  set page(paper: "a4", margin: (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2.5cm))

  // ------------------------------------------------------------ cover page
  page(footer: none)[
    #set align(center)

    #grid(
      columns: (18%, 76%),
      column-gutter: 6%,
      align: horizon,
      if logo == none { figure-box([IST logo], height: 2.4cm) } else { logo },
      [
        #text(size: 18pt, weight: "bold")[INSTITUTO SUPERIOR TÉCNICO]\
        #v(0.2cm)
        #text(size: 12pt)[Departamento de Engenharia Informática]
      ],
    )

    #v(2.3cm)
    #line(length: 100%, stroke: 0.8pt)
    #v(0.45cm)
    #text(size: 21pt, weight: "bold")[Business Processes Engineering and Technology]\
    #v(0.35cm)
    #text(size: 12pt)[ETPN 2026/2027 1st Semester]
    #v(0.45cm)
    #line(length: 100%, stroke: 0.8pt)

    #v(1fr)
    #text(size: 20pt, weight: "bold")[Project Report]\
    #v(0.4cm)
    #text(size: 16pt, weight: "bold")[Scaling the Service Desk at Tessera Managed Services]

    #v(1.6cm)
    #text(size: 14pt)[Group #group-number]
    #v(0.3cm)
    #table(
      columns: (3.6cm, 9.4cm),
      rows: 0.85cm,
      inset: 6pt,
      align: center + horizon,
      stroke: 0.7pt,
      [*IST ID*], [*Name*],
      ..students.map(s => ([#s.number], [#s.name])).flatten(),
    )

    #v(1fr)
    #text(size: 12pt)[#year]
  ]


  // -------------------------------------------------------------- body
  set page(
    footer: context align(center, text(size: 8pt)[
      ETPN -- Project Report -- Group #group-number -- Page #counter(page).display()
    ]),
  )
  counter(page).update(1) // page 1 = first page after the cover
 
  body
}
 
#show: project.with()
 
// =====================================================================
= Part 1 -- Process Modelling (BPMN 2.0)
 
== (a) Quality assessment of the AI-generated models
 
=== Syntactic quality
#todo[Infrastructure and applications models. State the method used.]
 
=== Semantic quality
#todo[Validity and completeness against the case text.]
 
=== Pragmatic quality
#todo[Understandability: labels, layout, size, structuredness.]
 
== (b) Improved AS-IS model
 
#figure(
  image("tessera.png", width: 100%),
  caption: [AS-IS -- Infrastructure line (Tessera)],
)

#figure(
  image("helix.png", width: 100%),
  caption: [AS-IS -- Applications line (Helix)],
)
 
=== Modelling assumptions
- *Infrastructure:* there is one on-call engineer at a time.
- *Infrastructure:* a reopened ticket goes back to dispatch. The case does not say
  where it goes; the starting model did the same.
- *Infrastructure:* an accepted quote sends the ticket back to dispatch, so that
  the quoted work is then done. The case does not say what follows acceptance
  (Exhibit 7 gives only "50% accepted"); case T-2025-01922 ends at the acceptance.
- *Infrastructure:* on-call work is done by second-line staff in an on-call role
  (case T-2025-00008: L2-02). The steps after the intervention (verify, resolve,
  confirm and close) come from the case text; the log records only the
  intervention (Exhibit 8: on-call work leaves no events).
- *Infrastructure:* change approval follows the manual's rule (the service manager
  approves minor-impact, low- or medium-risk changes; the CAB approves the rest),
  not the tool's configuration.
- *Infrastructure and applications:* the SLA clock is not modelled. No document
  says whether "on hold" or "pending" stops it.
 
== (c) Coverage and validation
 
We validated the AS-IS model in two ways. First, a completeness check of semantic
quality (Dumas et al., Ch. 5, process model quality assurance): every exception
path named in the brief is traced to the elements that model it. Second,
conformance checking by token-based replay (Ch. 11) against the two logs of the
documented process (Exhibit 8). The four infrastructure paths that the logs do
not contain are traced to the sentence of the case text they come from.
 
=== Exception paths
 
Element names are in italics; ids are given for gateways and where they help to
find an element in the file. The last column names the case of the
documented-process log that exercises the path.
 
#grid-table(
  columns: (0.8fr, 2fr, 0.9fr),
  header: ([Infrastructure path], [Where it is modelled], [Replayed case]),
 
  [Reclassification],
  [_Classify & Prioritise_ (`t_classify`, L1 lane), done on every channel after
   the merge `g_cls_in`. The task reviews the client's impact and urgency and may
   lower them; the new priority is the task's output, so no branch is needed.],
  [Every ticket case, e.g. T-2025-00014],
 
  [Misrouting and reassignment],
  [Flows "wrong technician" (`g_l2_out`) and "wrong technician for ticket"
   (`g_l3_out`) → _Reassign Ticket_ → `g_sm_in` → the next dispatch round
   (_Next dispatch round_) or "urgent (phoned through)" → _Assign Technician_.],
  [T-2025-01388 (from L3), T-2025-10292 (from L2)],
 
  [On hold and pending],
  [On hold: "waiting for client" → _Put On Hold (L1)_, _(L2)_, _(L3)_ → message
   event _Customer Responds_ of the same level → back to that level's _Work on
   Ticket_. Pending: see vendor cases.],
  [T-2025-02011 (L1), T-2025-10292 (L2), T-2025-01388 (L3)],
 
  [Vendor cases],
  ["needs vendor" → _Open Vendor Case (L2)_ or _(L3)_ → _Vendor Responds (L2)_ or
   _(L3)_ → back to the same _Work on Ticket_.],
  [T-2025-12616 (L2), T-2025-01388 (L3)],
 
  [Escalation between levels],
  [L1 "cannot solve" → `g_sm_in` → dispatch → `g_route`: "second line" or "third
   line" (the direct route that skips L2). From L2, "needs L3" → _Escalate to L3_
   → _Work on Ticket (L3)_.],
  [T-2025-12616 (L1→L2), T-2025-01388 (L2→L3)],
 
  [Change approval],
  [`g_route` "change request", or "needs change" from L2 or L3 → _Raise Change_ →
   `g_chg` → _Approve Change_ (service manager) or _Next CAB meeting (Tuesday)_ →
   _CAB Review_. See the next section.],
  [None (not in the log)],
 
  [Security escalation],
  [`g_type` "security alert" → _Analyse Security Alert_ → CISO and security
   committee lane. See the next section.],
  [None (not in the log)],
 
  [Out-of-scope requests],
  [`g_route` "out of scope, forward to commercial" → _Prepare and Send Quote_
   (Account management) → event-based gateway `evg_quote` → _Quote Accepted_
   (back to dispatch, `g_sm_in`) or _Quote Rejected_ → _Ticket closed (out of
   scope)_.],
  [T-2025-01922 (accepted); rejection not in the log],
 
  [Rejection and reopening],
  [In _Confirm Resolution and Close Ticket_: `evg_accept` → _Customer Rejects_ →
   _Reopen Ticket_ → end event _Resolution rejected_. After the sub-process,
   `g_res_ok` "resolution rejected" → `g_sm_in` (dispatch).],
  [T-2025-10292],
 
  [Tacit acceptance],
  [`evg_accept` → timer _7 days without reply_ (P7D) → _Close Ticket_. The other
   branches are _Customer Accepts_ and _Customer Rejects_.],
  [T-2025-00014, -01388, -02011 (tacit); T-2025-12616 (explicit)],
 
  [On-call path],
  [Start event _Urgent request outside business hours (on-call clients)_ in the
   _On-call Engineer_ lane → loop sub-process _Handle On-call Intervention_
   (_On-call intervention_, _Verify Service (On-call)_) → _Resolve Ticket
   (On-call)_ → `Gateway_02teyx8` → _Confirm Resolution and Close Ticket_.],
  [T-2025-00008 (open)],
)
 
// The last two rows are not in the brief's list; they cover the remaining
// applications paths of the log. Delete them if pages are short.
#grid-table(
  columns: (0.8fr, 2fr, 0.9fr),
  header: ([Applications path], [Where it is modelled], [Replayed case]),
 
  [Incomplete-form loop],
  [Sub-process _Triage and Complete Request_: _Triage Issue_ → `hx_ga_form`
   "Standard form incomplete" → _Request Missing Information_ → _Customer
   Responds_ → back to _Triage Issue_; "Standard form complete" leaves the
   sub-process.],
  [DOCF-1007, -1008, -1900],
 
  [Estimate and approval of time-pool requests],
  [`hx_ga_pool` "Time-pool contract" → _Estimate Effort (Senior Engineer)_ →
   `hx_ga_2d`: "2 days of effort or less" → _Work on Issue (App L2)_; "more than 2
   days of effort" → _Request Approval of Estimate_ → event-based gateway
   `hx_eva_appr` → _Customer Approves Estimate_ (→ work), _Customer Rejects
   Estimate_ → _Request not executed_, or _Customer Defers Estimate_ → _Request
   deferred by client_. After _Resolve Issue_, _Record Hours in Personal
   Spreadsheet_ → _Debit Effort from Time Pool_.],
  [≤ 2 days: DOCF-1002, -1020, -4013; approved: DOCF-1309; rejected: DOCF-1017;
   deferred: DOCF-1006],
 
  [Adapted vs. full managed model],
  [`hx_ga_model`: "adapted model" → _Send Recommendation_ → _Customer Applies
   Change_; "full managed model" → `hx_ga_chgreq`: "change request" → _Request
   Client Approval of Change_ → _Customer Approves Change_ → _Implement Fix or
   Change_; "incident or service request" → _Implement Fix or Change_.],
  [Adapted: DOCF-1001, -1002, -1003, -1008, -4013; full managed: DOCF-1007,
   -1009, -1015, -1020, -1900; with change approval: DOCF-1309],
 
  [Escalation to the product team or the vendor],
  [`hx_ga_out`: "unsolved incident in the product" → _Escalate to Product Team_ →
   _Work on Issue (App L3)_; "unsolved incident in a document-capture component"
   → _Open Vendor Case_ → _Vendor Responds_ (message flows with the vendor
   pool).],
  [DOCF-1900 (product), DOCF-4013 (vendor)],
 
  [On-call line],
  [Start event _Critical outage reported by phone (24x7 on-call)_ → _Handle
   Critical Outage On Call_ → _Resolve Issue_.],
  [DOCF-2214 (open)],
)
 
=== Replay of the documented-process logs
 
*Method.* We replayed every case of `tessera_infra_event_log_100.csv` (10 cases)
and `helix_docflow_event_log_100.csv` (15 cases) on `ETPN-G14-AS-IS.bpmn` by
token-based replay (conformance checking, Dumas et al., Ch. 11), with a script
written for the purpose. The extract `tessera_helix_tickets_event_log_100.csv`
is not replayed here; it is used in Part 2.
 
+ *Mapping.* Each log activity is mapped to one BPMN element (59 names: 35
  infrastructure, 24 applications). The script proposes the element with the
  most similar name; we checked every proposal and corrected 17 by hand (table
  below). Gateways and timers are never mapped, because the documented logs
  record no row for them (Exhibit 8).
+ *Variants.* Cases with the same trace form one variant: 9 infrastructure
  variants and 15 applications variants.
+ *Replay.* The script searches the model for a path that reproduces the trace
  with token semantics: parallel gateways split and join tokens; a sub-process
  is entered at its inner start event; a loop marker allows repetition; the
  start event of an event sub-process is a valid case start; elements the log
  does not record (gateways, timers, system steps) are passed silently.
+ *Acceptance rule.* Each case is classified by the `outcome` of its last
  event. A closed case passes only if every token reaches an end event (rule
  *End*). An open case passes if all its recorded events replay, in order, from
  a start event, even if tokens stay inside the model (rule *Prefix*). This
  follows the brief, Part 1(c): "a case the log leaves open counts when its
  recorded events are replayed; the problem record and the reporting cycles are
  cases of separate processes".
 
*Result.* Every case replays: 10 of 10 infrastructure cases and 15 of 15
applications cases. The 17 mappings corrected by hand are below; the other 42
map to the element with the same or the closest name and were accepted after
checking.
 
#grid-table(
  columns: (auto, 1.2fr, 1.4fr),
  header: ([Line], [Log activity], [Model element (id)]),
  [Infra], [Create ticket automatically], [_Create Ticket_ (`t_create`)],
  [Infra], [Register ticket and choose category], [_Register Ticket_ (`t_register`)],
  [Infra], [Client responds (L2), (L3)],
  [_Customer Responds (L2)_, _(L3)_ (`ice_cl2`, `ice_cl3`)],
  [Infra], [Forward to commercial and prepare quote],
  [_Prepare and Send Quote_ (`t_quote`)],
  [Infra], [Client accepts quote], [_Quote Accepted_ (`ice_q_acc`)],
  [Infra], [Mark ticket as resolved (L1), (L2), (L3)],
  [_Resolve Ticket (L1)_, _(L2)_, _(L3)_ (`Activity_0acbp8o`, `t_resolve`,
   `Activity_0aubftz`)],
  [Infra], [Notify client of resolution], [_Notify Customer_ (`t_notify`)],
  [Apps], [Triage issue and check the standard form], [_Triage Issue_ (`hx_ta_triage`)],
  [Apps], [Client replies], [_Customer Responds_ (`hx_ica_reply`)],
  [Apps], [Estimate approved, Estimate rejected],
  [_Customer Approves Estimate_, _Customer Rejects Estimate_ (`hx_ica_appr`,
   `hx_ica_rej`)],
  [Apps], [Request deferred], [_Customer Defers Estimate_ (`hx_ica_def`)],
  [Apps], [Work on issue (product team)], [_Work on Issue (App L3)_ (`hx_ta_prod`)],
  [Apps], [Escalate to the document-capture vendor],
  [_Open Vendor Case_ (`hx_ta_vendor`)],
)
 
#grid-table(
  columns: (auto, 1fr, 2.2fr, 0.8fr, 0.7fr, auto),
  header: ([\#], [Infra cases], [Path exercised], [Log status], [Rule], [Replays]),
  [1], [REP-2025-01, REP-2025-02], [Monthly reporting (event sub-process)],
  [Closed (separate cycle)], [End], [Yes],
  [2], [T-2025-00008], [On-call intervention], [Open], [Prefix], [Yes],
  [3], [T-2025-00014], [Portal; solved at L1; tacit acceptance], [Closed], [End], [Yes],
  [4], [PRB-2025-0008], [Problem record (event sub-process)],
  [Open (separate cycle)], [End and Prefix], [Yes],
  [5], [T-2025-01388],
  [Phone; L1 → L3, misrouted → L2 → L3; on hold; vendor; failed verification;
   tacit acceptance],
  [Closed], [End], [Yes],
  [6], [T-2025-01922], [Portal; L1 → dispatch; out of scope; quote accepted],
  [Open], [Prefix], [Yes],
  [7], [T-2025-02011], [Portal; L1 on hold; failed verification; tacit acceptance],
  [Closed], [End], [Yes],
  [8], [T-2025-10292],
  [Monitoring, alarm not cleared; L1 → L2, misrouted → L2; on hold; rejected;
   reopened],
  [Open], [Prefix (also End)], [Yes],
  [9], [T-2025-12616],
  [Phone; L1 → L2; vendor; failed verification; explicit acceptance],
  [Closed], [End], [Yes],
)
 
#grid-table(
  columns: (auto, 1fr, 2.2fr, 0.8fr, 0.7fr, auto),
  header: ([\#], [Apps cases], [Path exercised], [Log status], [Rule], [Replays]),
  [1], [DOCF-1001], [Portal; fixed fee; adapted], [Closed], [End], [Yes],
  [2], [DOCF-1002], [Portal; time pool, ≤ 2 days; adapted], [Closed], [End], [Yes],
  [3], [DOCF-1003], [Registered by the team; fixed fee; adapted], [Closed], [End], [Yes],
  [4], [DOCF-1006], [Time pool, \> 2 days; estimate deferred], [Open], [Prefix (also End)], [Yes],
  [5], [DOCF-1007], [Incomplete form; fixed fee; full managed], [Closed], [End], [Yes],
  [6], [DOCF-1008], [Incomplete form; fixed fee; adapted], [Closed], [End], [Yes],
  [7], [DOCF-1009], [Registered by the team; full managed], [Closed], [End], [Yes],
  [8], [DOCF-1015], [Portal; full managed], [Closed], [End], [Yes],
  [9], [DOCF-1017], [Time pool, \> 2 days; estimate rejected], [Open], [Prefix (also End)], [Yes],
  [10], [DOCF-1020], [Time pool, ≤ 2 days; full managed], [Closed], [End], [Yes],
  [11], [DOCF-1309],
  [Time pool, \> 2 days; estimate approved; full managed change approved by the
   client],
  [Closed], [End], [Yes],
  [12], [REP-APP-2025-01], [Monthly time-pool report (event sub-process)],
  [Closed (separate cycle)], [End], [Yes],
  [13], [DOCF-1900], [Incomplete form; escalated to product team; full managed],
  [Closed], [End], [Yes],
  [14], [DOCF-2214], [On-call line], [Open], [Prefix], [Yes],
  [15], [DOCF-4013], [Time pool, ≤ 2 days; vendor case; adapted], [Closed], [End], [Yes],
)
 
*Open cases.* Seven cases end, in the log, before the process ends. For the
first three, the log confirms only the recorded prefix: the steps after it are
modelled from the case text, not validated by the log.
 
- *T-2025-00008* (Intervention done) and *DOCF-2214* (On-call). On-call work
  leaves no events, or leaves them later (Exhibit 8); in the applications line
  the on-call line is phone-only, for critical outages (case text; Exhibit 4).
  After the intervention, the model continues with _Resolve Ticket (On-call)_
  and _Confirm Resolution and Close Ticket_ in the infrastructure line, and with
  _Resolve Issue_, then _Close Issue_ and the time-pool bookkeeping, in the
  applications line. These steps come from the case text, which applies
  verification, resolution and closure to all work.
- *T-2025-01922* (Forwarded to commercial – quote accepted). The case was
  extracted while the quoted work was still pending. After _Quote Accepted_ the
  model sends the ticket back to dispatch (`g_sm_in`), so that the accepted work
  is assigned and done. The case text does not describe this step; it is our
  modelling assumption (Exhibit 7: 50% of quotes are accepted), not a result of
  the replay.
- *T-2025-10292* (Reopened). The case ends at _Reopen Ticket_; the rework that
  follows is not in the log yet. It passes the Prefix rule, and also the End
  rule, because _Reopen Ticket_ leads to the end event _Resolution rejected_ of
  the sub-process.
- *DOCF-1006* (Deferred by client) and *DOCF-1017* (Rejected by client). Both
  also reach an end event: _Request deferred by client_ (change H5) and _Request
  not executed_.
- *PRB-2025-0008* (Open). The problem record is a separate process, modelled as
  the event sub-process _Problem management (5 or more recurrences)_. The log
  records only _Open Problem Record_. The replay reaches the end event _Problem
  recorded_ by passing silently through _Find Root Cause and Workaround_ and
  _Publish Known Error (Solutions)_, so the case replays under both rules. Those
  two steps come from the case text ("Known errors were published in the tool's
  'Solutions' menu"), not from the log.
 
=== Behaviour not covered by the logs
 
The infrastructure log has no security alert, no change, no alarm that clears by
itself and no rejected quote (Exhibit 8). We modelled these four paths from the
case text and the exhibits. The replay cannot validate them, so the check is one
of semantic validity: every element below goes back to a sentence of the brief.
 
#grid-table(
  columns: (0.7fr, 1.7fr, 1.6fr),
  header: ([Path], [Elements], [Source]),
 
  [Security alert],
  [`g_type` "security alert" → _Analyse Security Alert_ (L3) → `g_sec`: "event or
   weakness", "medium alert" or "high alert". Medium → `g_ciso_need` ("CISO
   needed" / "not needed"). To the CISO → timer _CISO review slot (17:00h)_ →
   _CISO Assessment_ → `g_high`: "high incident" → _Decide on Business-Continuity
   Plan_; otherwise `g_committee` "higher approval needed" → _Security Committee
   Decision_. All branches → `g_sec_in` → _Contain & Remediate_ → _Verify Service
   (L3)_ → _Resolve Ticket (L3)_.],
  [Case text: "The network and security specialist analysed each alert and
   classified it, by impact and urgency, as an event or weakness, a medium
   incident or a high incident." "Medium incidents went to the chief information
   security officer 'if necessary' … and, if higher approval was needed, to a
   security committee." "For high incidents, the CISO assessed the incident and
   decided whether to activate the business-continuity plan." "Once the
   assessment was over, … the specialist contained the incident and remediated
   its effects." Exhibit 7: the CISO reviews escalations from 17:00 to 18:00.],
 
  [Change],
  [_Raise Change_ → `g_chg`: "minor impact and low/medium risk" → _Approve
   Change_ (service manager); "major impact or high risk" → timer _Next CAB
   meeting (Tuesday)_ → _CAB Review_ → `g_cab`. Approved → `g_247`: "24x7 client"
   → timer _After 20:00h_ → loop sub-process _Carry Out Change_ (_Implement
   Change_, _Review Change_, _Verify Service (Change)_) → _Resolve Ticket (L2)_.
   CAB "not approved" → `Gateway_0oyi3fa`: an incident is reassigned (_Reassign
   Ticket_); a change request is resolved and closed (annotated assumption).],
  [Case text: "The service manager could approve changes of minor impact and low
   or medium risk; anything else went to the Change Advisory Board (CAB), which
   approved or rejected it." "Changes for 24x7 clients were implemented in the
   evening, after 20:00." Exhibit 7: CAB on Tuesdays 10:00–12:00; _Implement
   Change_ → _Review Change_; CAB rejects 10%.],
 
  [Alarm that clears by itself],
  [Start event _Monitoring alarm or scheduled routine_ → _Create Ticket_ →
   `g_alarm` "alarm cleared by itself" → _Alarm cleared automatically_ (service
   task) → end event _Ticket closed (alarm cleared)_.],
  [Case text: "Monitoring tools and scheduled routines also opened tickets
   automatically". Exhibit 1: "Monitoring alarms that clear by themselves still
   become tickets". Exhibit 7: _Alarm cleared automatically_, system, U(5, 60)
   min, 50% of monitoring alarms.],
 
  [Rejected quote],
  [`evg_quote` → _Quote Rejected_ (`ice_q_rej`) → end event _Ticket closed (out
   of scope)_ (`ee_oos`).],
  [Exhibit 7: "Forward to Commercial → quote", account manager, "client decides
   in U(1, 12) days", "3% of service requests; 50% accepted". The case narrative
   has no sentence on out-of-scope requests; closing the ticket after a rejected
   quote is our modelling assumption.],
)
 
== (d) Before and after
 
The tables list changes from the AI-generated models to our AS-IS models, with
the criterion behind each change.
 
=== Infrastructure line (Tessera)
 
#grid-table(
  columns: (auto, 1.25fr, 1fr),
  header: ([\#], [Change], [Guideline / criterion]),
 
  [T1],
  [Removed the question-style names of the exclusive split gateways. Each
   outgoing flow is labelled with its condition.],
  [Pragmatic quality: the flow states the condition, rather than "yes" or "no"
   (labelling guideline from class).],
 
  [T2],
  [Typed tasks by executor: user tasks for people, service tasks for the ITSM
   platform and send tasks for messages (including _Put On Hold_). No manual
   tasks.],
  [Exhibit 9: the task type sets the executor.],
 
  [T3],
  [The wait for the satisfaction survey is now an event-based gateway: the
   survey is answered or a timer expires.],
  [Semantic quality: removes a deadlock. Only 25% answer, so the original model
   waited forever for the other sampled tickets.],
 
  [T4],
  [Removed _Forward to Commercial_. The dispatcher's out-of-scope flow goes
   directly to _Prepare and Send Quote_ in the Account management lane.],
  [Exhibit 7 has one row, with one resource and one duration; the log also has
   one activity. The forwarding is the routing decision made in
   _Assign Technician_.],
 
  [T5],
  [Added "needs change" flows from the L2 and L3 outcomes. They merge with the
   "change request" flow before _Raise Change_.],
  [Semantic completeness: requests that change a client's systems follow change
   management. Exhibit 7: all change requests and 3% of incidents.],
 
  [T6],
  [Split _Resolve Ticket_ into one task per level (L1, L2, L3), each in its own
   lane, merging before _Notify Customer_.],
  [Semantic quality: the lane shows who performs the task, and the engineer who
   did the work marks it resolved. Matches the three "Mark ticket as resolved"
   activities in the log.],
 
  [T7],
  [Split the shared _Verify Service_ for L2 work, changes and on-call work.
   Failed tests return to the work being tested.],
  [Semantic quality: after a failed test, the same engineer goes back to work.
   Exhibit 7: rework takes 50% of the original duration.],
 
  [T8],
  [Made repeated names unique by adding the level (_Put On Hold_, _Open Vendor
   Case_, _Verify Service_).],
  [Pragmatic quality: each label identifies one element, which also helps the
   log mapping.],
 
  [T9],
  [Split the L2 and on-call lane into two child lanes. The on-call start event
   and on-call activities are in the _On-call Engineer_ lane, with their own
   _Resolve Ticket (On-call)_.],
  [Semantic and pragmatic quality. Exhibit 7 gives on-call its own resource and
   timetable; Exhibit 9 maps one lane to one resource and timetable. It is a role
   of L2 staff (case T-2025-00008: L2-02).],
 
  [T10],
  [Renamed _Handle Request On Call_ to _On-call intervention_, and the
   alarm-path _Close Ticket_ to _Alarm cleared automatically_.],
  [Pragmatic quality and replay: Exhibit 7 is the naming reference.],
 
  [T11],
  [Added the loop sub-processes _Carry Out Change_ and _Handle On-call
   Intervention_, annotated "Repeat until service is verified". Their
   verification gateways and back arcs were removed.],
  [Loop activity (Ch. 4) and pragmatic quality (structuredness): one way in and
   one way out.],
 
  [T12],
  [Added the sub-process _Confirm Resolution and Close Ticket_. An XOR split
   after it ends the process or sends a rejected ticket back to dispatch.],
  [Process decomposition (Ch. 3); 7PMG G7 (decompose models with more than 30
   elements); each gateway either splits or merges (Ch. 5).],
)
 
=== Applications line (Helix)
 
// NOTE: H1-H9 come from comparing the original and G14 Helix files (there is no
// Helix change log). The criterion wording is a draft: check it as a group.
#grid-table(
  columns: (auto, 1.25fr, 1fr),
  header: ([\#], [Change], [Guideline / criterion]),
 
  [H1],
  [Removed the question-style names of the exclusive split gateways. Each
   outgoing flow is labelled with its condition.],
  [Pragmatic quality: the flow states the condition, rather than "yes" or "no"
   (labelling guideline from class).],
 
  [H2],
  [Typed the untyped tasks: service tasks for _Create Issue_ and _Close Issue_,
   user tasks for the others.],
  [Exhibit 9: the task type sets the executor.],
 
  [H3],
  [Added a black-box pool for the document-capture vendor, with the message
   flows "vendor case" and "vendor response".],
  [Semantic completeness: shows the exchange with an external participant, which
   the log records (case DOCF-4013).],
 
  [H4],
  [Added the sub-process _Triage and Complete Request_, which contains the
   incomplete-form loop. The merge before it only joins the two intake paths.],
  [Process decomposition (Ch. 3) and pragmatic quality.],
 
  [H5],
  [A deferred estimate now ends in _Request deferred by client_, instead of
   looping back to wait again. The extra merge was removed.],
  [Semantic quality and replay: in case DOCF-1006, nothing follows the
   deferral.],
 
  [H6],
  [After _Resolve Issue_, a parallel split separates time-pool bookkeeping (skipped
   for fixed-fee contracts) from the 7-day wait before _Close Issue_. A parallel
   join ends the process.],
  [Semantic quality and replay: all 12 closed cases close exactly 7 days after
   the fix is applied or deployed, including 4 whose hours were debited 1--5
   days before closing.],
 
  [H7],
  [Defined two timers: a monthly cycle for the time-pool report and 5 days for
   its review window.],
  [Semantic completeness: the timing is explicit in the model.],
 
  [H8],
  [Renamed _Estimate Effort_ to _Estimate Effort (Senior Engineer)_.],
  [#text(fill: luma(110))[_\[criterion to add\]_]],
 
  [H9],
  [Corrected the long case of _Work on Issue (App L2)_ in its documentation: 1--4
   days elapsed, with Tri(1, 2, 4) hours of work.],
  [Consistency with Exhibit 7: separates elapsed time from work time.],
)
 
=== Size and complexity

#grid-table(
  columns: (1.4fr, 1fr, 1fr, 1fr, 1fr),
  header: (
    [Measure], [Infra: before], [Infra: after],
    [Apps: before], [Apps: after],
  ),
  [Activities], [44], [50], [20], [21],
  [Gateways], [37], [41], [16], [18],
  [Events], [28], [35], [17], [20],
  [Arcs], [131], [150], [59], [64],
)

_*Counting rules.*_ Each line is counted on its own process pool, from the BPMN
files: the AI-generated models (before) and our AS-IS models (after). Activities
are tasks of any type plus sub-processes, each sub-process counted once and its
inner elements counted as well. Gateways are all gateway types (exclusive,
event-based, parallel). Events are start, intermediate and end events, including
those inside sub-processes. Arcs are sequence flows. Message flows (17 for
Infra, 15 before and 17 after for Apps), lanes, pools and annotations are not
counted.

_*Differences.*_ Both models grew, mainly because we made implicit behaviour
explicit and added the exception paths of the case.

- The task count barely changed, so the gain is in the control flow, not in the
  amount of work modelled. Size alone does not mean better: the extra gateways
  and arcs are the conditions, loops and exceptions that the AI-generated
  models left out or got wrong.
// =====================================================================
= Part 2 -- Process Analysis
 
#todo[
  Both lines. Cover time, cost (as effort), quality and flexibility, and state
  the evidence and its limits.
]
 
== (a) Performance measures
 
#grid-table(
  columns: (1fr, 1.6fr, 1fr, 1fr),
  header: ([Dimension], [Measure], [Infrastructure], [Applications]),
  [Time], [], [], [],
  [Cost (effort)], [], [], [],
  [Quality], [], [], [],
  [Flexibility], [], [], [],
)
 
#todo[Method, evidence and limits.]
 
== (b) Value-added analysis
 
#grid-table(
  columns: (1fr, 1.4fr, auto, 1.4fr),
  header: ([Line], [Step], [VA / BVA / NVA], [Reason]),
  [], [], [], [],
  [], [], [], [],
  [], [], [], [],
)
 
== (c) Waste analysis
 
#grid-table(
  columns: (1fr, 1.5fr, 1.5fr),
  header: ([Waste], [Infrastructure], [Applications]),
  [Transportation], [], [],
  [Motion], [], [],
  [Inventory], [], [],
  [Waiting], [], [],
  [Defects], [], [],
  [Over-processing], [], [],
  [Over-production], [], [],
)
 
== (d) Findings
 
#todo[
  The issues that most limit the number of clients. Link each one to a measure
  and to its evidence.
]
 
#grid-table(
  columns: (auto, 1.6fr, 1fr, 1.2fr),
  header: ([\#], [Issue], [Measure], [Evidence]),
  [F1], [], [], [],
  [F2], [], [], [],
  [F3], [], [], [],
)
 
// =====================================================================
= Part 3 -- Process Redesign
 
#todo[A single TO-BE model, with three levels, serving both lines.]
 
== (a) Redesign method
#todo[
  Name and justify the method: redesign heuristics, Lean, BPR, product-based
  design, or an ITIL 4 / APQC reference.
]
 
== (b) Changes
 
#todo[
  Justify each change with a Part 2 finding. Assess it with the Devil's
  Quadrangle, including what gets worse.
]
 
#grid-table(
  columns: (auto, 1.5fr, auto, 0.8fr, 0.8fr, 0.8fr, 0.8fr),
  header: ([\#], [Change], [Finding], [Time], [Cost], [Quality], [Flex.]),
  [C1], [], [], [], [], [], [],
  [C2], [], [], [], [], [], [],
  [C3], [], [], [], [], [], [],
)
 
=== Exhibit 11 checks
 
#grid-table(
  columns: (1fr, 2fr),
  header: ([Check], [How the redesign meets it]),
  [Same headcount], [],
  [Records], [],
  [Change control], [],
  [Access], [],
  [Security incidents (NIS2)], [],
  [AI agents (AI Act)], [],
)
 
== (c) TO-BE model
#figure-box(height: 7cm)[TO-BE model]
 
== (d) Capacity
#todo[
  Compare the AS-IS and TO-BE measures and estimate how many more clients can be
  served. State the assumptions and a sensitivity analysis. BIMP is optional.
]
 
// =====================================================================
= Part 4 -- Automation with Agents
 
== (a) Method for introducing agents
#todo[
  Boundaries, executor per activity, autonomy level, order of introduction and
  evaluation.
]
 
== (b) Activity allocation
 
#grid-table(
  columns: (1.6fr, 1.1fr, 1.6fr),
  header: ([Activity], [Agent / script or integration / person], [Criterion]),
  [], [], [],
  [], [], [],
  [], [], [],
)
 
== (c) Agent specification
 
#grid-table(
  columns: (1fr, 2.4fr),
  header: ([Item], [Specification]),
  [Role and goal], [],
  [Inputs], [],
  [Tools and permissions], [],
  [Output format], [],
  [Confidence threshold], [],
  [Handover], [],
  [Must never do], [],
)
 
== (d) Roles for the people
#todo[Use the roles in Exhibit 5.]
 
== (e) Effect on capacity
#todo[
  Separate the gain from redesign and the gain from automation. Run BIMP with and
  without agents on the level-2 model.
]
 
== (f) Happy-path simulation and automation
#todo[Describe the automation, how it was run and its results.]