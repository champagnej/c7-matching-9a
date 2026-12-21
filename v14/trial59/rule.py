"""Fold a rectangle into one free-prefix word per suffix.
Node indices refer to the immutable trial37 base. The replays check all uses."""
from copy import deepcopy
folds={2:(1,1),3:(1,1,1),4:(1,1,1,1),5:(1,1,1,1,1),6:(1,1,1,1,2),7:(1,1,1,2,2),8:(1,1,1,2,3),9:(1,1,1,1,2,3)}
suffix={1:(0,2,5,5),2:(66,68,69,85),3:(122,124,121,146)}
def alternative(plan):
    p=deepcopy(plan)
    ref=p['refinement']
    for d,shape in folds.items():
        a,x,L=0,8,1
        for r in shape[1:]:
            u,v,f,n=suffix[r]
            j=len(ref['nodes'])
            ref['nodes'].extend([[[-L,u],[a,f]],[[-L,v],[x,n]]])
            a,x,L=j,j+1,L+r
        assert L==d
        ref['roots'][d-1].update(A=a,X=x)
    ref['reshaped']=True
    return p
def allowed(x,y):
    return not set(x+y)&set('AX') or ''.join(sorted(x+y)) in ('AH','AX','VX')
def joinframes(frames,p):
    from leafdag import refined
    restricted={k:({(x,y) for x,y in E if k not in folds or allowed(x,y)},D) for k,(E,D) in frames.items()}
    f=refined(alternative(p),restricted)
    out=dict(frames)
    for k in folds:
        E,D=frames[k]
        trans=str.maketrans('AX','JK')
        out[k]=(E|{(x.translate(trans),y.translate(trans)) for x,y in f[k][0]},
                dict(D,J=f[k][1]['A'],K=f[k][1]['X']))
    return out
def replace(W,j):
    return [w[:j]+w[j].translate(str.maketrans('AX','JK'))+w[j+1:] for w in W]
