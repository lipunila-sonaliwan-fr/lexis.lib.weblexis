# CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
# Regénère entites.prg (table des entités HTML5 et noms HTML 4) : python3 outils/gen_entites.py
import html.entities, os
src = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lignes = ['&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026',
          '&& weblexis : entités HTML (fichier généré par outils/gen_entites.py à partir de html.entities)',
          '',
          'fonction BS_ENTITES()',
          '  && nom (avec ou sans « ; ») → texte',
          '  si WLX.entites <> nul',
          '    retourner WLX.entites',
          '  finsi',
          '  locale t = {}',
          '  locale d = { ;']
items = []
for k, v in sorted(html.entities.html5.items()):
    codes = ", ".join(str(ord(c)) for c in v)
    items.append('"%s", {%s}' % (k, codes))
# 8 entrées par ligne
for i in range(0, len(items), 8):
    lignes.append('    ' + ", ".join(items[i:i+8]) + (", ;" if i + 8 < len(items) else ""))
lignes += ['  }',
           '  pour i = 1 a #d pas 2',
           '    locale cs = d[i + 1]',
           '    si #cs = 2',
           '      t[d[i]] = car(cs[1], cs[2])',
           '    sinon',
           '      t[d[i]] = car(cs[1])',
           '    finsi',
           '  suivant',
           '  WLX.entites = t',
           'retourner t',
           '',
           'fonction BS_NOMS_HTML4()',
           '  && code → nom, pour le formateur « html » (html.entities.codepoint2name)',
           '  si WLX.noms4 <> nul',
           '    retourner WLX.noms4',
           '  finsi',
           '  locale t = {}',
           '  locale d = { ;']
it = ['%d, "%s"' % (k, v) for k, v in sorted(html.entities.codepoint2name.items())]
for i in range(0, len(it), 10):
    lignes.append('    ' + ", ".join(it[i:i+10]) + (", ;" if i + 10 < len(it) else ""))
lignes += ['  }',
           '  pour i = 1 a #d pas 2',
           '    t[d[i]] = d[i + 1]',
           '  suivant',
           '  WLX.noms4 = t',
           'retourner t', '']
open(os.path.join(src, 'entites.prg'), 'w').write("\n".join(lignes))
print(len(items), "entités")
