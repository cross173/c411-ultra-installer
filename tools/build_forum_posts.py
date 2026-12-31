"""Export portable Markdown posts with immutable, public PNG image URLs."""
import argparse
from pathlib import Path
import posixpath
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]
REPO = 'https://github.com/cross173/c411-ultra-installer'
RAW = 'https://raw.githubusercontent.com/cross173/c411-ultra-installer'

def export(text, asset_ref):
    text = re.sub(r'### Le parcours\n.*?(?=\*\*À propos des images)', '', text, flags=re.S)
    text = text.replace('Sur cette page GitHub, survolez un bloc de commande et utilisez son bouton de\ncopie, ou sélectionnez la commande entière.', 'Sélectionnez le contenu du bloc de commande pour le copier, ou utilisez\nle bouton de copie si votre forum en propose un.')
    for kind, label in [('IMPORTANT','Important'),('WARNING','Attention'),('CAUTION','Code privé'),('NOTE','À savoir')]:
        text = text.replace(f'> [!{kind}]', f'> **{label}**')
    def replace_link(match):
        label, target = match[1], match[2]
        if target.startswith(('https://','http://','#')):
            return match[0]
        path = posixpath.normpath('docs/' + target)
        if target.startswith('images/'):
            if not target.lower().endswith('.png'):
                raise ValueError('Forum images must be PNG: '+target)
            url = f'{RAW}/{asset_ref}/{path}'
        else:
            url = f'{REPO}/blob/main/{path}'
        return f'[{label}]({url})'
    return re.sub(r'\[([^\]]*)\]\(([^)]+)\)', replace_link, text)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--asset-ref', required=True, help='Public GitHub commit containing the PNG images')
    args=parser.parse_args()
    if not re.fullmatch(r'[0-9a-f]{40}', args.asset_ref):
        parser.error('Use the full immutable 40-character commit SHA')
    destination=ROOT/'forum';destination.mkdir(exist_ok=True)
    for source, target in [('TUTORIEL-ULTRA.md','01-tutoriel-ultra.md'),('CORRECTIF-PORTS.md','02-correctif-ports.md')]:
        text=export((ROOT/'docs'/source).read_text(), args.asset_ref)
        (destination/target).write_text(text)
        print(target)
    archive = destination/'kit-forum.zip'
    files = [(destination/'01-tutoriel-ultra.md', '01-tutoriel-ultra.md'),
             (destination/'02-correctif-ports.md', '02-correctif-ports.md'),
             (destination/'README.md', 'README.md'),
             (ROOT/'docs/images/SOURCES.md', 'docs/images/SOURCES.md')]
    files += [(path, 'docs/images/'+path.name) for path in sorted((ROOT/'docs/images').glob('*.png'))]
    with zipfile.ZipFile(archive, 'w', compression=zipfile.ZIP_DEFLATED) as bundle:
        for path, name in files:
            info = zipfile.ZipInfo('c411-forum/'+name, date_time=(1980,1,1,0,0,0))
            info.compress_type = zipfile.ZIP_DEFLATED
            bundle.writestr(info, path.read_bytes())
    print('kit-forum.zip')

if __name__ == '__main__': main()
