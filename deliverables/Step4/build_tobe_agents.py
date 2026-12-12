from lxml import etree
NS={'bpmn':'http://www.omg.org/spec/BPMN/20100524/MODEL','bpmndi':'http://www.omg.org/spec/BPMN/20100524/DI','dc':'http://www.omg.org/spec/DD/20100524/DC','di':'http://www.omg.org/spec/DD/20100524/DI'}
def load(p):
    t=etree.parse(p); r=t.getroot()
    el={e.get('id'):e for e in r.iter() if e.get('id')}
    sh={}; ed={}
    for s in r.iter('{%s}BPMNShape'%NS['bpmndi']):
        b=s.find('dc:Bounds',NS); sh[s.get('bpmnElement')]=(s,[float(b.get(k)) for k in 'x y width height'.split()])
    for e in r.iter('{%s}BPMNEdge'%NS['bpmndi']):
        ed[e.get('bpmnElement')]=(e,[(float(w.get('x')),float(w.get('y'))) for w in e.findall('di:waypoint',NS)])
    return t,r,el,sh,ed

"""Build the full TO-BE of Part 4 from the Part 3 TO-BE: agent Script Tasks,
their exception paths (timeout, agent error, low confidence) and the event
sub-process for a security incident caused by an agent."""
import sys
from lxml import etree

SRC, DST = sys.argv[1], sys.argv[2]
B = '{%s}' % NS['bpmn']; DI = '{%s}' % NS['bpmndi']; DC = '{%s}' % NS['dc']; DDI = '{%s}' % NS['di']
XSI = 'http://www.w3.org/2001/XMLSchema-instance'
t, r, el, sh, ed = load(SRC)
proc = r.find('bpmn:process', NS)
plane = r.find('.//bpmndi:BPMNPlane', NS)
lanes = list(r.iter(B + 'lane'))

def lanes_at(cx, cy):
    out = []
    for l in lanes:
        x, y, w, h = sh[l.get('id')][1]
        if x <= cx <= x + w and y <= cy <= y + h:
            out.append(l)
    return out

def shape(eid, x, y, w, h, label=None, colour=None):
    s = etree.SubElement(plane, DI + 'BPMNShape', id=eid + '_di', bpmnElement=eid)
    if colour:
        s.set('{http://bpmn.io/schema/bpmn/biocolor/1.0}stroke', '#205022')
        s.set('{http://bpmn.io/schema/bpmn/biocolor/1.0}fill', '#c8e6c9')
    etree.SubElement(s, DC + 'Bounds', x=str(x), y=str(y), width=str(w), height=str(h))
    if label:
        lb = etree.SubElement(s, DI + 'BPMNLabel')
        etree.SubElement(lb, DC + 'Bounds', x=str(label[0]), y=str(label[1]), width=str(label[2]), height=str(label[3]))
    return s

def node(tag, eid, name, x, y, w, h, parent=None, label=None, inlane=True, doc=None, **attrs):
    parent = proc if parent is None else parent
    e = etree.SubElement(parent, B + tag, id=eid)
    if name: e.set('name', name)
    for k, v in attrs.items(): e.set(k, v)
    if doc:
        d = etree.SubElement(e, B + 'documentation'); d.text = doc
    el[eid] = e
    sp_ = shape(eid, x, y, w, h, label, colour=tag in ('serviceTask', 'userTask', 'scriptTask'))
    if tag == 'exclusiveGateway': sp_.set('isMarkerVisible', 'true')
    sh[eid] = (None, [x, y, w, h])
    if inlane and parent is proc:
        for l in lanes_at(x + w / 2, y + h / 2):
            fr = etree.SubElement(l, B + 'flowNodeRef'); fr.text = eid
    return e

def io(eid, kind, fid):
    e = el[eid]
    c = etree.Element(B + kind); c.text = fid
    # incoming/outgoing go after documentation and before anything else
    kids = [k for k in e if etree.QName(k).localname in ('documentation', 'incoming', 'outgoing')]
    if kids:
        kids[-1].addnext(c)
    else:
        e.insert(0, c)

