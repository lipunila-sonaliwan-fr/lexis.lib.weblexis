&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : expressions régulières (syntaxe Python « re ») — machine à retour arrière
&&   . ^ $ * + ? {m,n} (gourmands ou paresseux) | ( ) (?: ) (?P<nom> ) (?= ) (?! ) [ ] [^ ] \d \w \s \D \W \S \b \B

fonction WRX_COMPILER(motif, drapeaux)
  && programme compilé (mis en cache) ; drapeaux : vrai (= "i"), texte "ims" ou nombre (re.I = 2, re.M = 8, re.S = 16)
  si WLX.rx = nul
    WLX.rx = {}
  finsi
  locale fl = WRX_DRAPEAUX(drapeaux)
  && drapeaux en ligne (?ims) au début du motif
  tantque commencepar(motif, "(?") et position(")", motif) > 3
    locale f = position(")", motif)
    locale lettres = souschaine(motif, 3, f - 3)
    locale ok = vrai
    pour chaque c dans caracteres(lettres)
      si non contient("aiLmsux", c)
        ok = faux
      finsi
    suivant
    si non ok
      sortir
    finsi
    fl = WRX_DRAPEAUX(WRX_DRAPEAUX_TEXTE(fl) + lettres)
    motif = souschaine(motif, f + 1)
  fintantque
  locale icase = fl.i
  locale cle = WRX_DRAPEAUX_TEXTE(fl) + ":" + motif
  locale p = WLX.rx[cle]
  si p <> nul
    retourner p
  finsi
  locale etat = {cs = caracteres(motif), i = 1, ngroupes = 0, noms = {}}
  locale arbre = WRX_ALT(etat)
  si etat.i <= #etat.cs
    erreur "re.error: parenthèse fermante en trop dans " + motif
  finsi
  locale code_ = {}
  inserer(code_, {op = "SAVE", n = 1})
  WRX_EMETTRE(arbre, code_)
  inserer(code_, {op = "SAVE", n = 2})
  inserer(code_, {op = "MATCH"})
  p = {code = code_, ngroupes = etat.ngroupes, noms = etat.noms, icase = icase, multi = fl.m, dotall = fl.s, motif = motif, drapeaux = WRX_DRAPEAUX_TEXTE(fl)}
  WLX.rx[cle] = p
retourner p

fonction WRX_DRAPEAUX(d)
  locale r = {i = faux, m = faux, s = faux}
  si d = vrai
    r.i = vrai
  sinonsi type(d) = "nombre"
    r.i = binaire.bit(d, 1)
    r.m = binaire.bit(d, 3)
    r.s = binaire.bit(d, 4)
  sinonsi type(d) = "chaine"
    locale dl = minuscule(d)
    r.i = contient(dl, "i")
    r.m = contient(dl, "m")
    r.s = contient(dl, "s")
  finsi
retourner r

fonction WRX_DRAPEAUX_TEXTE(fl)
retourner sisinon(fl.i, "i", "") + sisinon(fl.m, "m", "") + sisinon(fl.s, "s", "")

&& ------------------------------------------------------------------ analyse

fonction WRX_CAR(etat)
retourner etat.cs[etat.i]

fonction WRX_ALT(etat)
  locale choix = {WRX_SEQ(etat)}
  tantque etat.i <= #etat.cs et WRX_CAR(etat) = "|"
    etat.i += 1
    inserer(choix, WRX_SEQ(etat))
  fintantque
  si #choix = 1
    retourner choix[1]
  finsi
retourner {g = "alt", choix = choix}

fonction WRX_SEQ(etat)
  locale items = {}
  tantque etat.i <= #etat.cs et WRX_CAR(etat) <> "|" et WRX_CAR(etat) <> ")"
    locale a = WRX_ATOME(etat)
    a = WRX_QUANTIFIER(etat, a)
    inserer(items, a)
  fintantque
retourner {g = "seq", items = items}

