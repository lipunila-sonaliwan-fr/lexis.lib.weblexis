&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : module « re » (objets Pattern et Match), pour find_all(re_compile(...)) et le texte

fonction RE_COMPILE(motif, drapeaux)
  && re.compile(motif, drapeaux) ; drapeaux : "i", "m", "s" (ou nombres re.I = 2, re.M = 8, re.S = 16)
  si WLX_EST(motif, "regex")
    retourner motif
  finsi
  locale prog = WRX_COMPILER(motif, drapeaux)
retourner WLX_OBJ("regex", {_PROG = prog, _MOTIF = motif})

fonction WLX_PROG(motif, drapeaux)
  si WLX_EST(motif, "regex")
    retourner lirebrut(motif, "_PROG")
  finsi
retourner WRX_COMPILER(motif, drapeaux)

fonction WLX_MATCH(prog, cs, m, s, pos)
retourner WLX_OBJ("match", {_PROG = prog, _CS = cs, _M = m, _S = s, _POS = pos ou 0})

fonction RE_SEARCH(motif, s, drapeaux, pos)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale cs = caracteres(s)
  locale m = WRX_CHERCHER(prog, cs, (pos ou 0) + 1, faux)
  si m = nul
    retourner nul
  finsi
retourner WLX_MATCH(prog, cs, m, s, pos)

fonction RE_MATCH(motif, s, drapeaux, pos)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale cs = caracteres(s)
  locale m = WRX_CHERCHER(prog, cs, (pos ou 0) + 1, vrai)
  si m = nul
    retourner nul
  finsi
retourner WLX_MATCH(prog, cs, m, s, pos)

fonction RE_FULLMATCH(motif, s, drapeaux)
  locale prog = WLX_PROG(motif, drapeaux)
  locale p2 = WRX_COMPILER("(?:" + prog.motif + ")\\Z", prog.drapeaux)
  s = STR(s)
  locale cs = caracteres(s)
  locale m = WRX_CHERCHER(p2, cs, 1, vrai)
  si m = nul
    retourner nul
  finsi
  p2.noms = prog.noms
retourner WLX_MATCH(p2, cs, m, s, 0)

fonction RE_FINDITER(motif, s, drapeaux)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale t = WRX_TOUTES(prog, s)
  locale r = WLX_LISTE({})
  pour chaque m dans t.ms
    inserer(r, WLX_MATCH(prog, t.cs, m, s, 0))
  suivant
retourner r

fonction RE_FINDALL(motif, s, drapeaux)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale t = WRX_TOUTES(prog, s)
  locale r = WLX_LISTE({})
  pour chaque m dans t.ms
    si prog.ngroupes = 0
      inserer(r, WRX_GROUPE(m, t.cs, 0))
    sinonsi prog.ngroupes = 1
      inserer(r, WRX_GROUPE(m, t.cs, 1) ou "")
    sinon
      locale g = {}
      pour k = 1 a prog.ngroupes
        inserer(g, WRX_GROUPE(m, t.cs, k) ou "")
      suivant
      inserer(r, TUPLE_LISTE(g))
    finsi
  suivant
retourner r

fonction RE_SUBN(motif, repl, s, n, drapeaux)
  && re.subn → (texte, nombre de remplacements) ; repl : texte (\1, \g<nom>) ou procédure F(match)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale t = WRX_TOUTES(prog, s)
  locale cs = t.cs
  locale r = {}
  locale i = 1
  locale nb = 0
  pour chaque m dans t.ms
    si n <> nul et n > 0 et nb >= n
      sortir
    finsi
    pour p = i a m.d - 1
      inserer(r, cs[p])
    suivant
    si type(repl) = "procedure"
      inserer(r, STR(appeler(repl, WLX_MATCH(prog, cs, m, s, 0))))
    sinon
      inserer(r, WRX_DEVELOPPER(repl, m, cs, prog))
    finsi
    i = m.f
    nb += 1
  suivant
  pour p = i a #cs
    inserer(r, cs[p])
  suivant
retourner TUPLE(joindre(r, ""), nb)

fonction RE_SUB(motif, repl, s, n, drapeaux)
retourner RE_SUBN(motif, repl, s, n, drapeaux)[1]

fonction RE_SPLIT(motif, s, n, drapeaux)
  locale prog = WLX_PROG(motif, drapeaux)
  s = STR(s)
  locale t = WRX_TOUTES(prog, s)
  locale cs = t.cs
  locale r = WLX_LISTE({})
  locale i = 1
  locale nb = 0
  pour chaque m dans t.ms
    si n <> nul et n > 0 et nb >= n
      sortir
    finsi
    si m.f > m.d ou m.d > i
      locale morceau = {}
      pour p = i a m.d - 1
        inserer(morceau, cs[p])
      suivant
      inserer(r, joindre(morceau, ""))
      pour k = 1 a prog.ngroupes
        inserer(r, WRX_GROUPE(m, cs, k) ou WLX.none)
      suivant
      i = m.f
      nb += 1
    finsi
  suivant
  locale fin_ = {}
  pour p = i a #cs
    inserer(fin_, cs[p])
  suivant
  inserer(r, joindre(fin_, ""))
retourner r

fonction RE_ESCAPE(s)
  locale r = {}
  pour chaque c dans caracteres(s)
    si contient("\\.^$*+?{}[]()|-#&~ ", c) ou code(c) = 9 ou code(c) = 10
      inserer(r, "\\" + c)
    sinon
      inserer(r, c)
    finsi
  suivant
retourner joindre(r, "")