def flow(fid, src, tgt, pts, name=None, label=None, parent=None, cond=None):
    parent = proc if parent is None else parent
    f = etree.SubElement(parent, B + 'sequenceFlow', id=fid, sourceRef=src, targetRef=tgt)
    if name: f.set('name', name)
    if cond:
        c = etree.SubElement(f, B + 'conditionExpression'); c.set('{%s}type' % XSI, 'bpmn:tFormalExpression'); c.text = cond
    io(src, 'outgoing', fid); io(tgt, 'incoming', fid)
    e = etree.SubElement(plane, DI + 'BPMNEdge', id=fid + '_di', bpmnElement=fid)
    for x, y in pts:
        etree.SubElement(e, DDI + 'waypoint', x=str(x), y=str(y))
    if label:
        lb = etree.SubElement(e, DI + 'BPMNLabel')
        etree.SubElement(lb, DC + 'Bounds', x=str(label[0]), y=str(label[1]), width=str(label[2]), height=str(label[3]))
    return f

def retarget(fid, new_tgt, pts):
    f = el[fid]; old = f.get('targetRef')
    for c in el[old].findall('bpmn:incoming', NS):
        if c.text == fid: el[old].remove(c)
    f.set('targetRef', new_tgt); io(new_tgt, 'incoming', fid)
    e = ed[fid][0]
    for w in e.findall('di:waypoint', NS): e.remove(w)
    lb = e.find('bpmndi:BPMNLabel', NS)
    for x, y in pts:
        w = etree.Element(DDI + 'waypoint', x=str(x), y=str(y))
        if lb is not None: lb.addprevious(w)
        else: e.append(w)
    return old

def to_script(eid, doc):
    e = el[eid]; e.tag = B + 'scriptTask'
    d = e.find('bpmn:documentation', NS)
    if d is None:
        d = etree.Element(B + 'documentation'); e.insert(0, d)
    d.text = doc

# error and signal definitions (before the first collaboration/process)
first = r[0]
err = etree.Element(B + 'error', id='Error_AgentFailure', name='Agent error', errorCode='AGENT_ERROR')
sig = etree.Element(B + 'signal', id='Signal_AgentSecurityIncident', name='Agent security incident')
first.addprevious(err); first.addprevious(sig)

def boundary(eid, att, kind, name, cx, cy, label):
    e = node('boundaryEvent', eid, name, cx - 18, cy - 18, 36, 36, label=label, attachedToRef=att, cancelActivity='true')
    if kind == 'timer':
        d = etree.SubElement(e, B + 'timerEventDefinition', id=eid + '_def')
        td = etree.SubElement(d, B + 'timeDuration'); td.set('{%s}type' % XSI, 'bpmn:tFormalExpression'); td.text = 'PT2M'
    else:
        etree.SubElement(e, B + 'errorEventDefinition', id=eid + '_def', errorRef='Error_AgentFailure')
    return e

def gw(eid, cx, cy):
    return node('exclusiveGateway', eid, None, cx - 25, cy - 25, 50, 50)

TO = 'Timeout (2 min)'; ER = 'Agent error'
# ---------- 1. AG1 Validate Request Data ----------
to_script('Activity_051ttsu',
          'AI agent AG1 Intake & Enrichment (executes and reports). Classifies the request against the service catalogue and the '
          'requester matrix and checks it is complete; writes Case.category, Case.priority, Case.complete, Case.needsReview and '
          'Case.confidence. Confidence below 0.85, a requester who is not allowed, two possible categories or possible security '
          'content set needsReview, so the case takes the manual-review branch to L1. Timeout or agent error: same branch.')
gw('Gw_AG1_merge', 2150, 1110)
old = retarget('Flow_1t9fij6', 'Gw_AG1_merge', [(2085, 1110), (2125, 1110)])
el['Flow_1t9fij6'].set('name', 'Low confidence, application, on-call or manual review')
lb = ed['Flow_1t9fij6'][0].find('bpmndi:BPMNLabel/dc:Bounds', NS)
lb.set('x', '2090'); lb.set('y', '1016'); lb.set('width', '96'); lb.set('height', '53')
flow('Flow_AG1_m', 'Gw_AG1_merge', old, [(2175, 1110), (2215, 1110)])
boundary('Ev_AG1_timeout', 'Activity_051ttsu', 'timer', TO, 1880, 1150, (1800, 1170, 60, 27))
boundary('Ev_AG1_error', 'Activity_051ttsu', 'error', ER, 1940, 1150, (1962, 1140, 56, 14))
flow('Flow_AG1_to', 'Ev_AG1_timeout', 'Gw_AG1_merge', [(1880, 1168), (1880, 1195), (2160, 1195), (2160, 1125)])
flow('Flow_AG1_er', 'Ev_AG1_error', 'Gw_AG1_merge', [(1940, 1168), (1940, 1180), (2140, 1180), (2140, 1125)])