fonction WRX_QUANTIFIER(etat, a)
  si etat.i > #etat.cs
    retourner a
  finsi
  locale c = WRX_CAR(etat)
  locale mn = nul, mx = nul
  si c = "*"
    mn = 0
    mx = -1
    etat.i += 1
  sinonsi c = "+"
    mn = 1
    mx = -1
    etat.i += 1
  sinonsi c = "?"
    mn = 0
    mx = 1
    etat.i += 1
  sinonsi c = "{"
    && {m}, {m,}, {m,n}
    locale j = etat.i + 1
    locale t = ""
    tantque j <= #etat.cs et etat.cs[j] <> "}"
      t = t + etat.cs[j]
      j += 1
    fintantque
    locale ok = j <= #etat.cs et t <> ""
    pour chaque ch dans caracteres(t)
      si position(ch, "0123456789,") = 0
        ok = faux
      finsi
    suivant
    si non ok
      retourner a
    finsi
    locale p = decouper(t, ",")
    mn = nombre(p[1]) ou 0
    si #p = 1
      mx = mn
    sinon
      mx = sisinon(rogner(p[2]) = "", -1, nombre(p[2]))
    finsi
    etat.i = j + 1
  sinon
    retourner a
  finsi
  locale paresseux = faux
  si etat.i <= #etat.cs et WRX_CAR(etat) = "?"
    paresseux = vrai
    etat.i += 1
  finsi
retourner {g = "rep", item = a, mn = mn, mx = mx, paresseux = paresseux}

fonction WRX_ATOME(etat)
  locale c = WRX_CAR(etat)
  etat.i += 1
  si c = "("
    locale n = nul
    locale look = nul
    si etat.i <= #etat.cs et WRX_CAR(etat) = "?"
      locale c2 = etat.cs[etat.i + 1]
      si c2 = ":"
        etat.i += 2
      sinonsi c2 = "=" ou c2 = "!"
        etat.i += 2
        look = c2
      sinonsi c2 = "<" et (etat.cs[etat.i + 2] = "=" ou etat.cs[etat.i + 2] = "!")
        && (?<=…) ou (?<!…) : assertion arrière
        look = "<" + etat.cs[etat.i + 2]
        etat.i += 3
      sinonsi c2 = "P" ou c2 = "<"
        && (?P<nom>…) ou (?<nom>…)
        etat.i += sisinon(c2 = "P", 3, 2)
        locale nom = ""
        tantque etat.i <= #etat.cs et WRX_CAR(etat) <> ">"
          nom = nom + WRX_CAR(etat)
          etat.i += 1
        fintantque
        etat.i += 1
        etat.ngroupes += 1
        n = etat.ngroupes
        etat.noms[nom] = n
      sinonsi c2 = "i"
        && (?i) en tête : ignoré ici (utiliser case = faux)
        etat.i += 3
        retourner {g = "seq", items = {}}
      finsi
    sinon
      etat.ngroupes += 1
      n = etat.ngroupes
    finsi
    locale dedans = WRX_ALT(etat)
    si etat.i > #etat.cs ou WRX_CAR(etat) <> ")"
      erreur "re.error: parenthèse non fermée"
    finsi
    etat.i += 1
    si look <> nul
      locale code_ = {}
      WRX_EMETTRE(dedans, code_)
      inserer(code_, {op = "MATCH"})
      retourner {g = "look", code = code_, neg = look = "!" ou look = "<!", arriere = commencepar(look, "<")}
    finsi
    si n = nul
      retourner dedans
    finsi
    retourner {g = "groupe", n = n, item = dedans}
  finsi
  si c = "["
    retourner WRX_CLASSE(etat)
  finsi
  si c = "."
    retourner {g = "tout"}
  finsi
  si c = "^"
    retourner {g = "debut"}
  finsi
  si c = "$"
    retourner {g = "fin"}
  finsi
  si c = "\\"
    locale e = WRX_CAR(etat)
    etat.i += 1
    retourner WRX_ECHAPPEMENT(e)
  finsi
retourner {g = "car", c = c}

fonction WRX_ECHAPPEMENT(e)
  si position(e, "dwsDWS") > 0
    retourner {g = "classe", plages = {}, cls = {e}, neg = faux}
  finsi
  si e = "b"
    retourner {g = "limite", neg = faux}
  finsi
  si e = "B"
    retourner {g = "limite", neg = vrai}
  finsi
  si e = "n"
    retourner {g = "car", c = car(10)}
  finsi
  si e = "t"
    retourner {g = "car", c = car(9)}
  finsi
  si e = "A"
    retourner {g = "debut", absolu = vrai}
  finsi
  si e = "Z" ou e = "z"
    retourner {g = "fin", absolu = vrai}
  finsi
  si e = "r"
    retourner {g = "car", c = car(13)}
  finsi
  si e = "f"
    retourner {g = "car", c = car(12)}
  finsi
  si position(e, "123456789") > 0
    retourner {g = "ref", n = nombre(e)}
  finsi
retourner {g = "car", c = e}