&& ------------------------------------------------------------------ Pattern

fonction RX_O_SEARCH(p, s, pos)
retourner RE_SEARCH(p, s, nul, pos)

fonction RX_O_MATCH(p, s, pos)
retourner RE_MATCH(p, s, nul, pos)

fonction RX_O_FULLMATCH(p, s)
retourner RE_FULLMATCH(p, s)

fonction RX_O_FINDALL(p, s)
retourner RE_FINDALL(p, s)

fonction RX_O_FINDITER(p, s)
retourner RE_FINDITER(p, s)

fonction RX_O_SUB(p, repl, s, n)
retourner RE_SUB(p, repl, s, n)

fonction RX_O_SUBN(p, repl, s, n)
retourner RE_SUBN(p, repl, s, n)

fonction RX_O_SPLIT(p, s, n)
retourner RE_SPLIT(p, s, n)

fonction RX_P_PATTERN(p)
retourner lirebrut(p, "_MOTIF")

fonction RX_P_FLAGS(p)
  locale prog = lirebrut(p, "_PROG")
retourner 32 + sisinon(prog.icase, 2, 0) + sisinon(prog.multi, 8, 0) + sisinon(prog.dotall, 16, 0)

fonction RX_P_GROUPS(p)
retourner lirebrut(p, "_PROG").ngroupes

fonction RX_P_GROUPINDEX(p)
  locale r = WLX_DICT({})
  pour chaque k, v dans lirebrut(p, "_PROG").noms
    r[k] = v
  suivant
retourner r

fonction RX_REPR(p)
  locale prog = lirebrut(p, "_PROG")
  locale fl = {}
  si prog.icase
    inserer(fl, "re.IGNORECASE")
  finsi
  si prog.multi
    inserer(fl, "re.MULTILINE")
  finsi
  si prog.dotall
    inserer(fl, "re.DOTALL")
  finsi
  si #fl > 0
    retourner "re.compile(" + REPR(lirebrut(p, "_MOTIF")) + ", " + joindre(fl, "|") + ")"
  finsi
retourner "re.compile(" + REPR(lirebrut(p, "_MOTIF")) + ")"

&& ------------------------------------------------------------------ Match

fonction MT_NUM(m, k)
  && numéro d'un groupe (nombre ou nom)
  si k = nul
    retourner 0
  finsi
  si type(k) = "chaine"
    locale n = lirebrut(m, "_PROG").noms[k]
    si n = nul
      erreur WLX_EXCEPTION("IndexError", "no such group")
    finsi
    retourner n
  finsi
retourner k

fonction MT_GROUP(m, a, b, c, d)
  && m:group() / m:group(1) / m:group("nom") / m:group(1, 2) → tuple
  si b <> nul
    locale r = {}
    pour chaque k dans {a, b, c, d}
      inserer(r, MT_GROUP(m, k))
    suivant
    retourner TUPLE_LISTE(r)
  finsi
  locale v = WRX_GROUPE(lirebrut(m, "_M"), lirebrut(m, "_CS"), MT_NUM(m, a))
  si v = nul
    retourner WLX.none
  finsi
retourner v

fonction MT_CLE(m, k)
  && m[0], m[1], m["nom"]
retourner MT_GROUP(m, k)

fonction MT_GROUPS(m, defaut)
  locale r = {}
  pour k = 1 a lirebrut(m, "_PROG").ngroupes
    locale v = WRX_GROUPE(lirebrut(m, "_M"), lirebrut(m, "_CS"), k)
    inserer(r, sisinon(v = nul, defaut ou WLX.none, v))
  suivant
retourner TUPLE_LISTE(r)

fonction MT_GROUPDICT(m, defaut)
  locale r = WLX_DICT({})
  locale noms = lirebrut(m, "_PROG").noms
  locale paires = {}
  pour chaque k, v dans noms
    inserer(paires, {v, k})
  suivant
  trier(paires, @MT_AVANT)
  pour chaque p dans paires
    locale v = WRX_GROUPE(lirebrut(m, "_M"), lirebrut(m, "_CS"), p[1])
    r[p[2]] = sisinon(v = nul, defaut ou WLX.none, v)
  suivant
retourner r

fonction MT_AVANT(a, b)
retourner a[1] < b[1]

fonction MT_START(m, k)
  locale n = MT_NUM(m, k)
  locale a = lirebrut(m, "_M").caps[2 * n + 1]
  si a = 0
    retourner -1
  finsi
retourner a - 1

fonction MT_END(m, k)
  locale n = MT_NUM(m, k)
  locale b = lirebrut(m, "_M").caps[2 * n + 2]
  si b = 0
    retourner -1
  finsi
retourner b - 1

fonction MT_SPAN(m, k)
retourner TUPLE(MT_START(m, k), MT_END(m, k))

fonction MT_EXPAND(m, modele)
retourner WRX_DEVELOPPER(modele, lirebrut(m, "_M"), lirebrut(m, "_CS"), lirebrut(m, "_PROG"))

fonction MT_P_STRING(m)
retourner lirebrut(m, "_S")

fonction MT_P_LASTINDEX(m)
  locale r = WLX.none
  pour k = 1 a lirebrut(m, "_PROG").ngroupes
    si WRX_GROUPE(lirebrut(m, "_M"), lirebrut(m, "_CS"), k) <> nul
      r = k
    finsi
  suivant
retourner r

fonction MT_REPR(m)
retourner "<re.Match object; span=" + REPR(MT_SPAN(m)) + ", match=" + REPR(MT_GROUP(m)) + ">"