# ---------- 2. AG3 Match Known Solution ----------
to_script('Activity_1ugrpye',
          'AI agent AG3 Known-Error Matcher (recommends). Reads the ticket and the read-only evidence and proposes the probable '
          'cause, the known error and one action (approved runbook, vendor or manual), with Solution.confidence. The engineer of '
          'the next task always decides; below 0.9 or with no match the action is "manual". Timeout or agent error: the case '
          'goes on without a recommendation and the engineer diagnoses it.')
gw('Gw_AG3_merge', 1268, 3750)
old = retarget('Flow_0qnnq2k', 'Gw_AG3_merge', [(1220, 3750), (1243, 3750)])
flow('Flow_AG3_m', 'Gw_AG3_merge', old, [(1293, 3750), (1315, 3750)])
boundary('Ev_AG3_timeout', 'Activity_1ugrpye', 'timer', TO, 1140, 3790, (1058, 3800, 60, 27))
boundary('Ev_AG3_error', 'Activity_1ugrpye', 'error', ER, 1200, 3790, (1205, 3842, 56, 14))
flow('Flow_AG3_to', 'Ev_AG3_timeout', 'Gw_AG3_merge', [(1140, 3808), (1140, 3835), (1278, 3835), (1278, 3765)])
flow('Flow_AG3_er', 'Ev_AG3_error', 'Gw_AG3_merge', [(1200, 3808), (1200, 3820), (1258, 3820), (1258, 3765)])

# ---------- 3. AG8 Assess Request & Draft Estimate ----------
to_script('Activity_1kku44u',
          'AI agent AG8 Effort Estimator (recommends). Drafts the time-pool estimate (hours, range, basis, above-two-days flag, '
          'confidence) from similar requests and the pool balance. The senior engineer confirms every estimate; below 0.75 or '
          'with fewer than 3 similar requests the draft is "no basis". Timeout or agent error: no draft, the senior estimates.')
gw('Gw_AG8_merge', 3050, 825)
old = retarget('Flow_1dh00w9', 'Gw_AG8_merge', [(3050, 770), (3050, 800)])
flow('Flow_AG8_m', 'Gw_AG8_merge', old, [(3050, 850), (3050, 1085)])
boundary('Ev_AG8_timeout', 'Activity_1kku44u', 'timer', TO, 3010, 770, (2945, 790, 60, 27))
boundary('Ev_AG8_error', 'Activity_1kku44u', 'error', ER, 3090, 770, (3112, 790, 56, 14))
flow('Flow_AG8_to', 'Ev_AG8_timeout', 'Gw_AG8_merge', [(3010, 788), (3010, 825), (3025, 825)])
flow('Flow_AG8_er', 'Ev_AG8_error', 'Gw_AG8_merge', [(3090, 788), (3090, 825), (3075, 825)])

# ---------- 4. AG7 Record Outcome & Draft Knowledge ----------
to_script('t_resolve',
          'AI agent AG7 Knowledge Curator (executes and reports). Records the verified outcome in the ITSM (its only write tool) '
          'and drafts a knowledge article or runbook from the resolution notes, for a specialist to validate before '
          'publication. Empty or contradictory notes or a near-duplicate: no draft. Timeout or agent error: the ITSM records '
          'the outcome without a draft.')
