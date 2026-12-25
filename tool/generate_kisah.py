"""Turns the owner's "Kisah Nabi dan Rasul" PDF into one asset per prophet.

Usage: python tool/generate_kisah.py <the pdf>
Needs pdftotext. The text is kept as written. The PDF's Arabic comes out
scrambled, so each passage is replaced by the same words of the bundled Quran.
"""
import json, pathlib, re, subprocess, sys, unicodedata
from difflib import SequenceMatcher

pdf = sys.argv[1]
text = subprocess.run(['pdftotext', '-enc', 'UTF-8', '-layout', pdf, '-'],
                      capture_output=True, check=True).stdout.decode('utf-8')
lines = text.replace('\r', '').split('\n')

# The ayah of each Arabic passage, in the order they appear.
REFS = ['7:23', '19:56 19:57', '71:10 71:11 71:12', '29:14', '11:38', '11:47', '11:44',
        '41:15', '11:52', '11:51', '46:24', '7:73', '11:65', '7:79', '21:69',
        '37:102', '2:127', '12:86', '12:87', '21:83', '21:87', '3:38']
WHOLE = {'19:56 19:57', '71:10 71:11 71:12'}

arabic = re.compile('[\u0600-\u06ff]')

def skeleton(s):
    s = unicodedata.normalize('NFKC', s)
    s = ''.join(c for c in s if '\u0621' <= c <= '\u064a' or c == '\u0671')
    return re.sub('[اأإآٱءؤئىيو\u0640]', '', s)

def quran_words(refs, scrambled):
    words = []
    for ref in refs.split():
        surah, ayah = map(int, ref.split(':'))
        rows = json.load(open(f'assets/quran/{surah}.json', encoding='utf-8'))
        words += rows[ayah - 1][0].split()
    if refs in WHOLE:
        return ' '.join(words)
    key = skeleton(scrambled)
    score, _, i, j = max(
        (SequenceMatcher(None, key, skeleton(''.join(words[i:j]))).ratio(), i - j, i, j)
        for i in range(len(words)) for j in range(i + 1, len(words) + 1))
    assert score > 0.85, (refs, score)
    return ' '.join(words[i:j])

heading = re.compile(r'^\s*\d+\.\s*NABI\s')
starts = [i for i, l in enumerate(lines) if heading.match(l)]
assert len(starts) == 25, len(starts)

# Gather the Arabic passages (lines at most two apart belong together).
groups = []
for i, l in enumerate(lines):
    if arabic.search(l):
        if groups and i - groups[-1][-1] <= 2:
            groups[-1].append(i)
        else:
            groups.append([i])
assert len(groups) == len(REFS), len(groups)
passages = {g[0]: quran_words(REFS[n], ''.join(lines[i] for i in g)) for n, g in enumerate(groups)}
skip = {i for g in groups for i in range(g[0], g[-1] + 1) if i != g[0]}

NAMES = ['Adam', 'Idris', 'Nuh', 'Hud', 'Saleh', 'Ibrahim', 'Luth', 'Ismail', 'Ishaq',
         "Ya'qub", 'Yusuf', 'Ayyub', "Syu'aib", 'Musa', 'Harun', 'Dzulkifli', 'Daud',
         'Sulaiman', 'Ilyas', 'Ilyasa', 'Yunus', 'Zakaria', 'Yahya', 'Isa', 'Muhammad']

def blocks(a, b):
    out, kind, buf, last = [], None, [], ''
    lessons = False  # inside the closing Hikmah part

    def flush():
        nonlocal kind, buf
        if buf:
            joined = ' '.join(buf)
            # A word broken at the end of a line: "kebun- kebun".
            out.append([kind, re.sub(r'(?<=\w)- (?=\w)', '-', joined)])
        kind, buf = None, []

    for i in range(a + 1, b):
        if i in skip:
            continue
        if i in passages:
            flush()
            out.append(['ar', passages[i]])
            last = '.'
            continue
        line = re.sub(r'[\u200b-\u200f\u202a-\u202e]', '', lines[i]).replace('\f', '')
        s = ' '.join(line.split())
        if not s:
            # A blank line ends a block, unless a page break cut a sentence.
            if buf and (buf[-1].endswith(('.', ':', '!', '?', '”', '"')) or kind == 'h'):
                flush()
            continue
        numbered = re.match(r'^\d+\.\s+(.*)', s)
        title = (numbered and len(s) < 80
                 and (not s.endswith(('.', ':', ';', ',')) or s.endswith(('A.S.', 'a.s.')))
                 and '. ' not in numbered[1])
        if title and not lessons or re.match(r'^(Hikmah( dan Pelajaran)?( yang| dari|$)|Sumber$)', s) and len(s) < 80 and (not s.endswith('.') or s.endswith('A.S.')):
            flush()
            out.append(['h', s])
            lessons = lessons or 'Hikmah' in s
            last = s
            continue
        if s.startswith('●'):
            flush()
            kind, buf = 'li', [s.lstrip('● ').strip()]
        elif numbered:
            flush()
            kind, buf = 'p', [s]
        elif s.startswith(('Artinya', 'Latin:', 'Sumber:')) or (len(last) < 68 and last.endswith(('.', ':', '”', '.”'))):
            flush()
            kind, buf = 'p', [s]
        elif buf:
            buf.append(s)
        else:
            kind, buf = 'p', [s]
        last = s
    flush()
    return out

folder = pathlib.Path('assets/kisah')
folder.mkdir(parents=True, exist_ok=True)
index = []
for n, (a, b) in enumerate(zip(starts, starts[1:] + [len(lines)]), 1):
    story = blocks(a, b)
    (folder / f'{n}.json').write_text(json.dumps(story, ensure_ascii=False), encoding='utf-8')
    index.append(NAMES[n - 1])
    # Nothing written may be lost.
    want = ''.join(c for i in range(a + 1, b) for c in lines[i] if c.isalnum() and ord(c) < 0x600)
    got = ''.join(c for k, t in story if k != 'ar' for c in t if c.isalnum() and ord(c) < 0x600)
    assert want == got, (NAMES[n - 1], len(want), len(got))

def quote(s):
    return f'"{s}"' if "'" in s else f"'{s}'"

data = pathlib.Path('lib/features/prophet_stories/data/prophet_index.dart')
data.parent.mkdir(parents=True, exist_ok=True)
data.write_text('// Generated by tool/generate_kisah.py. Do not edit by hand.\n\n'
                '/// The prophets in order; story n is assets/kisah/n.json.\n'
                'const prophetNames = [\n'
                + ''.join(f'  {quote(name)},\n' for name in index) + '];\n', encoding='utf-8')
print(len(index), 'stories')
