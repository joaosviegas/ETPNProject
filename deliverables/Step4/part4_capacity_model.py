"""Part 4(e) capacity with agents, built on the Part 3(d) central scenario (same method:
expected minutes per incoming case, A = 152 h/person/month, utilisation = H/A).
Part 3 values are copied from Step3_relatorio.docx; agent savings are ours (see comments)."""
V=7.3333                      # verification Tri(2,5,15)
LAM_I, LAM_A = 1290.92, 300   # arrivals per month
CLI_I, CLI_A = 90, 86
A={'L1':456.00,'L2':594.32,'L3':310.08,'SM':152.0,'CONS':304.0,'ENG':668.80}
# Part 3 central: minutes per incoming case and fixed hours per month
P3={'L1':17.1133,'L2':24.8577,'L3':12.9087,'SM':2.5489,'CONS':21.1667,'ENG':122.4256}
FIX={'L1':300*0.29*8.6667/60,'L2':0,'L3':0,'SM':16.14+0.67,'CONS':2.50+5.02+3.23+2.50+7.5,'ENG':8+2.54}
P3_UTIL={'L1':83.50,'L2':89.99,'L3':89.57,'SM':47.13,'CONS':39.17,'ENG':93.10}
L2_POOL=0.335874; L3_POOL=0.142104; C=0.041590
def scenario(misroute=0.02, review=0.15, rb_share=0.22, rb_K=17.5, diag=6.67, verify_auto=1.0, l3_shift=0.0,
             app_work=0.10, est_check=15.0, chg_draft=0.40, sec=0.40, kb=0.60):
    m=dict(P3)
    # L1: AG1 classifies; L1 reviews `review` of tickets (Tri(2,4,10)) -- BIMP L2 model: 0.15
    m['L1']-= 0.955*5.3333*(1-review)
    # L2: per eligible L2 case: diagnosis by AG3 (person 6.7 min in the model without agents),
    # verification by read-only checks, approved runbook run by the engine instead of applied by hand
    m['L2']-= L2_POOL*(diag + verify_auto*V + rb_share*rb_K) + 0.444075*0.03*13.3
    m['L2']-= C*0.85*35*chg_draft                     # AG5 drafts risk, impact, rollback
    # routing: AG1 enrichment + AG3 diagnosis before assignment cut misrouting from 4.5% (Part 3) to `misroute`
    D=0.5921; m['L2']-= D*(0.045/0.955 - misroute/(1-misroute))*16.6667
    # L3: verification checks, knowledge drafts (AG7), security triage (AG6), change drafts (AG5), vendor (AG4)
    m['L3']-= L3_POOL*0.82*verify_auto*V + L3_POOL*5*kb + 0.0124*90*sec + C*0.15*35*chg_draft + L3_POOL*0.18*0.5*10
    # shift-left: share of L3 incidents solved at L2 with runbooks written by L3 (AG7 drafts them)
    if l3_shift:
        moved=L3_POOL*l3_shift; m['L3']-=moved*(1.4*38.08*0.77); m['L2']+=moved*(5.33+0.22*0)  # L2 confirms and approves the runbook
    # consultants: AG1 checks the application form at intake (triage 85% automated)
    m['CONS']-= 16.6667*(1-review)
    # application engineers: AG8 drafts every estimate (senior checks), AG3 diagnosis on DocFlow issues
    m['ENG']-= 0.43*(0.5*10+0.5*51.6667) - 0.43*(0.5*10+0.5*est_check)
    m['ENG']-= (m['ENG']-0.43*(0.5*10+0.5*est_check))*app_work
    H={k:(LAM_I if k in('L1','L2','L3','SM') else LAM_A)*m[k]/60+FIX[k] for k in m}
    # L1 core in Part 3 is 368.20 h; L1 fixed is the phone capture 12.56 h
    U={k:100*H[k]/A[k] for k in m}
    return m,H,U
def clients(U,ceiling):
    bi=max(['L1','L2','L3','SM'],key=lambda k:U[k]); ba=max(['CONS','ENG'],key=lambda k:U[k])
    # capacity: (A*ceiling - fixed) / (minutes per case)
    return bi,ba
def cap(m,k,lam,ceiling):
    return (A[k]*ceiling/100-FIX[k])*60/m[k]