gw('Gw_AG7r_merge', 3692, 534)
old = retarget('Flow_0adxd5y', 'Gw_AG7r_merge', [(3650, 534), (3667, 534)])
flow('Flow_AG7r_m', 'Gw_AG7r_merge', old, [(3717, 534), (3735, 534)])
boundary('Ev_AG7r_timeout', 't_resolve', 'timer', TO, 3565, 494, (3487, 452, 60, 27))
boundary('Ev_AG7r_error', 't_resolve', 'error', ER, 3635, 494, (3642, 446, 45, 27))
gw('Gw_AG7r_fail', 3600, 440)
node('serviceTask', 'Task_RecordOutcomeNoDraft', 'Record Outcome Without Draft', 3550, 290, 100, 80,
     doc='The ITSM records the verified outcome when AG7 does not answer or fails; the specialist writes the article later.')
flow('Flow_AG7r_to', 'Ev_AG7r_timeout', 'Gw_AG7r_fail', [(3565, 476), (3565, 440), (3575, 440)])
flow('Flow_AG7r_er', 'Ev_AG7r_error', 'Gw_AG7r_fail', [(3635, 476), (3635, 440), (3625, 440)])
flow('Flow_AG7r_f', 'Gw_AG7r_fail', 'Task_RecordOutcomeNoDraft', [(3600, 415), (3600, 370)])
flow('Flow_AG7r_b', 'Task_RecordOutcomeNoDraft', 'Gw_AG7r_merge', [(3650, 330), (3692, 330), (3692, 509)])

# ---------- 5. AG4 Register Vendor Submission ----------
to_script('t_vendor_l2',
          'AI agent AG4 Vendor Case (executes with approval). Writes the vendor case from the diagnosis and the evidence; the '
          'engineer\'s approval of the escalation is the approval, and the ITSM submits it. Unknown vendor or equipment: the '
          'agent returns "INCOMPLETE" (agent error). Timeout or agent error: the engineer submits the case.')
gw('Gw_AG4_merge', 2016, 4660)
old = retarget('sf_fx28', 'Gw_AG4_merge', [(1970, 4660), (1991, 4660)])
flow('Flow_AG4_m', 'Gw_AG4_merge', old, [(2041, 4660), (2062, 4660)])
boundary('Ev_AG4_timeout', 't_vendor_l2', 'timer', TO, 1890, 4700, (1808, 4722, 60, 27))
boundary('Ev_AG4_error', 't_vendor_l2', 'error', 'Agent error / incomplete', 1950, 4700, (2023, 4700, 55, 27))
gw('Gw_AG4_fail', 1890, 4790)
node('userTask', 'Task_SubmitVendorCase', 'Submit Vendor Case', 1966, 4750, 100, 80,
     doc='The engineer writes and submits the vendor case when AG4 fails or reports it incomplete; evidence: vendor reference.')
flow('Flow_AG4_to', 'Ev_AG4_timeout', 'Gw_AG4_fail', [(1890, 4718), (1890, 4765)])
flow('Flow_AG4_er', 'Ev_AG4_error', 'Gw_AG4_fail', [(1950, 4718), (1950, 4745), (1903, 4745), (1903, 4778)])
flow('Flow_AG4_f', 'Gw_AG4_fail', 'Task_SubmitVendorCase', [(1915, 4790), (1966, 4790)])
flow('Flow_AG4_b', 'Task_SubmitVendorCase', 'Gw_AG4_merge', [(2016, 4750), (2016, 4685)])

# ---------- 6. AG7 Register Problem ----------
to_script('Activity_0lr3uzo',
          'AI agent AG7 Knowledge Curator (executes and reports). Finds clusters of 5 or more similar incidents and registers '
          'them as problem candidates in the ITSM; below 0.85 the candidate is flagged for the problem owner. Timeout or agent '
          'error: the review goes on with the candidates already registered.')
gw('Gw_AG7p_merge', 5310, 4332)
old = retarget('Flow_0anmgic', 'Gw_AG7p_merge', [(5310, 4290), (5310, 4307)])
flow('Flow_AG7p_m', 'Gw_AG7p_merge', old, [(5310, 4357), (5310, 4375)])
boundary('Ev_AG7p_timeout', 'Activity_0lr3uzo', 'timer', TO, 5270, 4290, (5196, 4338, 60, 27))
boundary('Ev_AG7p_error', 'Activity_0lr3uzo', 'error', ER, 5350, 4290, (5372, 4300, 56, 14))
flow('Flow_AG7p_to', 'Ev_AG7p_timeout', 'Gw_AG7p_merge', [(5270, 4308), (5270, 4332), (5285, 4332)])
flow('Flow_AG7p_er', 'Ev_AG7p_error', 'Gw_AG7p_merge', [(5350, 4308), (5350, 4332), (5335, 4332)])

