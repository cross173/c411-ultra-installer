"""Render this project's beginner guide as a standalone HTML page (stdlib only)."""
from html import escape
from pathlib import Path
import base64
import mimetypes
import re

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'docs/TUTORIEL-ULTRA.md'

def image_src(path):
    if path.startswith('images/'):
        data = (ROOT/'docs'/path).read_bytes()
        mime = mimetypes.guess_type(path)[0] or 'application/octet-stream'
        return 'data:'+mime+';base64,'+base64.b64encode(data).decode()
    return escape(path, quote=True)

def inline(text):
    text = escape(text, quote=False)
    tokens = []
    def hold(value):
        tokens.append(value)
        return f'\x00{len(tokens)-1}\x00'
    text = re.sub(r'`([^`]+)`', lambda m: hold('<code>'+m[1]+'</code>'), text)
    text = re.sub(r'!\[([^]]*)\]\(([^)]+)\)', lambda m: hold(f'<img src="{image_src(m[2])}" alt="{escape(m[1], quote=True)}" loading="lazy">'), text)
    text = re.sub(r'\[([^]]+)\]\(([^)]+)\)', lambda m: hold(f'<a href="{escape(m[2], quote=True)}">{m[1]}</a>'), text)
    text = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', text)
    text = re.sub(r'(?<!\*)\*([^*]+)\*(?!\*)', r'<em>\1</em>', text)
    return re.sub(r'\x00(\d+)\x00', lambda m: tokens[int(m[1])], text)

def slug(text):
    return re.sub(r'[^\w\s-]', '', text.lower()).strip().replace(' ', '-')

def render(source):
    lines = source.splitlines()
    output, nav = [], []
    i = 0
    while i < len(lines):
        line = lines[i]
        if not line.strip(): i += 1; continue
        if line.startswith('```'):
            language = line[3:]
            block = []
            i += 1
            while i < len(lines) and not lines[i].startswith('```'):
                block.append(lines[i]); i += 1
            button = '<button type="button" class="copy">Copier</button>' if language == 'sh' else ''
            output.append('<div class="codebox">'+button+'<pre><code>'+escape('\n'.join(block))+'</code></pre></div>')
            i += 1; continue
        if line.startswith('#'):
            m = re.match(r'^(#{1,6}) (.+)$', line)
            if m:
                level, title = len(m[1]), m[2]
                anchor = slug(title)
                output.append(f'<h{level} id="{anchor}">{inline(title)}</h{level}>')
                if level == 2 and re.match(r'\d+\.', title): nav.append((anchor, title))
                i += 1; continue
        if line == '---': output.append('<hr>'); i += 1; continue
        if line.startswith('>'):
            block = []
            while i < len(lines) and lines[i].startswith('>'):
                block.append(lines[i][1:].strip()); i += 1
            kind = 'NOTE'
            if block and block[0].startswith('[!'): kind = block.pop(0)[2:-1]
            label = {'IMPORTANT':'Avant de commencer','WARNING':'Arrêtez-vous ici si…','CAUTION':'À garder privé','NOTE':'À savoir'}.get(kind,'À savoir')
            output.append(f'<aside class="callout {kind.lower()}"><strong>{label}</strong><p>{inline(" ".join(block))}</p></aside>')
            continue
        if line.startswith('|'):
            rows=[]
            while i < len(lines) and lines[i].startswith('|'):
                cells=lines[i].strip('|').split('|')
                if not all(re.fullmatch(r'\s*:?-+:?\s*', c) for c in cells): rows.append(cells)
                i+=1
            output.append('<div class="tablewrap"><table>')
            for n,row in enumerate(rows):
                tag='th' if n == 0 else 'td'
                output.append('<tr>'+''.join(f'<{tag}>{inline(c.strip())}</{tag}>' for c in row)+'</tr>')
            output.append('</table></div>'); continue
        if re.match(r'^(\d+\.|-) ',line):
            ordered = line[0].isdigit(); tag = 'ol' if ordered else 'ul'
            output.append(f'<{tag}>')
            while i < len(lines) and re.match(r'^(\d+\.|-) ',lines[i]):
                item = re.sub(r'^(\d+\.|-) ', '', lines[i]); i += 1
                while i < len(lines) and lines[i].startswith('   '): item += ' '+lines[i].strip(); i += 1
                output.append('<li>'+inline(item)+'</li>')
            output.append(f'</{tag}>'); continue
        paragraph=[line]; i+=1
        while i<len(lines) and lines[i].strip() and not re.match(r'^(#|>|```|\||---|\d+\. |\- )',lines[i]):
            paragraph.append(lines[i]); i+=1
        body=inline(' '.join(paragraph))
        output.append(('<figure>'+body+'</figure>') if body.startswith('<img ') else '<p>'+body+'</p>')
    return '\n'.join(output), nav