if __name__=='__main__':  # run: python3 part4_capacity_model.py
    out=[]
    for name,kw in [('Limited',dict(misroute=0.045,review=0.30,app_work=0.05,sec=0.2,kb=0.4,chg_draft=0.2,verify_auto=0.5)),
                    ('Central',{}),
                    ('Strong',dict(review=0.10,rb_share=0.40,app_work=0.20,l3_shift=0.25,est_check=10))]:
        m,H,U=scenario(**kw)
        ci={c:min(cap(m,k,LAM_I,c) for k in ('L1','L2','L3','SM')) for c in (100,85)}
        ca={c:min(cap(m,k,LAM_A,c) for k in ('CONS','ENG')) for c in (100,85)}
        bi=max(['L1','L2','L3','SM'],key=lambda k:U[k]); ba=max(['CONS','ENG'],key=lambda k:U[k])
        ei={c:(ci[c]-LAM_I)/(LAM_I/CLI_I) for c in ci}; ea={c:(ca[c]-LAM_A)/(LAM_A/CLI_A) for c in ca}
        print(f'== {name}: '+', '.join(f'{k} {U[k]:.1f}%' for k in U))
        print(f'   infra bottleneck {bi}: cap {ci[100]:.0f}/month at 100% (+{ei[100]:.0f} clients), {ci[85]:.0f} at 85% ({ei[85]:+.0f})')
        print(f'   apps  bottleneck {ba}: cap {ca[100]:.0f}/month at 100% (+{ea[100]:.0f} clients), {ca[85]:.0f} at 85% ({ea[85]:+.0f})')
        print('   min/case', {k:round(v,2) for k,v in m.items()})
        out.append((name,U,ci,ca,ei,ea,bi,ba))
    import json; json.dump([(o[0],o[1],o[2],o[3],o[4],o[5],o[6],o[7]) for o in out],open('cap_results.json','w'),indent=1)

# ---- How wrong can the savings be? (report, Part 4(e)) ----
def extra_clients(m, ceiling):
    """Extra clients the bottleneck allows at a utilisation ceiling (infra, apps)."""
    ci = min(cap(m, k, LAM_I, ceiling) for k in ('L1', 'L2', 'L3', 'SM'))
    ca = min(cap(m, k, LAM_A, ceiling) for k in ('CONS', 'ENG'))
    return (ci - LAM_I) / (LAM_I / CLI_I), (ca - LAM_A) / (LAM_A / CLI_A)

def sensitivity():
    mC, _, _ = scenario()
    scaled = lambda f: {k: P3[k] - f * (P3[k] - mC[k]) for k in P3}   # f = share of the central savings
    print('\n== All savings scaled together (f = share of the central savings)')
    for f in (0, 0.25, 0.5, 0.75, 1):
        i100, a100 = extra_clients(scaled(f), 100); i85, a85 = extra_clients(scaled(f), 85)
        print(f'   f={f:.2f}: +{i100:.0f} infra / +{a100:.0f} apps at 100%;  {i85:+.0f} / {a85:+.0f} at 85%')
    for idx, name in ((0, 'infrastructure'), (1, 'applications')):
        f = next(x / 100 for x in range(101) if extra_clients(scaled(x / 100), 85)[idx] >= 0)
        print(f'   headroom at 85% for {name} needs at least {f:.0%} of the central savings')
    print('== One saving halved at a time (change in extra clients at 100%)')
    base = extra_clients(mC, 100)
    for name, kw in [('AG3 diagnosis', dict(diag=6.67 / 2)), ('read-only verification', dict(verify_auto=0.5)),
                     ('runbooks run by the engine', dict(rb_share=0.11)), ('AG1 review 30% instead of 15%', dict(review=0.30)),
                     ('misrouting 3.25% instead of 2%', dict(misroute=0.0325)), ('AG7 drafts', dict(kb=0.3)),
                     ('AG6 triage', dict(sec=0.2)), ('AG5 drafts', dict(chg_draft=0.2)),
                     ('AG3 on applications', dict(app_work=0.05)), ('AG8 estimates', dict(est_check=33.3))]:
        m, _, _ = scenario(**kw); e = extra_clients(m, 100)
        print(f'   {name:32s} infra {e[0] - base[0]:+5.1f}  apps {e[1] - base[1]:+5.1f}')

if __name__ == '__main__':
    sensitivity()