# ---------- 7. Event sub-process: security incident caused by an agent ----------
SPX, SPY, SPW, SPH = 6250, 5390, 1180, 340
sp = node('subProcess', 'Sub_AgentIncident', 'Security Incident Caused by an Agent', SPX, SPY, SPW, SPH, triggeredByEvent='true',
          doc='Starts when the guardrail monitor or a person signals that an agent acted outside its permissions, leaked data '
              'or followed injected instructions. Non-interrupting: the case itself goes on with people.')
shp = plane.find('bpmndi:BPMNShape[@bpmnElement="Sub_AgentIncident"]', NS); shp.set('isExpanded', 'true')
y = 5490
st = node('startEvent', 'Ev_AgentIncident', 'Agent security incident', 6290, y - 18, 36, 36, parent=sp, label=(6268, y + 22, 80, 27),
          isInterrupting='false')
etree.SubElement(st, B + 'signalEventDefinition', id='Ev_AgentIncident_def', signalRef='Signal_AgentSecurityIncident')
node('serviceTask', 'Task_StopAgent', 'Stop Agent & Preserve Logs', 6370, y - 40, 100, 80, parent=sp,
     doc='Kill switch: the agent platform disables the agent and freezes its inputs, tool calls and outputs as evidence.')
node('userTask', 'Task_AnalyseAgentIncident', 'Analyse Agent Incident & Revert Action', 6520, y - 40, 100, 80, parent=sp,
     doc='L3 security analyst: reconstructs what the agent did, reverts it with an approved runbook, and writes '
         'AgentIncident.significant (NIS2 significance proposal) and AgentIncident.rootCause.')
node('exclusiveGateway', 'Gw_AgentSignificant', 'Significant incident?', 6675, y - 25, 50, 50, parent=sp, label=(6660, y - 60, 80, 27))
node('serviceTask', 'Task_EscalateCISO', 'Page CISO & Start NIS2 Deadlines', 6790, y + 110, 100, 80, parent=sp,
     doc='Pages the CISO at once and starts the 24 h / 72 h / 1 month clocks of the NIS2 path (Part 3).')
node('exclusiveGateway', 'Gw_AgentSigMerge', None, 6935, y - 25, 50, 50, parent=sp)
node('serviceTask', 'Task_ShadowMode', 'Return Agent to Shadow Mode', 7030, y - 40, 100, 80, parent=sp,
     doc='The agent goes back to shadow mode (method step 6) until the service manager passes it through the gate again.')
node('endEvent', 'Ev_AgentShadow', 'Agent in shadow mode', 7202, y - 18, 36, 36, parent=sp, label=(7185, y + 22, 70, 27))
flow('Flow_AI_1', 'Ev_AgentIncident', 'Task_StopAgent', [(6326, y), (6370, y)], parent=sp)
flow('Flow_AI_2', 'Task_StopAgent', 'Task_AnalyseAgentIncident', [(6470, y), (6520, y)], parent=sp)
flow('Flow_AI_3', 'Task_AnalyseAgentIncident', 'Gw_AgentSignificant', [(6620, y), (6675, y)], parent=sp)
flow('Flow_AI_no', 'Gw_AgentSignificant', 'Gw_AgentSigMerge', [(6725, y), (6935, y)], name='no', parent=sp,
     label=(6760, y - 20, 20, 14))
flow('Flow_AI_yes', 'Gw_AgentSignificant', 'Task_EscalateCISO', [(6700, y + 25), (6700, y + 150), (6790, y + 150)], name='yes',
     parent=sp, label=(6708, y + 32, 20, 14), cond='${AgentIncident.significant == true}')
flow('Flow_AI_4', 'Task_EscalateCISO', 'Gw_AgentSigMerge', [(6890, y + 150), (6960, y + 150), (6960, y + 25)], parent=sp)
flow('Flow_AI_5', 'Gw_AgentSigMerge', 'Task_ShadowMode', [(6985, y), (7030, y)], parent=sp)
flow('Flow_AI_6', 'Task_ShadowMode', 'Ev_AgentShadow', [(7130, y), (7202, y)], parent=sp)
# default flow of the split
el['Gw_AgentSignificant'].set('default', 'Flow_AI_no')


