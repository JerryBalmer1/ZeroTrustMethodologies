"""Reference canonicalizer for the ztr contract, v1.1. Frozen subset of RFC 8785.
Usage: python3 ref_canon.py  -> writes vectors/canon-vectors.json and prints mutant results."""
import json, hashlib, unicodedata, re, sys
KEY = re.compile(r'^[A-Za-z][A-Za-z0-9]*$'); MAXI = 9007199254740991
class Reject(Exception): pass
def _pairs(p):
    d = {}
    for k, v in p:
        if k in d: raise Reject('duplicate key ' + k)
        d[k] = v
    return d
def _int(s):
    if s == '-0': raise Reject('negative zero')
    i = int(s)
    if abs(i) > MAXI: raise Reject('integer out of range')
    return i
def _no(s): raise Reject('float or non-finite number')
def parse(text):
    try: return json.loads(text, object_pairs_hook=_pairs, parse_int=_int, parse_float=_no, parse_constant=_no)
    except Reject: raise
    except Exception as e: raise Reject('not JSON: ' + str(e)[:40])
def check(v):
    if v is None: raise Reject('null')
    if isinstance(v, bool) or isinstance(v, int): return
    if isinstance(v, str):
        if any(0xD800 <= ord(c) <= 0xDFFF for c in v): raise Reject('lone surrogate')
        if unicodedata.normalize('NFC', v) != v: raise Reject('string not NFC')
        return
    if isinstance(v, list):
        for x in v: check(x)
        return
    if isinstance(v, dict):
        for k, x in v.items():
            if not KEY.match(k): raise Reject('bad key ' + repr(k))
            check(x)
        return
    raise Reject('type')
def canon(text):
    v = parse(text)
    if not isinstance(v, dict): raise Reject('top level must be an object')
    v = {k: x for k, x in v.items() if k != 'hash'}
    check(v)
    return json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
def sha(text): return hashlib.sha256(canon(text)).hexdigest()
VALID = [
 ('nested objects sorted at every level', '{"b":{"z":1,"a":2},"a":"x"}'),
 ('same, keys reversed', '{"a":"x","b":{"a":2,"z":1}}'),
 ('arrays keep their order', '{"a":[3,1,2]}'),
 ('array order differs, so hash differs', '{"a":[1,2,3]}'),
 ('hash field ignored when present', '{"a":1,"hash":"ffff"}'),
 ('hash field absent', '{"a":1}'),
 ('non-ASCII value in NFC, kept as UTF-8', '{"a":"café — Tucson"}'),
 ('control characters escaped', '{"a":"line1\\nline2\\ttab\\u0001"}'),
 ('quote and backslash escaped', '{"a":"say \\"hi\\" \\\\ path"}'),
 ('largest safe integer', '{"a":9007199254740991}'),
 ('negative integer', '{"a":-42}'),
 ('booleans', '{"a":true,"b":false}'),
 ('empty object and array', '{"a":{},"b":[]}'),
 ('insignificant whitespace in input', '{ "a" : 1 ,\n "b" : [ 1 , 2 ] }'),
 ('same without whitespace', '{"a":1,"b":[1,2]}'),
 ('upper before lower in key order', '{"b":1,"B":2,"a":3,"A":4}'),
 ('astral character', '{"a":"\U0001F512"}'),
]
INVALID = [
 ('float', '{"a":1.5}'), ('exponent', '{"a":1e3}'), ('null', '{"a":null}'), ('negative zero', '{"a":-0}'),
 ('integer past 2^53-1', '{"a":9007199254740992}'), ('string in NFD', '{"a":"café"}'),
 ('key with underscore', '{"a_b":1}'), ('key starting with digit', '{"1a":1}'), ('non-ASCII key', '{"café":1}'),
 ('duplicate key', '{"a":1,"a":2}'), ('lone surrogate', '{"a":"\\ud800"}'), ('top level array', '[1,2]'),
 ('nested null', '{"a":[1,null]}'), ('nested float', '{"a":{"b":0.1}}'), ('not JSON', '{"a":}'),
]
if __name__ == '__main__':
    out = {'rule': 'ztr canonical form v1.1: RFC 8785 restricted (see CANON-001). hash = SHA-256 of canonical bytes, lowercase hex.', 'valid': [], 'invalid': []}
    for n, t in VALID: out['valid'].append({'name': n, 'input': t, 'canonical': canon(t).decode('utf-8'), 'sha256': sha(t)})
    for n, t in INVALID:
        try: canon(t); raise SystemExit('should reject: ' + n)
        except Reject as e: out['invalid'].append({'name': n, 'input': t, 'reason': str(e)})
    json.dump(out, open('vectors/canon-vectors.json', 'w', newline='\n', encoding='utf-8'), indent=1, ensure_ascii=True)
    v = {x['name']: x for x in out['valid']}
    assert v['nested objects sorted at every level']['sha256'] == v['same, keys reversed']['sha256']
    assert v['arrays keep their order']['sha256'] != v['array order differs, so hash differs']['sha256']
    assert v['hash field ignored when present']['sha256'] == v['hash field absent']['sha256']
    assert v['insignificant whitespace in input']['sha256'] == v['same without whitespace']['sha256']
    # Mutants: plausible-looking wrong implementations. Each must be caught by at least one vector.
    def run(fn):
        killed = []
        for x in out['valid']:
            try:
                if hashlib.sha256(fn(x['input'])).hexdigest() != x['sha256']: killed.append(x['name'])
            except Exception: killed.append(x['name'])
        for x in out['invalid']:
            try: fn(x['input']); killed.append('accepts: ' + x['name'])
            except Exception: pass
        return killed
    lo = lambda t: json.loads(t)
    drop = lambda v: {k: x for k, x in v.items() if k != 'hash'}
    M = {
     'M1 does not sort keys': lambda t: json.dumps(drop(lo(t)), separators=(',', ':'), ensure_ascii=False).encode(),
     'M2 escapes non-ASCII': lambda t: (check(drop(parse(t))), json.dumps(drop(parse(t)), sort_keys=True, separators=(',', ':')).encode())[1],
     'M3 keeps the hash field': lambda t: (check(parse(t)), json.dumps(parse(t), sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode())[1],
     'M4 lenient parser (floats, null, duplicates)': lambda t: json.dumps(drop(lo(t)), sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode(),
     'M5 normalizes NFD instead of rejecting': lambda t: canon(unicodedata.normalize('NFC', t)),
     'M6 default separators': lambda t: (check(drop(parse(t))), json.dumps(drop(parse(t)), sort_keys=True, ensure_ascii=False).encode())[1],
     'M7 sorts arrays too': lambda t: json.dumps(json.loads(json.dumps(drop(parse(t))), object_hook=lambda d: {k: (sorted(x) if isinstance(x, list) and all(isinstance(i, int) for i in x) else x) for k, x in d.items()}), sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode(),
     'M8 case-insensitive key sort': lambda t: (lambda v: ('{' + ','.join(json.dumps(k) + ':' + json.dumps(v[k], sort_keys=True, separators=(',', ':'), ensure_ascii=False) for k in sorted(v, key=str.lower)) + '}').encode())(drop(parse(t))),
    }
    res = {}
    for name, fn in M.items():
        k = run(fn); res[name] = k; print(f"{name:46} killed by {len(k):2} vector(s): {k[0] if k else 'SURVIVED'}")
    json.dump(res, open('vectors/mutant-results.json', 'w', newline='\n', encoding='utf-8'), indent=1)
    assert all(res.values()), 'a mutant survived'
    print(len(out['valid']), 'valid,', len(out['invalid']), 'invalid vectors; all', len(M), 'mutants killed')
