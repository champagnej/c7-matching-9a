"""Independent checker for the C7 Iter15 certificate (Theta(C7) > 3.25885684).

Adapted from ../../c7-closure13-fable-review/review_check.py (itself written from the
closure13 README).  The Y, Z, W labels and the round schedule are added from the Iter15
README ("Reconstructing the certificate", "Three additional labels ...") and iter.json.
No code is imported or copied from iter_check.py or iter_audit.py.

Usage:  python -B iter15_review_check.py <json> <num> <den> <rounds> [--yz N] [--noweight]
        [--log NAME]

Model.
  A word is a partial word. Two words separate if some position fixed in both has
  circular distance >= 2 in Z/7. "Touch" means not separate.
  Every set is described structurally as a union of products of items on disjoint
  coordinate blocks. For products, (a,b) touches (c,d) iff a touches c and b touches d,
  so "term pairs separate in some factor" is exact for public nodes and sound for trees.

Facts about the previous list used at a call (the only things assumed):
  F1  P and Q placed at the SAME call region separate (both are parts of one code L(m)).
  F2  Q separates from every word whose projection on the left interval is an even
      ordinary word (Q is defined as the words whose public part touches no even word).
  Calls from the i-bit and the j-bit of one node are treated as DIFFERENT regions
  (conservative). Free groups separate from nothing. P separates from nothing else.

Usage:  python -B review_check.py closure.json 325885680 100000000
"""
import sys, json, itertools
from functools import lru_cache

sys.setrecursionlimit(100000)
try:
    import psutil, os
    psutil.Process(os.getpid()).nice(psutil.BELOW_NORMAL_PRIORITY_CLASS)
    PRIO = 'below-normal (psutil)'
except Exception as e:  # pragma: no cover
    PRIO = 'unchanged (%s)' % type(e).__name__

def _guard():
    """Exit if this process passes 1.5 GB or the machine's free commit drops below 700 MB."""
    import threading, time
    try:
        import psutil, os
        me = psutil.Process(os.getpid())
    except Exception:
        return
    def loop():
        while True:
            rss = me.memory_info().rss
            sw = psutil.virtual_memory().available + psutil.swap_memory().free
            if rss > 0.95e9 or sw < 7e8:
                print('MEMORY GUARD: rss %.0f MB, free %.0f MB, exiting' % (rss / 1e6, sw / 1e6), flush=True)
                os._exit(3)
            time.sleep(1)
    threading.Thread(target=loop, daemon=True).start()
_guard()

LOG = []
def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    LOG.append(s)

def need(cond, msg):
    if not cond:
        say('FAIL', msg)
        raise SystemExit(1)