# ---------- data associations of the new activities ----------
pc = [0]
def assoc_in(task, src, pts):
    pc[0] += 1; pid = 'Property_new_%d' % pc[0]
    e = el[task]
    p = etree.Element(B + 'property', id=pid, name='__targetRef_placeholder')
    last = [k for k in e if etree.QName(k).localname in ('documentation', 'incoming', 'outgoing', 'property')][-1]
    last.addnext(p)
    a = etree.Element(B + 'dataInputAssociation', id='DIA_new_%d' % pc[0])
    etree.SubElement(a, B + 'sourceRef').text = src; etree.SubElement(a, B + 'targetRef').text = pid
    outs = e.findall('bpmn:dataOutputAssociation', NS)
    if outs: outs[0].addprevious(a)
    else: e.append(a)
    edge(a.get('id'), pts)
def assoc_out(task, tgt, pts):
    pc[0] += 1
    a = etree.SubElement(el[task], B + 'dataOutputAssociation', id='DOA_new_%d' % pc[0])
    etree.SubElement(a, B + 'targetRef').text = tgt
    edge(a.get('id'), pts)
def edge(aid, pts):
    e = etree.SubElement(plane, DI + 'BPMNEdge', id=aid + '_di', bpmnElement=aid)
    for x, y in pts: etree.SubElement(e, DDI + 'waypoint', x=str(x), y=str(y))
def dataobj(parent, oid, name, state, x, y):
    if parent.find('bpmn:dataObject[@id="%s"]' % oid, NS) is None:
        etree.SubElement(parent, B + 'dataObject', id=oid)
    rid = oid + '_' + state
    e = etree.SubElement(parent, B + 'dataObjectReference', id=rid, name='%s [%s]' % (name, state), dataObjectRef=oid)
    el[rid] = e
    shape(rid, x, y, 36, 50, (x - 22, y + 55, 80, 27))
    return rid

assoc_out('Task_RecordOutcomeNoDraft', 'DataObjectReference_0v8cpst', [(3550, 322), (3478, 321)])
assoc_out('Task_RecordOutcomeNoDraft', 'DataStoreReference_0l1xgzf', [(3550, 352), (3235, 448)])
assoc_out('Task_SubmitVendorCase', 'DataObjectReference_0pqh1qe', [(1990, 4830), (1990, 4855), (1740, 4855), (1740, 4773)])
lg = dataobj(sp, 'DataObject_AgentIncident', 'Agent Incident', 'logged', 6392, 5600)
an = dataobj(sp, 'DataObject_AgentIncident', 'Agent Incident', 'analysed', 6552, 5600)
assoc_out('Task_StopAgent', lg, [(6418, 5530), (6412, 5600)])
assoc_in('Task_AnalyseAgentIncident', lg, [(6428, 5612), (6535, 5530)])
assoc_out('Task_AnalyseAgentIncident', an, [(6572, 5530), (6572, 5600)])
assoc_in('Task_EscalateCISO', an, [(6588, 5622), (6790, 5612)])
assoc_in('Task_ShadowMode', an, [(6588, 5606), (6670, 5560), (7040, 5530)])

# ---------- 8. AG5 Change Risk, before the split by change type ----------
node('scriptTask', 'Task_AG5_DraftChange', 'Draft Change Risk & Rollback', 2650, 4290, 100, 80,
     doc='AI agent AG5 Change Risk (recommends). Drafts impact, risk, window, rollback and the required approver of the change '
         'from the change record, the CMDB relations and the 90-day history (read-only). The engineer of the next task owns '
         'the assessment; with unknown relations or confidence below 0.8 the required approver becomes the CAB. Timeout or '
         'agent error: the engineer assesses the change without a draft.')