fonction WRX_CLASSE(etat)
  locale neg = faux
  si WRX_CAR(etat) = "^"
    neg = vrai
    etat.i += 1
  finsi
  locale plages = {}, cls = {}
  locale premier = vrai
  tantque etat.i <= #etat.cs et (WRX_CAR(etat) <> "]" ou premier)
    premier = faux
    locale c = WRX_CAR(etat)
    etat.i += 1
    si c = "\\"
      locale e = WRX_CAR(etat)
      etat.i += 1
      si position(e, "dwsDWS") > 0
        inserer(cls, e)
        boucler
      finsi
      si e = "n"
        c = car(10)
      sinonsi e = "t"
        c = car(9)
      sinon
        c = e
      finsi
    finsi
    si etat.i + 1 <= #etat.cs et WRX_CAR(etat) = "-" et etat.cs[etat.i + 1] <> "]"
      locale b = etat.cs[etat.i + 1]
      etat.i += 2
      si b = "\\"
        b = WRX_CAR(etat)
        etat.i += 1
      finsi
      inserer(plages, {code(c), code(b)})
    sinon
      inserer(plages, {code(c), code(c)})
    finsi
  fintantque
  etat.i += 1
retourner {g = "classe", plages = plages, cls = cls, neg = neg}

&& ------------------------------------------------------------------ génération du code