# ---------------------------------------------------------------- 5-letter groups
def digits(x):
    need(isinstance(x, int) and 0 <= x < 7 ** 5, 'bad group code %r' % (x,))
    return tuple((x // 7 ** k) % 7 for k in range(5))

NEIGH = {}
def neigh(x):
    """All fully fixed 5-letter words touching x (circular distance <= 1 everywhere)."""
    if x not in NEIGH:
        ds = digits(x)
        out = set()
        for delta in itertools.product((-1, 0, 1), repeat=5):
            out.add(sum(((ds[k] + delta[k]) % 7) * 7 ** k for k in range(5)))
        NEIGH[x] = frozenset(out)
    return NEIGH[x]

def touch_word(x, y):
    a, b = digits(x), digits(y)
    return all((a[k] - b[k]) % 7 in (0, 1, 6) for k in range(5))

def is_code_set(S):
    S = set(S)
    return all(neigh(x) & S == {x} for x in S)

def sets_separate(S, T):
    T = set(T)
    return all(not (neigh(x) & T) for x in S)

# ---------------------------------------------------------------- seed and leaves
_LEAF = {}
def leaf_sets(seed, orient):
    """Memoised per orientation (memory: the sets are shared by every leaf)."""
    key = (id(seed), orient)
    if key not in _LEAF:
        _LEAF[key] = _leaf_sets(seed, orient)
    return _LEAF[key]

def _leaf_sets(seed, orient):
    s = {k: frozenset(v) for k, v in seed.items()}
    for k, v in seed.items():
        need(len(set(v)) == len(v), 'duplicate word in seed %s' % k)
    if orient == 'b':
        s = dict(s, A=s['D'], D=s['A'], H=s['V'], V=s['H'])
    need(orient in ('a', 'b'), 'bad leaf %r' % orient)
    ordin = {k: s[k] for k in 'NADBHV'}
    ext = dict(B=s['B'], H=s['H'], V=s['V'], T=s['N'], I=s['A'], G=s['D'],
               X=s['N'] | s['D'], L=s['N'], R=s['D'], J=s['N'] | s['A'], K=s['D'])
    # Iter15 README: at a leaf Y = I, Z = L, W = Z + K.
    ext['Y'] = ext['I']; ext['Z'] = ext['L']; ext['W'] = ext['Z'] | ext['K']
    return ordin, ext

EXT = 'BHVIGTXLRJKYZW'
YZ = None  # set from the JSON field 'yz' (or --yz override)
ORD = 'NADBHV'
# Left letters read as ordinary labels of the left child in a four-entry record.
# Default 'NAD' (B,H,V on the left are the left child's extended labels).
# With --ordbhv, B,H,V on the left are read as ordinary labels instead (README ambiguity).
ORD_LEFT = 'NADBHV' if '--ordbhv' in sys.argv else 'NAD'

def ext_rules(bits, wl):
    """README table. Left letters: 'o:'=ordinary of left child, 'e:'=extended of left
    child, ('call',slot,PQ), 'free'. Right letters: extended of right child."""
    two = bits is None
    i, j = (0, 0) if two else bits
    def L(c):
        if c == '*':
            return 'free'
        if two:  # substitute T,I,G for ordinary N,A,D
            c = {'N': 'T', 'A': 'I', 'D': 'G'}.get(c, c)
            return ('e', c)
        if c in ORD_LEFT:
            return ('o', c)
        return ('e', c)
    p = [L('N')] if not i else [('call', 'i', 'P')]
    q = [L('A'), L('D')] if not i else [('call', 'i', 'Q')]
    u = [L('N')] if not j else [('call', 'j', 'P')]
    v = [L('A'), L('D')] if not j else [('call', 'j', 'Q')]
    t = lambda a, b: [(L(a), b)]
    many = lambda lefts, b: [(x, b) for x in lefts]
    R = {}
    R['B'] = t('B', 'B') + t('H', 'G') + t('V', 'I') + t('D', 'V') + t('A', 'H')
    R['H'] = t('H', 'T') + t('N', 'V')
    R['V'] = t('V', 'T') + t('N', 'H')
    R['I'] = t('I', 'T') + many(p, 'G')
    R['G'] = t('G', 'T') + many(u, 'I')
    R['T'] = t('T', 'T') + many(q, 'G') + many(v, 'I')
    R['X'] = t('X', 'T') + many(q, 'G') + t('*', 'I')
    R['L'] = t('L', 'T') + many(q, 'G')
    R['R'] = t('R', 'T') + t('*', 'I')
    R['J'] = t('J', 'T') + t('*', 'G')
    R['K'] = t('K', 'T') + t('*', 'I')
    # Iter15 README: Y = YT + fG, Z = ZT + gG.
    #   two-entry: f = T, g = I + G of the left child (L() maps N,A,D -> T,I,G).
    #   four-entry: f = P, g = Q of the preceding round (slot i, same region as the
    #   other labels' i-call) iff i = 1 and left width wl > yz; else ordinary N, A + D.
    if (not two) and i == 1 and wl > YZ:
        f = [('call', 'i', 'P')]; g = [('call', 'i', 'Q')]
    else:
        f = [L('N')]; g = [L('A'), L('D')]
    R['Y'] = t('Y', 'T') + many(f, 'G')
    R['Z'] = t('Z', 'T') + many(g, 'G')
    # W = Z + K (separated union of the two term lists).
    R['W'] = R['Z'] + R['K']
    return R

ORD_RULES = {  # README "In the ordinary recursion ..."
    'B': ['BB', 'HD', 'VA', 'DV', 'AH'], 'H': ['HN', 'NV'], 'V': ['VN', 'NH'],
    'N': ['NN', 'AA', 'AD', 'DA', 'DD'], 'A': ['AN', 'ND'], 'D': ['DN', 'NA']}

class Tree:
    """One private tree. Nodes are numbered; labels are ('e',X) or ('o',X)."""
    def __init__(self, t, seed, name):
        self.seed = seed
        self.name = name
        self.nodes = []
        self.root = self.build(t)

    def build(self, t):
        if isinstance(t, str):
            o, e = leaf_sets(self.seed, t)
            nid = len(self.nodes)
            self.nodes.append(dict(kind='leaf', width=1, ord=o, ext=e, orient=t))
            return nid
        need(isinstance(t, list) and len(t) in (2, 4), 'bad tree record')
        l = self.build(t[0]); r = self.build(t[1])
        bits = None
        if len(t) == 4:
            need(all(b in (0, 1) and type(b) == int for b in t[2:]), 'bad bits')
            bits = (t[2], t[3])
        nid = len(self.nodes)
        wl = self.nodes[l]['width']
        terms = {}
        for X, tl in ext_rules(bits, wl).items():
            out = []
            for li, rc in tl:
                if li == 'free':
                    left = ('free',)
                elif li[0] == 'call':
                    left = ('call', nid, li[1], li[2], wl)
                else:
                    left = (li[0], l, li[1])
                out.append((left, ('e', r, rc)))
            terms[('e', X)] = out
        for X, tl in ORD_RULES.items():
            terms[('o', X)] = [(('o', l, a), ('o', r, b)) for a, b in tl]
        self.nodes.append(dict(kind='node', width=wl + self.nodes[r]['width'],
                               left=l, right=r, bits=bits, terms=terms))
        return nid

    def calls(self):
        out = []
        for nid, n in enumerate(self.nodes):
            if n['kind'] == 'node' and n['bits']:
                for slot, b in zip('ij', n['bits']):
                    if b:
                        out.append((nid, slot, self.nodes[n['left']]['width']))
        return out

    # ---- structural facts (all memoised per tree)
    def leafset(self, nid, lab):
        n = self.nodes[nid]
        return n['ord'][lab[1]] if lab[0] == 'o' else n['ext'][lab[1]]

    @lru_cache(maxsize=None)
    def sep(self, nid, X, Y):
        n = self.nodes[nid]
        if n['kind'] == 'leaf':
            return sets_separate(self.leafset(nid, X), self.leafset(nid, Y))
        for a, b in n['terms'][X]:
            for c, d in n['terms'][Y]:
                if not (self.sep_item(a, c) or self.sep_item(b, d)):
                    return False
        return True

    def sep_item(self, a, c):
        if a[0] == 'free' or c[0] == 'free':
            return False
        if a[0] == 'call' and c[0] == 'call':
            # F1 only for the same region (same node, same slot) and P against Q.
            return a[1:3] == c[1:3] and {a[3], c[3]} == {'P', 'Q'}
        if a[0] == 'call' or c[0] == 'call':
            call, other = (a, c) if a[0] == 'call' else (c, a)
            if call[3] == 'Q':  # F2
                return self.parity(other[1], (other[0], other[2])) == frozenset({0})
            return False
        need(a[1] == c[1], 'items on different nodes compared')
        return self.sep(a[1], (a[0], a[2]), (c[0], c[2]))

    @lru_cache(maxsize=None)
    def code(self, nid, X):
        n = self.nodes[nid]
        if n['kind'] == 'leaf':
            return is_code_set(self.leafset(nid, X))
        T = n['terms'][X]
        for a, b in T:
            if not (self.code_item(a) and self.code_item(b)):
                return False
        for (a, b), (c, d) in itertools.combinations(T, 2):
            if not (self.sep_item(a, c) or self.sep_item(b, d)):
                return False
        return True

    def code_item(self, a):
        if a[0] in ('free', 'call'):
            return True  # free word; P and Q are subsets of a verified code
        return self.code(a[1], (a[0], a[2]))

    @lru_cache(maxsize=None)
    def parity(self, nid, X):
        """Set of parities if every word is an ordinary (N or A/D per group) word
        on this node's interval; None if some word is not."""
        n = self.nodes[nid]
        if n['kind'] == 'leaf':
            S = self.leafset(nid, X)
            out = set()
            for w in S:
                if w in EVEN1:
                    out.add(0)
                elif w in ODD1:
                    out.add(1)
                else:
                    return None
            return frozenset(out)
        out = set()
        for a, b in n['terms'][X]:
            if a[0] in ('free', 'call'):
                return None
            pa = self.parity(a[1], (a[0], a[2])); pb = self.parity(b[1], (b[0], b[2]))
            if pa is None or pb is None:
                return None
            out |= {(x + y) % 2 for x in pa for y in pb}
        return frozenset(out)

    @lru_cache(maxsize=None)
    def minfix(self, nid, X):
        """Lower bound on fixed groups of any word (calls and free count 0)."""
        n = self.nodes[nid]
        if n['kind'] == 'leaf':
            return 1
        best = None
        for a, b in n['terms'][X]:
            v = 0
            for it in (a, b):
                if it[0] not in ('free', 'call'):
                    v += self.minfix(it[1], (it[0], it[2]))
            best = v if best is None else min(best, v)
        return best

    # ---- weights, lower (floor) or upper (ceil) fixed point
    def weights(self, prev, ar):
        memo = {}
        def w(nid, X):
            key = (nid, X)
            if key in memo:
                return memo[key]
            n = self.nodes[nid]
            if n['kind'] == 'leaf':
                val = len(self.leafset(nid, X)) * ar.z5
            else:
                val = 0
                for a, b in n['terms'][X]:
                    val += ar.mul(item(a), item(b))
            memo[key] = val
            return val
        def item(a):
            if a[0] == 'free':
                return ar.one
            if a[0] == 'call':
                return prev[a[4]][a[3]]
            return w(a[1], (a[0], a[2]))
        return lambda X: w(self.root, ('e', X))

class Arith:
    def __init__(self, num, den, up=False, bits=330):
        self.S = 1 << bits
        self.one = self.S
        self.up = up
        x = self.S * den ** 5
        self.z5 = -((-x) // num ** 5) if up else x // num ** 5  # t^-5 directed
        self.z1 = (-((-self.S * den) // num)) if up else (self.S * den) // num
    def mul(self, a, b):
        return -((-a * b) // self.S) if self.up else (a * b) // self.S
    def power5(self, g):
        p = self.one
        for _ in range(g):
            p = self.mul(p, self.z5)
        return p

# ---------------------------------------------------------------- public nodes
class Public:
    def __init__(self, nodes):
        self.nodes = nodes
        self.width = {}
        for i, nd in enumerate(nodes):
            need(isinstance(nd, list) and len(nd) > 0, 'empty public node %d' % i)
            if all(type(x) == int for x in nd):
                self.width[i] = 1
                for x in nd:
                    digits(x)
            else:
                ws = set()
                for term in nd:
                    need(isinstance(term, list) and len(term) >= 1, 'bad term')
                    for a in term:
                        need(type(a) == int and a < i and (a < 0 or a in self.width),
                             'public node %d refers forward' % i)
                    ws.add(sum(self.w(a) for a in term))
                need(len(ws) == 1, 'public node %d has terms of different widths' % i)
                self.width[i] = ws.pop()

    def w(self, a):
        return -a if a < 0 else self.width[a]

    def is_leaf(self, a):
        return a >= 0 and self.width[a] == 1 and all(type(x) == int for x in self.nodes[a])

    def expand(self, a):
        """Terms of a multi-group item as tuples of items."""
        if a < 0:
            return [tuple([-1] * (-a))]
        return [tuple(t) for t in self.nodes[a]]

    @lru_cache(maxsize=None)
    def touch_node(self, a, b):
        if a < 0 or b < 0:
            return True  # a free block touches every word
        if self.is_leaf(a) and self.is_leaf(b):
            B = set(self.nodes[b])
            return any(neigh(x) & B for x in self.nodes[a])
        big = a if self.w(a) >= self.w(b) and not self.is_leaf(a) else b
        other = b if big == a else a
        return any(self.touch_seq(t, (other,)) for t in self.expand(big))

    @lru_cache(maxsize=None)
    def touch_seq(self, xs, ys):
        if not xs:
            need(not ys, 'width mismatch')
            return True
        x, y = xs[0], ys[0]
        wx, wy = self.w(x), self.w(y)
        if wx == wy:
            return self.touch_node(x, y) and self.touch_seq(xs[1:], ys[1:])
        if wx > wy:
            return any(self.touch_seq(t + xs[1:], ys) for t in self.expand(x))
        return any(self.touch_seq(xs, t + ys[1:]) for t in self.expand(y))

    def sep(self, a, b):
        need(self.w(a) == self.w(b), 'public widths differ')
        return not self.touch_node(a, b)

    @lru_cache(maxsize=None)
    def code(self, a):
        if a < 0:
            return True
        if self.is_leaf(a):
            return len(set(self.nodes[a])) == len(self.nodes[a]) and is_code_set(self.nodes[a])
        T = self.expand(a)
        for t in T:
            if not all(self.code(x) for x in t):
                return False
        for s, t in itertools.combinations(T, 2):
            if self.touch_seq(s, t):
                return False
        return True

    @lru_cache(maxsize=None)
    def types(self, a):
        """dict (fixed groups, parity set touched in the even/odd ordinary sense) -> count."""
        if a < 0:
            return {(0, frozenset({0, 1})): 1} if a == -1 else self.prod_types([-1] * (-a))
        if self.is_leaf(a):
            out = {}
            for x in self.nodes[a]:
                nb = neigh(x)
                s = frozenset(([0] if nb & EVEN1 else []) + ([1] if nb & ODD1 else []))
                out[(1, s)] = out.get((1, s), 0) + 1
            return out
        out = {}
        for t in self.expand(a):
            for k, v in self.prod_types(list(t)).items():
                out[k] = out.get(k, 0) + v
        return out

    def prod_types(self, items):
        cur = {(0, frozenset({0})): 1}
        for it in items:
            nxt = {}
            for (g1, s1), c1 in cur.items():
                for (g2, s2), c2 in self.types(it).items():
                    k = (g1 + g2, frozenset((x + y) % 2 for x in s1 for y in s2))
                    nxt[k] = nxt.get(k, 0) + c1 * c2
            cur = nxt
        return cur

EVEN1 = ODD1 = None

def main():
    global EVEN1, ODD1, YZ
    import time, hashlib
    t0 = time.time()
    path, num, den, want_rounds = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
    raw = open(path, 'rb').read()
    data = json.loads(raw)
    say('input', path, 'sha256', hashlib.sha256(raw).hexdigest())
    say('cutoff t = %d/%d, expected rounds %d' % (num, den, want_rounds))
    say('process priority', PRIO)
    need(type(data.get('yz')) == int, 'missing integer field yz')
    YZ = data['yz']
    if '--yz' in sys.argv:
        YZ = int(sys.argv[sys.argv.index('--yz') + 1])
        say('OVERRIDE yz =', YZ, '(json has %d)' % data['yz'])
    say('yz threshold', YZ)
    seed = data['seed']
    need(sorted(seed) == sorted('BNADHV'), 'seed keys')
    EVEN1 = frozenset(seed['N']); ODD1 = frozenset(seed['A']) | frozenset(seed['D'])
    need(not (EVEN1 & ODD1), 'N meets A or D')
    # seed facts used by round 0 (P0 = even, Q0 = odd ordinary product)
    for k in 'NAD':
        need(is_code_set(seed[k]), 'seed %s not a code' % k)
    for a, b in [('N', 'A'), ('N', 'D'), ('A', 'D')]:
        need(sets_separate(seed[a], seed[b]), 'seed %s vs %s touch' % (a, b))
    say('seed: N,A,D are codes and pairwise separated; sizes', {k: len(v) for k, v in seed.items()})

    pub = Public(data['public'])
    say('public nodes', len(data['public']), 'max width', max(pub.width.values()))

    nwidth = len(data['rows'])
    tables = [(data['start'], data['trees'])] + [tuple(x) for x in data['later']]
    need(type(data['start']) == int and data['start'] >= 1, 'start')
    for x in data['later']:
        need(isinstance(x, list) and len(x) == 2 and type(x[0]) == int and x[0] >= 1, 'later entry')
    rounds = sum(r for r, _ in tables)
    say('tables', len(tables), 'schedule', [r for r, _ in tables], 'rounds', rounds)
    need(rounds == want_rounds, 'round count %d != %d' % (rounds, want_rounds))

    # ---- structure checks per table
    built = []
    for ti, (reps, trees) in enumerate(tables):
        need(len(trees) == nwidth, 'table width count')
        tt = []
        for m, ts in enumerate(trees, 1):
            row = [Tree(t, seed, 'table%d/m%d/tree%d' % (ti, m, k)) for k, t in enumerate(ts)]
            for tr in row:
                for nid, slot, wl in tr.calls():
                    need(1 <= wl <= nwidth, 'call width %d out of range' % wl)
            tt.append(row)
        built.append(tt)

    rowpairs = 0; pubsep_used = 0
    # ---- Iter15 label comparisons at EVERY node of every tree (README: hold at every node)
    REQ = ['YH', 'YK', 'YR', 'YZ', 'YW', 'ZH', 'ZV', 'ZK', 'ZR', 'WV']
    final_forest = data['inner'][1]
    alltrees = [tr for tt in built for row in tt for tr in row] + \
               [Tree(t, seed, 'inner/tree%d' % k) for k, t in enumerate(final_forest)]
    nnodes = 0; callf = 0; ordf = 0
    for tr in alltrees:
        for nid, n in enumerate(tr.nodes):
            nnodes += 1
            for a, b in REQ:
                need(tr.sep(nid, ('e', a), ('e', b)),
                     '%s node %d: %s does not separate from %s' % (tr.name, nid, a, b))
            for c in 'YZW':
                need(tr.code(nid, ('e', c)), '%s node %d: %s not a code' % (tr.name, nid, c))
            if n['kind'] == 'node' and n['bits'] is not None:
                if n['bits'][0] == 1 and tr.nodes[n['left']]['width'] > YZ:
                    callf += 1
                else:
                    ordf += 1
    say('PASS labels: at all %d nodes of %d trees, Y,Z,W are codes and %s separate; '
        'four-entry nodes using previous P,Q for f,g: %d, ordinary N,A+D: %d'
        % (nnodes, len(alltrees), ','.join(REQ), callf, ordf))
    for ti, tt in enumerate(built):
        for m in range(1, nwidth + 1):
            rows = data['rows'][m - 1]; trees = tt[m - 1]
            for u, lab in rows:
                need(pub.w(u) == m, 'row public width')
                need(len(lab) == len(trees), 'row label length')
                need(pub.code(u), 'public node %d not a code' % u)
                for tr, c in zip(trees, lab):
                    need(c == '*' or c in EXT, 'bad label')
                    if c != '*':
                        need(tr.code(tr.root, ('e', c)), '%s label %s not a code' % (tr.name, c))
            for (u, x), (v, y) in itertools.combinations(rows, 2):
                rowpairs += 1
                ok = any(a != '*' and b != '*' and tr.sep(tr.root, ('e', a), ('e', b))
                         for tr, a, b in zip(trees, x, y))
                if not ok:
                    pubsep_used += 1
                    need(pub.sep(u, v), 'rows %s %s and %s %s of width %d table %d touch'
                         % (u, x, v, y, m, ti))
    say('PASS rows: all %d row pairs (over all %d tables) separate; %d needed the public part'
        % (rowpairs, len(built), pubsep_used))

    words, forest = data['inner']
    need(len(words) == 18 and len(set(words)) == 18, '18 distinct patterns')
    final = [Tree(t, seed, 'inner/tree%d' % k) for k, t in enumerate(forest)]
    for tr in final:
        for nid, slot, wl in tr.calls():
            need(1 <= wl <= nwidth, 'inner call width')
    for s in words:
        need(len(s) == 3, 'pattern length')
        for tr, c in zip(final, s):
            need(c in EXT, 'pattern letter')
            need(tr.code(tr.root, ('e', c)), 'inner %s not a code' % c)
            need(tr.minfix(tr.root, ('e', c)) >= 1, 'label with possibly no fixed group')
    pairs = 0; witness = {}
    for x, y in itertools.combinations(words, 2):
        ks = [k for k in range(3) if final[k].sep(final[k].root, ('e', x[k]), ('e', y[k]))]
        need(ks, 'final patterns %s and %s touch' % (x, y))
        witness[(x, y)] = ks
        pairs += 1
    say('PASS final: %d pattern pairs separate; every pattern label is a code; min fixed groups >= 1'
        % pairs)
    say('separating trees per pair:', ' '.join('%s-%s:%s' % (x, y, ''.join(map(str, k)))
                                              for (x, y), k in witness.items()))
    # relation table at each final root, for the report
    for k, tr in enumerate(final):
        rel = [a + b for a, b in itertools.combinations(EXT, 2) if tr.sep(tr.root, ('e', a), ('e', b))]
        say('inner tree %d separated label pairs:' % k, ' '.join(rel))
    say('structure checks done in %.1f s' % (time.time() - t0))
    if '--noweight' in sys.argv:
        say('weights skipped (--noweight)')
        return

    # ---- weights
    pubtypes = {}
    for m in range(1, nwidth + 1):
        for u, _ in data['rows'][m - 1]:
            pubtypes[u] = pub.types(u)

    def run(ar):
        # round 0: even and odd ordinary products, by my own parity DP
        prev = {}
        for m in range(1, nwidth + 1):
            cnt = {0: 1, 1: 0}
            for _ in range(m):
                cnt = {0: cnt[0] * len(EVEN1) + cnt[1] * len(ODD1),
                       1: cnt[1] * len(EVEN1) + cnt[0] * len(ODD1)}
            g = ar.power5(m)
            prev[m] = {'P': cnt[0] * g, 'Q': cnt[1] * g}
        r = 0
        for ti, (reps, _) in enumerate(tables):
            for _ in range(reps):
                r += 1
                cur = {}
                for m in range(1, nwidth + 1):
                    ws = [tr.weights(prev, ar) for tr in built[ti][m - 1]]
                    P = Q = 0
                    for u, lab in data['rows'][m - 1]:
                        priv = ar.one
                        for f, c in zip(ws, lab):
                            priv = ar.mul(priv, ar.one if c == '*' else f(c))
                        for (g, s), c in pubtypes[u].items():
                            pw = c * ar.power5(g)
                            if 0 in s:
                                P += ar.mul(pw, priv)
                            else:
                                Q += ar.mul(pw, priv)
                    cur[m] = {'P': P, 'Q': Q}
                prev = cur
        ws = [tr.weights(prev, ar) for tr in final]
        per = {}
        for s in words:
            v = ar.one
            for f, c in zip(ws, s):
                v = ar.mul(v, f(c))
            per[s] = v
        return r, per
    lo = Arith(num, den, up=False); hi = Arith(num, den, up=True)
    r, per = run(lo)
    _, perh = run(hi)
    need(r == want_rounds, 'rounds run')
    tot = sum(per.values()); toth = sum(perh.values())
    S = lo.S
    for s in words:
        say('weight %s  lower %.15f  upper %.15f' % (s, per[s] / S, perh[s] / S))
    exc = tot - S
    from fractions import Fraction
    from decimal import Decimal, getcontext
    getcontext().prec = 40
    lo_dec = Decimal(tot) / Decimal(S)
    say('total lower bound = %s (40 digits, of exact %d / 2^330)' % (lo_dec, tot))
    say('total lower bound - 1 = %.6e' % (exc / S))
    say('total upper bound - 1 = %.6e' % ((toth - S) / S))
    try:
        import psutil, os
        say('peak working set %.0f MB' % (psutil.Process(os.getpid()).memory_info().peak_wset / 1e6))
    except Exception:
        pass
    say('runtime %.1f s' % (time.time() - t0))
    need(tot > S, 'weight sum does not exceed 1')
    say('PASS weight: directed-down sum exceeds 1 at t = %d/%d' % (num, den))

if __name__ == '__main__':
    logname = sys.argv[sys.argv.index('--log') + 1] if '--log' in sys.argv else 'run.log'
    try:
        main()
    finally:
        with open(logname, 'w') as f:
            f.write('\n'.join(LOG) + '\n')