html, nav = render(SOURCE.read_text())
style = '''
:root{--ink:#142a40;--muted:#526579;--green:#08795f;--line:#dce5e9;--paper:#fff;--bg:#f3f7f7}
*{box-sizing:border-box}html{scroll-behavior:smooth;scroll-padding-top:28px}body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.75 system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}
a{color:var(--green);text-underline-offset:3px}header{background:#122b3c;color:white;padding:38px max(24px,calc((100vw - 1180px)/2));border-bottom:5px solid #6ee0b4}header strong{font-size:22px}header p{margin:8px 0;color:#cfdfeb;font-size:15px}.layout{display:grid;grid-template-columns:240px minmax(0,860px);max-width:1180px;margin:40px auto;gap:36px;padding:0 20px}nav{position:sticky;top:24px;align-self:start;font-size:14px}nav a{display:block;padding:8px 12px;border-left:2px solid var(--line);text-decoration:none;color:var(--muted)}nav a:hover{background:#e1efe9;color:var(--green)}nav strong{display:block;padding:0 12px 14px}main{background:white;border:1px solid var(--line);border-radius:18px;padding:36px 44px;min-width:0}h1{font-size:clamp(29px,3vw,43px);line-height:1.2;letter-spacing:-1px;margin:6px 0 26px}h2{font-size:28px;line-height:1.3;margin:58px 0 22px;padding-top:18px;border-top:2px solid var(--line)}h3{font-size:21px;margin-top:32px}p{margin:16px 0}li{padding:4px 0}strong{font-weight:700}code{font:0.88em/1.5 ui-monospace,SFMono-Regular,Consolas,monospace;background:#edf3f5;padding:3px 6px;border-radius:5px;overflow-wrap:anywhere}pre{margin:0;white-space:pre-wrap;overflow-wrap:anywhere;padding:24px;font-size:14px}pre code{background:none;color:#edf6ff;padding:0;line-height:1.7}.codebox{position:relative;background:#142538;border-radius:12px;margin:22px 0;overflow:hidden}.codebox:has(button) pre{padding-top:58px}.copy{position:absolute;right:12px;top:12px;border:1px solid #4e6982;background:#233d55;color:#fff;border-radius:6px;padding:6px 14px;cursor:pointer}.copy:hover{background:#315470}.callout{padding:18px 22px;margin:26px 0;border-left:5px solid #e4a92a;border-radius:8px;background:#fff6de}.callout p{margin:8px 0 0}.callout.caution{border-color:#c45f50;background:#fff0ec}.callout.important{border-color:#08795f;background:#e9f6ef}figure{margin:26px 0}img{display:block;max-width:100%;height:auto;border-radius:10px;border:1px solid var(--line)}figure+p:has(em){color:var(--muted);font-size:14px}.tablewrap{overflow-x:auto;margin:24px 0}table{border-collapse:collapse;width:100%;font-size:15px}th,td{text-align:left;padding:13px 15px;border:1px solid var(--line);vertical-align:top}th{background:#edf5f1}tr:nth-child(even){background:#f8fafb}hr{border:0;border-top:1px solid var(--line);margin:36px 0}footer{text-align:center;font-size:13px;color:var(--muted);padding:0 20px 40px}.print{float:right;color:#fff;border:1px solid #60798b;background:transparent;padding:8px 14px;border-radius:7px;cursor:pointer}.copy:focus-visible,a:focus-visible,button:focus-visible{outline:3px solid #e8af30;outline-offset:4px}
@media(max-width:900px){.layout{display:block;margin:18px auto}nav{position:static;margin-bottom:22px;display:flex;flex-wrap:wrap;gap:4px}nav strong{width:100%}nav a{padding:5px 8px}main{padding:26px 20px}h2{font-size:25px}header{padding:28px 22px}.print{float:none;margin-bottom:16px;display:block}}
@media print{body{background:white;font-size:11pt}header{background:white;color:black;padding:0;border:0}header p{color:#444}.layout{display:block;max-width:none;margin:0;padding:0}nav,.copy,.print,footer{display:none}main{border:0;padding:0}h2{break-after:avoid}figure,.codebox,.callout,tr{break-inside:avoid}.codebox{background:#f1f3f5}pre code{color:#10283d}a{color:inherit}.codebox:has(button) pre{padding-top:24px}}
'''
script = '''document.querySelectorAll('.copy').forEach(button=>button.addEventListener('click',async()=>{const code=button.parentElement.querySelector('code');try{await navigator.clipboard.writeText(code.textContent);button.textContent='Copié !';}catch(error){const range=document.createRange();range.selectNodeContents(code);const selection=window.getSelection();selection.removeAllRanges();selection.addRange(range);button.textContent='Texte sélectionné';}setTimeout(()=>button.textContent='Copier',2500);}));'''
page = f'''<!doctype html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="description" content="Installer C411 sur Ultra pas à pas : Mac, Windows, connexion SSH, captures et dépannage."><title>Installer C411 sur Ultra — guide débutant</title><style>{style}</style></head><body><header><button class="print" onclick="window.print()">Imprimer / PDF</button><strong>C411 × Ultra · Guide débutant</strong><p>De la première connexion au serveur qui fonctionne sans terminal ouvert.</p></header><div class="layout"><nav aria-label="Étapes du guide"><strong>Votre parcours</strong>{''.join(f'<a href="#{a}">{escape(t)}</a>' for a,t in nav)}</nav><main>{html}</main></div><footer>Projet communautaire expérimental · Serveur : dernière version officielle (latest) · Aucun lien officiel avec Ultra.cc ou C411.<br><a href="https://github.com/cross173/c411-ultra-installer">Code source et tutoriel Markdown</a></footer><script>{script}</script></body></html>'''
(ROOT/'docs/index.html').write_text(page)
print('HTML généré : docs/index.html')