gw('Gw_AG5_merge', 2700, 4180)
old = retarget('Flow_0jw2j7d', 'Task_AG5_DraftChange', [(2700, 4706), (2700, 4370)])
lb = ed['Flow_0jw2j7d'][0].find('bpmndi:BPMNLabel/dc:Bounds', NS)
lb.set('x', '2708'); lb.set('y', '4630'); lb.set('width', '80'); lb.set('height', '27')
flow('Flow_AG5_1', 'Task_AG5_DraftChange', 'Gw_AG5_merge', [(2700, 4290), (2700, 4205)])
flow('Flow_AG5_m', 'Gw_AG5_merge', old, [(2700, 4155), (2700, 4100), (2845, 4100)])
boundary('Ev_AG5_error', 'Task_AG5_DraftChange', 'error', ER, 2665, 4370, (2618, 4406, 56, 14))
boundary('Ev_AG5_timeout', 'Task_AG5_DraftChange', 'timer', TO, 2735, 4370, (2748, 4406, 60, 27))
flow('Flow_AG5_er', 'Ev_AG5_error', 'Gw_AG5_merge', [(2665, 4388), (2665, 4400), (2610, 4400), (2610, 4180), (2675, 4180)])
flow('Flow_AG5_to', 'Ev_AG5_timeout', 'Gw_AG5_merge', [(2735, 4388), (2735, 4400), (2790, 4400), (2790, 4180), (2725, 4180)])
e = etree.SubElement(proc, B + 'dataObjectReference', id='DataObjectReference_ChangeDraft', name='Change [risk drafted]',
                     dataObjectRef='DataObject_1vn7g14')
el['DataObjectReference_ChangeDraft'] = e
shape('DataObjectReference_ChangeDraft', 2565, 4410, 36, 50, (2543, 4463, 80, 27))
assoc_out('Task_AG5_DraftChange', 'DataObjectReference_ChangeDraft', [(2650, 4340), (2601, 4425)])

# ---------- 9. AG6 Security Triage, before the analyst ----------
node('scriptTask', 'Task_AG6_Triage', 'Triage Security Alerts', 2620, 5200, 100, 80,
     doc='AI agent AG6 Security Triage (recommends). Correlates the alerts of one incident (SIEM, EDR, threat intelligence, '
         'read-only), summarises them, proposes the class, the NIS2 significance, the playbooks and the 24 h / 72 h / 1 month '
         'deadlines, and drafts the CNCS early warning. Always hands over to the L3 analyst; significant, or "not '
         'significant" below 0.9, pages the CISO at once. Timeout or agent error: the analyst works from the raw alerts.')
gw('Gw_AG6_merge', 2550, 5240)
old = retarget('Flow_0tt0c38', 'Task_AG6_Triage', [(2870, 5240), (2720, 5240)])
flow('Flow_AG6_1', 'Task_AG6_Triage', 'Gw_AG6_merge', [(2620, 5240), (2575, 5240)])
flow('Flow_AG6_m', 'Gw_AG6_merge', old, [(2525, 5240), (2480, 5240)])
boundary('Ev_AG6_error', 'Task_AG6_Triage', 'error', ER, 2640, 5280, (2585, 5300, 56, 14))
boundary('Ev_AG6_timeout', 'Task_AG6_Triage', 'timer', TO, 2700, 5280, (2722, 5296, 60, 27))
flow('Flow_AG6_er', 'Ev_AG6_error', 'Gw_AG6_merge', [(2640, 5298), (2640, 5315), (2560, 5315), (2560, 5255)])
flow('Flow_AG6_to', 'Ev_AG6_timeout', 'Gw_AG6_merge', [(2700, 5298), (2700, 5330), (2540, 5330), (2540, 5255)])
etree.SubElement(proc, B + 'dataObject', id='DataObject_SecurityCase')
e = etree.SubElement(proc, B + 'dataObjectReference', id='DataObjectReference_SecTriaged', name='Security Case [triaged]',
                     dataObjectRef='DataObject_SecurityCase')
el['DataObjectReference_SecTriaged'] = e
shape('DataObjectReference_SecTriaged', 2652, 5095, 36, 50, (2630, 5065, 80, 27))
assoc_out('Task_AG6_Triage', 'DataObjectReference_SecTriaged', [(2670, 5200), (2670, 5145)])
assoc_in('t_sec', 'DataObjectReference_SecTriaged', [(2652, 5125), (2480, 5215)])

t.write(DST, xml_declaration=True, encoding='UTF-8')
print('ok')
