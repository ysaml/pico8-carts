"""Approximate PICO-8 token counter.
PICO-8 token rules (0.2.x):
- Keywords, identifiers, numbers, strings: 1 token each
- Operators (+,-,*,/,%,^,#,==,~=,!=,<=,>=,<,>,+=,-=,*=,/=,%=,^=,&,|,~,<<,>>,..,...): 1 token each
- Comma, semicolon: 1 token each
- Paired brackets () {} []: 1 token per pair (0.5 each)
- . and : for member access: FREE (0 tokens)
- end, else, elseif: 0.5 tokens each (they close blocks cheaply)
- Comments: 0 tokens
- ? (print shorthand): 1 token
"""
import re, sys, os, glob

KEYWORDS = {'function','if','then','for','while','do','in','return','local',
            'not','and','or','true','false','nil','repeat','until','break','goto'}
HALF_KW = {'end','else','elseif'}

def tokenize(code):
    tokens = 0
    i = 0
    n = len(code)
    while i < n:
        c = code[i]
        # whitespace
        if c in ' \t\r\n':
            i += 1
            continue
        # comments
        if i+1 < n and c == '-' and code[i+1] == '-':
            if i+3 < n and code[i+2] == '[' and code[i+3] == '[':
                end = code.find(']]', i+4)
                i = end + 2 if end != -1 else n
            else:
                end = code.find('\n', i)
                i = end if end != -1 else n
            continue
        # multiline strings [[...]]
        if c == '[' and i+1 < n and code[i+1] == '[':
            end = code.find(']]', i+2)
            tokens += 1
            i = end + 2 if end != -1 else n
            continue
        # strings
        if c in '"\'':
            j = i + 1
            while j < n and code[j] != c:
                if code[j] == '\\': j += 1
                j += 1
            tokens += 1
            i = j + 1
            continue
        # numbers: 0x, 0b, or decimal
        if c.isdigit() or (c == '.' and i+1 < n and code[i+1].isdigit()):
            j = i
            if j+1 < n and code[j] == '0' and code[j+1] in 'xXbB':
                j += 2
                while j < n and code[j] in '0123456789abcdefABCDEF_.':
                    j += 1
            else:
                while j < n and (code[j].isdigit() or code[j] == '.'):
                    j += 1
            tokens += 1
            i = j
            continue
        # identifiers / keywords
        if c.isalpha() or c == '_':
            j = i
            while j < n and (code[j].isalnum() or code[j] == '_'):
                j += 1
            word = code[i:j]
            if word in HALF_KW:
                tokens += 0.5
            elif word in KEYWORDS:
                tokens += 1
            else:
                tokens += 1  # identifier
            i = j
            continue
        # brackets (0.5 each, 1 per pair)
        if c in '(){}[]':
            tokens += 0.5
            i += 1
            continue
        # member access . (free) -- but not .. or ...
        if c == '.':
            if i+1 < n and code[i+1] == '.':
                # .. or ...
                if i+2 < n and code[i+2] == '.':
                    tokens += 1
                    i += 3
                else:
                    tokens += 1
                    i += 2
                continue
            else:
                # free member access
                i += 1
                continue
        # method colon (free)
        if c == ':':
            i += 1
            continue
        # compound operators (2-char)
        if i+1 < n:
            two = code[i:i+2]
            if two in ('==','~=','!=','<=','>=','+=','-=','*=','/=','%=','^=','<<','>>'):
                tokens += 1
                i += 2
                continue
        # single-char operators + punctuation
        if c in '+-*/%^#<>=~&|,;?':
            tokens += 1
            i += 1
            continue
        # PICO-8 special chars (unicode glyphs like ˇ etc.)
        # count as 1 operator
        if ord(c) > 127:
            tokens += 1
            i += 1
            continue
        # anything else, skip
        i += 1
    return tokens

# Find all code files
code_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "code")
files = sorted(glob.glob(os.path.join(code_dir, "*.lua")))

total = 0
for f in files:
    with open(f, encoding='utf-8') as fh:
        code = fh.read()
    t = tokenize(code)
    name = os.path.basename(f)
    print(f"  {name:30s} {t:7.1f} tokens")
    total += t

print(f"\n  {'TOTAL':30s} {total:7.1f} tokens")
print(f"  {'Limit':30s} {8192:7d} tokens")
print(f"  {'Over/Under':30s} {total-8192:+7.1f}")
