"""Second implementation of chain verification and writing, independent of PowerShell.
verify: python3 ref_chain.py verify <chain.jsonl> <expected head>   -> prints OK <count> <head> or FAIL <reason>; exit 0/1
write:  python3 ref_chain.py write <chain.jsonl> <n>                -> writes n events; prints the head"""
import sys, json, hashlib
from ref_canon import canon, parse, check, Reject
def canon_keep(text):
    v = parse(text); check(v)
    return json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False)
def verify(path, head):
    prev, n = '', 0
    for raw in open(path, 'rb').read().decode('utf-8').split('\n'):
        if raw == '': continue
        n += 1
        try:
            if canon_keep(raw) != raw: return 'entry %d is not in canonical form' % n
            o = json.loads(raw)
            if o['seq'] != n: return 'entry %d has seq %s' % (n, o['seq'])
            if o['prev'] != prev: return 'entry %d does not link' % n
            if hashlib.sha256(canon(raw)).hexdigest() != o['hash']: return 'entry %d hash does not recompute' % n
            prev = o['hash']
        except Reject as e: return 'entry %d rejected: %s' % (n, e)
    if not head: return 'no expected head'
    if prev != head: return 'head does not equal the expected head'
    return ('OK', n, prev)
if __name__ == '__main__':
    if sys.argv[1] == 'verify':
        r = verify(sys.argv[2], sys.argv[3])
        if isinstance(r, tuple): print(*r); sys.exit(0)
        print('FAIL', r); sys.exit(1)
    if sys.argv[1] == 'write':
        prev = ''
        with open(sys.argv[2], 'wb') as f:
            for i in range(1, int(sys.argv[3]) + 1):
                e = {'id': 'p%d' % i, 'type': 'note', 'typeVersion': 1, 'actor': 'python', 'model': 'none', 'provider': 'none', 'time': '2026-12-13T00:00:00Z',
                     'source': 'ztr/ref', 'specversion': '1.0', 'seq': i, 'prev': prev, 'subject': 's%d' % i, 'payload': {'n': i, 'text': 'café — line\n2'}}
                e['hash'] = hashlib.sha256(canon(json.dumps(e))).hexdigest(); prev = e['hash']
                f.write((canon_keep(json.dumps(e, ensure_ascii=False)) + '\n').encode('utf-8'))
        print(prev)