procedure WRX_EMETTRE(n, code_)
  faire cas
  cas n.g = "car"
    inserer(code_, {op = "CAR", c = n.c})
  cas n.g = "tout"
    inserer(code_, {op = "TOUT"})
  cas n.g = "classe"
    inserer(code_, {op = "CLASSE", plages = n.plages, cls = n.cls, neg = n.neg})
  cas n.g = "debut"
    inserer(code_, {op = "DEBUT", absolu = n.absolu})
  cas n.g = "fin"
    inserer(code_, {op = "FIN", absolu = n.absolu})
  cas n.g = "limite"
    inserer(code_, {op = "LIMITE", neg = n.neg})
  cas n.g = "ref"
    inserer(code_, {op = "REF", n = n.n})
  cas n.g = "look"
    inserer(code_, {op = "LOOK", code = n.code, neg = n.neg, arriere = n.arriere})
  cas n.g = "seq"
    pour chaque x dans n.items
      WRX_EMETTRE(x, code_)
    suivant
  cas n.g = "groupe"
    inserer(code_, {op = "SAVE", n = 2 * n.n + 1})
    WRX_EMETTRE(n.item, code_)
    inserer(code_, {op = "SAVE", n = 2 * n.n + 2})
  cas n.g = "alt"
    locale sauts = {}
    pour k = 1 a #n.choix
      si k < #n.choix
        locale sp = {op = "SPLIT", x = #code_ + 2, y = 0}
        inserer(code_, sp)
        WRX_EMETTRE(n.choix[k], code_)
        locale j = {op = "JMP", x = 0}
        inserer(code_, j)
        inserer(sauts, j)
        sp.y = #code_ + 1
      sinon
        WRX_EMETTRE(n.choix[k], code_)
      finsi
    suivant
    pour chaque j dans sauts
      j.x = #code_ + 1
    suivant
  cas n.g = "rep"
    pour k = 1 a n.mn
      WRX_EMETTRE(n.item, code_)
    suivant
    si n.mx = -1
      locale debut = #code_ + 1
      locale sp = {op = "SPLIT", x = 0, y = 0}
      inserer(code_, sp)
      WRX_EMETTRE(n.item, code_)
      inserer(code_, {op = "JMP", x = debut})
      locale corps = debut + 1, sortie_ = #code_ + 1
      sp.x = sisinon(n.paresseux, sortie_, corps)
      sp.y = sisinon(n.paresseux, corps, sortie_)
    sinon
      locale sps = {}
      pour k = 1 a n.mx - n.mn
        locale sp = {op = "SPLIT", x = 0, y = 0}
        inserer(code_, sp)
        inserer(sps, {sp, #code_ + 1})
        WRX_EMETTRE(n.item, code_)
      suivant
      locale sortie_ = #code_ + 1
      pour chaque e dans sps
        e[1].x = sisinon(n.paresseux, sortie_, e[2])
        e[1].y = sisinon(n.paresseux, e[2], sortie_)
      suivant
    finsi
  fincas
retourner

&& ------------------------------------------------------------------ exécution

fonction WRX_MOT(c)
  si c = nul
    retourner faux
  finsi
  locale k = code(c)
retourner (k >= 48 et k <= 57) ou (k >= 65 et k <= 90) ou (k >= 97 et k <= 122) ou k = 95 ou k >= 192

fonction WRX_CLS_OK(cl, c)
  locale k = code(c)
  faire cas
  cas cl = "d"
    retourner k >= 48 et k <= 57
  cas cl = "D"
    retourner non (k >= 48 et k <= 57)
  cas cl = "w"
    retourner WRX_MOT(c)
  cas cl = "W"
    retourner non WRX_MOT(c)
  cas cl = "s"
    retourner k = 32 ou k = 9 ou k = 10 ou k = 13 ou k = 12 ou k = 11 ou k = 160
  cas cl = "S"
    retourner non (k = 32 ou k = 9 ou k = 10 ou k = 13 ou k = 12 ou k = 11 ou k = 160)
  fincas
retourner faux

fonction WRX_CLASSE_OK(ins, c, icase)
  locale ok = faux
  pour chaque cl dans ins.cls
    si WRX_CLS_OK(cl, c)
      ok = vrai
    finsi
  suivant
  si non ok
    locale variantes = {c}
    si icase
      variantes = {minuscule(c), majuscule(c)}
    finsi
    pour chaque v dans variantes
      locale k = code(v)
      pour chaque p dans ins.plages
        si k >= p[1] et k <= p[2]
          ok = vrai
        finsi
      suivant
    suivant
  finsi
retourner ok <> ins.neg

fonction WRX_EXEC(prog, code_, cs, debut, ngroupes, icase)
  && exécute à partir de la position debut ; renvoie le tableau des captures ou nul
  locale n = #cs
  locale caps0 = WLX_REPETER(0, 2 * ngroupes + 2)
  locale pile = {{1, debut, caps0}}
  locale vus = {}
  tantque #pile > 0
    locale th = retirer(pile)
    locale pc = th[1], i = th[2], caps = th[3]
    locale vivant = vrai
    tantque vivant
      locale ins = code_[pc]
      locale op = ins.op
      faire cas
      cas op = "CAR"
        si i <= n et (cs[i] = ins.c ou (icase et minuscule(cs[i]) = minuscule(ins.c)))
          i += 1
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "TOUT"
        si i <= n et (prog.dotall ou cs[i] <> car(10))
          i += 1
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "CLASSE"
        si i <= n et WRX_CLASSE_OK(ins, cs[i], icase)
          i += 1
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "SPLIT"
        locale cle = pc + "_" + i
        si vus[cle] = vrai
          vivant = faux
        sinon
          vus[cle] = vrai
          inserer(pile, {ins.y, i, copier(caps)})
          pc = ins.x
        finsi
      cas op = "JMP"
        pc = ins.x
      cas op = "SAVE"
        caps[ins.n] = i
        pc += 1
      cas op = "DEBUT"
        si i = 1 ou (prog.multi et non ins.absolu et cs[i - 1] = car(10))
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "FIN"
        si i = n + 1 ou (non ins.absolu et cs[i] = car(10) et (prog.multi ou i = n))
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "LIMITE"
        locale avant = sisinon(i > 1, WRX_MOT(cs[i - 1]), faux)
        locale apres = sisinon(i <= n, WRX_MOT(cs[i]), faux)
        si (avant <> apres) <> ins.neg
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "LOOK"
        locale r = nul
        si ins.arriere
          && une correspondance qui se termine exactement en i
          pour k = i a 1 pas -1
            locale rr = WRX_EXEC(prog, ins.code, cs, k, ngroupes, icase)
            si rr <> nul et rr[2] = i
              r = rr
              sortir
            finsi
          suivant
        sinon
          r = WRX_EXEC(prog, ins.code, cs, i, ngroupes, icase)
        finsi
        si (r <> nul) <> ins.neg
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "REF"
        locale a = caps[2 * ins.n + 1], b = caps[2 * ins.n + 2]
        locale ok = a > 0 et b >= a
        locale k = 0
        si ok
          pour p = a a b - 1
            si i + k > n ou cs[i + k] <> cs[p]
              ok = faux
            finsi
            k += 1
          suivant
        finsi
        si ok
          i += k
          pc += 1
        sinon
          vivant = faux
        finsi
      cas op = "MATCH"
        caps[1] = sisinon(caps[1] = 0, debut, caps[1])
        caps[2] = sisinon(caps[2] = 0, i, caps[2])
        retourner caps
      fincas
    fintantque
  fintantque
retourner nul

fonction WRX_CHERCHER(prog, cs, depuis, ancre)
  && première correspondance à partir de depuis → {d, f (exclue), caps}
  locale fin_ = sisinon(ancre, depuis, #cs + 1)
  pour d = depuis a fin_
    locale caps = WRX_EXEC(prog, prog.code, cs, d, prog.ngroupes, prog.icase)
    si caps <> nul
      retourner {d = caps[1], f = caps[2], caps = caps}
    finsi
  suivant
retourner nul

fonction WRX_GROUPE(m, cs, k)
  && texte du groupe k (0 = tout), nul si le groupe n'a pas participé
  locale a = m.caps[2 * k + 1], b = m.caps[2 * k + 2]
  si k > 0 et (a = 0 ou b = 0)
    retourner nul
  finsi
  locale r = ""
  pour p = a a b - 1
    r = r + cs[p]
  suivant
retourner r

fonction WRX_RECHERCHE(motif, s, icase)
  && re.search : groupes {tout, g1, g2…} ou nul
  locale prog = WRX_COMPILER(motif, icase)
  locale cs = caracteres(s)
  locale m = WRX_CHERCHER(prog, cs, 1, faux)
  si m = nul
    retourner nul
  finsi
  locale r = {}
  pour k = 0 a prog.ngroupes
    inserer(r, WRX_GROUPE(m, cs, k) ou "")
  suivant
retourner r

fonction WRX_TOUTES(prog, s)
  && toutes les correspondances (sans chevauchement)
  locale cs = caracteres(s)
  locale r = {}
  locale i = 1
  tantque i <= #cs + 1
    locale m = WRX_CHERCHER(prog, cs, i, faux)
    si m = nul
      sortir
    finsi
    inserer(r, m)
    i = sisinon(m.f > m.d, m.f, m.f + 1)
  fintantque
retourner {ms = r, cs = cs}

fonction WRX_REMPLACER(prog, s, repl, n)
  && re.sub : repl texte (\1, \g<nom>) ou procédure F(groupes)
  locale t = WRX_TOUTES(prog, s)
  locale cs = t.cs
  locale r = ""
  locale i = 1
  locale nb = 0
  pour chaque m dans t.ms
    si n <> nul et n >= 0 et nb >= n
      sortir
    finsi
    pour p = i a m.d - 1
      r = r + cs[p]
    suivant
    si type(repl) = "procedure"
      locale gs = {}
      pour k = 0 a prog.ngroupes
        inserer(gs, WRX_GROUPE(m, cs, k) ou "")
      suivant
      r = r + chaine(appeler(repl, gs))
    sinon
      r = r + WRX_DEVELOPPER(repl, m, cs, prog)
    finsi
    i = m.f
    nb += 1
  suivant
  pour p = i a #cs
    r = r + cs[p]
  suivant
retourner r

fonction WRX_DEVELOPPER(repl, m, cs, prog)
  && remplace \1, \g<1>, \g<nom> dans le texte de remplacement
  locale r = ""
  locale rc = caracteres(repl)
  locale i = 1
  tantque i <= #rc
    locale c = rc[i]
    si c = "\\" et i < #rc
      locale e = rc[i + 1]
      si position(e, "0123456789") > 0
        r = r + (WRX_GROUPE(m, cs, nombre(e)) ou "")
        i += 2
        boucler
      finsi
      si e = "g" et i + 2 <= #rc et rc[i + 2] = "<"
        locale j = i + 3
        locale nom = ""
        tantque j <= #rc et rc[j] <> ">"
          nom = nom + rc[j]
          j += 1
        fintantque
        locale k = nombre(nom)
        si k = nul
          k = prog.noms[nom]
        finsi
        r = r + (WRX_GROUPE(m, cs, k ou 0) ou "")
        i = j + 1
        boucler
      finsi
      si e = "n"
        r = r + car(10)
        i += 2
        boucler
      finsi
      r = r + e
      i += 2
      boucler
    finsi
    r = r + c
    i += 1
  fintantque
retourner r

fonction WRX_DECOUPER(prog, s, n)
  && re.split
  locale t = WRX_TOUTES(prog, s)
  locale cs = t.cs
  locale r = {}
  locale i = 1
  locale nb = 0
  pour chaque m dans t.ms
    si n <> nul et n > 0 et nb >= n
      sortir
    finsi
    si m.f > m.d
      locale morceau = ""
      pour p = i a m.d - 1
        morceau = morceau + cs[p]
      suivant
      inserer(r, morceau)
      i = m.f
      nb += 1
    finsi
  suivant
  locale fin_ = ""
  pour p = i a #cs
    fin_ = fin_ + cs[p]
  suivant
  inserer(r, fin_)
retourner r

