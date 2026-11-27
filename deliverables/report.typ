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

#figure-box[AS-IS -- Infrastructure line (Tessera)]
#v(0.5em)
#figure-box[AS-IS -- Applications line (Helix)]

=== Modelling assumptions
- Infrastructure: there is one on-call engineer at a time.
- Infrastructure: a reopened ticket goes back to dispatch. The case does not say
  where it goes; the starting model did the same.

#todo[Add the remaining modelling assumptions.]

== (c) Coverage and validation

=== Exception paths
#todo[Show where each path is modelled.]

#grid-table(
  columns: (1fr, 1.4fr),
  header: ([Infrastructure path], [Where it is modelled]),
  [Reclassification], [],
  [Misrouting and reassignment], [],
  [On hold and pending], [],
  [Vendor cases], [],
  [Escalation between levels], [],
  [Change approval], [],
  [Security escalation], [],
  [Out-of-scope requests], [],
  [Rejection and reopening], [],
  [Tacit acceptance], [],
  [On-call path], [],
)

#grid-table(
  columns: (1fr, 1.4fr),
  header: ([Applications path], [Where it is modelled]),
  [Incomplete-form loop], [],
  [Estimate and approval of time-pool requests], [],
  [Adapted vs. full managed model], [],
)

=== Replay of the documented-process logs
#todo[
  Replay every case of `tessera_infra_event_log_100.csv` and
  `helix_docflow_event_log_100.csv`. Include the activity-name mapping and
  explain any case that does not replay.
]

=== Behaviour not covered by the logs
#todo[
  The infrastructure log has no security alerts, changes, self-clearing alarm or
  rejected quote. Explain how these were modelled from the case text.
]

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
  [Activities], [], [], [], [],
  [Gateways], [], [], [], [],
  [Events], [], [], [], [],
  [Arcs], [], [], [], [],
)

#todo[State the counting rules and comment on the differences.]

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