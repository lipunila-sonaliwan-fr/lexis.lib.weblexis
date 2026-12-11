&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : JSON façon module json de Python (clefs exactes, null → None, listes vides gardées)

fonction DUMPS(v, o)
  && json.dumps(v, {indent, sort_keys, ensure_ascii, separators})
  locale etat = {}
  etat.indent = WLX_OPT(o, "indent", nul)
  etat.tri = WLX_OPT(o, "sort_keys", faux)
  etat.ascii = WLX_OPT(o, "ensure_ascii", vrai)
  locale sep = WLX_OPT(o, "separators", nul)
  si sep <> nul
    etat.virg = sep[1]
    etat.dp = sep[2]
  sinon
    etat.virg = sisinon(etat.indent <> nul, ",", ", ")
    etat.dp = ": "
  finsi
  si type(etat.indent) = "nombre"
    etat.indent = espace(etat.indent)
  finsi
  locale r = {}
  JSON_ECRIRE(WLX_CLES(v, "json"), etat, r, 0)
retourner joindre(r, "")

procedure JSON_ECRIRE(v, etat, r, niveau)
  si v = nul ou v = WLX.none
    inserer(r, "null")
    retourner
  finsi
  locale ty = type(v)
  si ty = "logique"
    inserer(r, sisinon(v, "true", "false"))
    retourner
  finsi
  si ty = "nombre"
    si v <> v ou v = 1e308 * 10 ou v = -1e308 * 10
      inserer(r, sisinon(v <> v, "NaN", sisinon(v > 0, "Infinity", "-Infinity")))
    sinon
      inserer(r, chaine(v))
    finsi
    retourner
  finsi
  si ty = "chaine"
    inserer(r, JSON_CHAINE(v, etat.ascii))
    retourner
  finsi
  si ty <> "table"
    inserer(r, JSON_CHAINE(chaine(v), etat.ascii))
    retourner
  finsi
  locale c = WLX_CLASSE_DE(v)
  si c = "cidict"
    v = CID_DICT(v)
    c = "dict"
  finsi
  si c = "chaine"
    inserer(r, JSON_CHAINE(lirebrut(v, "_S"), etat.ascii))
    retourner
  finsi
  locale nl = ""
  locale nl2 = ""
  si etat.indent <> nul
    nl = car(10) + repliquer(etat.indent, niveau + 1)
    nl2 = car(10) + repliquer(etat.indent, niveau)
  finsi
  si c = "list" ou c = "tuple" ou (c = nul et WLX_EST_LISTE(v))
    si #v = 0
      inserer(r, "[]")
      retourner
    finsi
    inserer(r, "[")
    pour i = 1 a #v
      si i > 1
        inserer(r, etat.virg)
      finsi
      inserer(r, nl)
      JSON_ECRIRE(v[i], etat, r, niveau + 1)
    suivant
    inserer(r, nl2 + "]")
    retourner
  finsi
  locale ks = {}
  pour chaque k, x dans v
    si k <> "_CLASSE"
      inserer(ks, k)
    finsi
  suivant
  si #ks = 0
    inserer(r, "{}")
    retourner
  finsi
  si etat.tri
    trier(ks, @JSON_CLE_AVANT)
  finsi
  inserer(r, "{")
  pour i = 1 a #ks
    si i > 1
      inserer(r, etat.virg)
    finsi
    inserer(r, nl + JSON_CHAINE(chaine(ks[i]), etat.ascii) + etat.dp)
    JSON_ECRIRE(v[ks[i]], etat, r, niveau + 1)
  suivant
  inserer(r, nl2 + "}")
retourner

fonction JSON_CLE_AVANT(a, b)
retourner chaine(a) < chaine(b)

fonction JSON_CHAINE(s, ascii)
  locale r = {'"'}
  pour chaque c dans caracteres(s)
    locale n = code(c)
    si c = '"'
      inserer(r, '\\"')
    sinonsi c = "\\"
      inserer(r, "\\\\")
    sinonsi n = 10
      inserer(r, "\\n")
    sinonsi n = 13
      inserer(r, "\\r")
    sinonsi n = 9
      inserer(r, "\\t")
    sinonsi n = 8
      inserer(r, "\\b")
    sinonsi n = 12
      inserer(r, "\\f")
    sinonsi n < 32 ou (ascii et n > 126)
      si n > 65535
        locale m = n - 65536
        inserer(r, "\\u" + minuscule(WLX_HEX(55296 + entier(m / 1024), 4)) + "\\u" + minuscule(WLX_HEX(56320 + m % 1024, 4)))
      sinon
        inserer(r, "\\u" + minuscule(WLX_HEX(n, 4)))
      finsi
    sinon
      inserer(r, c)
    finsi
  suivant
  inserer(r, '"')
retourner joindre(r, "")

fonction LOADS(s)
  && json.loads : objets → dictionnaires (clefs exactes), tableaux → listes, null → None
  si type(s) <> "chaine"
    s = chaine(s)
  finsi
  locale etat = {cs = caracteres(s), i = 1}
  JSON_BLANCS(etat)
  si etat.i > #etat.cs
    JSON_ERREUR(etat, "Expecting value")
  finsi
  locale v = JSON_VALEUR(etat)
  JSON_BLANCS(etat)
  si etat.i <= #etat.cs
    JSON_ERREUR(etat, "Extra data")
  finsi
retourner v

procedure JSON_ERREUR(etat, msg)
  && message de json.JSONDecodeError : « Expecting value: line 1 column 1 (char 0) »
  locale ligne = 1, col = 1
  pour i = 1 a etat.i - 1
    si etat.cs[i] = car(10)
      ligne += 1
      col = 1
    sinon
      col += 1
    finsi
  suivant
  erreur WLX_EXCEPTION("JSONDecodeError", msg + ": line " + ligne + " column " + col + " (char " + (etat.i - 1) + ")")
retourner

procedure JSON_BLANCS(etat)
  locale cs = etat.cs
  tantque etat.i <= #cs
    locale c = cs[etat.i]
    si c = " " ou c = car(10) ou c = car(13) ou c = car(9)
      etat.i += 1
    sinon
      sortir
    finsi
  fintantque
retourner

fonction JSON_VALEUR(etat)
  locale cs = etat.cs
  locale c = cs[etat.i]
  si c = "{"
    etat.i += 1
    locale d = WLX_DICT({})
    JSON_BLANCS(etat)
    si cs[etat.i] = "}"
      etat.i += 1
      retourner d
    finsi
    tantque vrai
      JSON_BLANCS(etat)
      si cs[etat.i] <> '"'
        JSON_ERREUR(etat, "Expecting property name enclosed in double quotes")
      finsi
      locale k = JSON_TEXTE(etat)
      JSON_BLANCS(etat)
      si cs[etat.i] <> ":"
        JSON_ERREUR(etat, "Expecting ':' delimiter")
      finsi
      etat.i += 1
      JSON_BLANCS(etat)
      si etat.i > #cs
        JSON_ERREUR(etat, "Expecting value")
      finsi
      ecrirebrut(d, k, JSON_VALEUR(etat))
      JSON_BLANCS(etat)
      si cs[etat.i] = ","
        etat.i += 1
      sinonsi cs[etat.i] = "}"
        etat.i += 1
        retourner d
      sinon
        JSON_ERREUR(etat, "Expecting ',' delimiter")
      finsi
    fintantque
  finsi
  si c = "["
    etat.i += 1
    locale l = WLX_LISTE({})
    JSON_BLANCS(etat)
    si cs[etat.i] = "]"
      etat.i += 1
      retourner l
    finsi
    tantque vrai
      JSON_BLANCS(etat)
      si etat.i > #cs
        JSON_ERREUR(etat, "Expecting value")
      finsi
      ecrirebrut(l, #l + 1, JSON_VALEUR(etat))
      JSON_BLANCS(etat)
      si cs[etat.i] = ","
        etat.i += 1
      sinonsi cs[etat.i] = "]"
        etat.i += 1
        retourner l
      sinon
        JSON_ERREUR(etat, "Expecting ',' delimiter")
      finsi
    fintantque
  finsi
  si c = '"'
    retourner JSON_TEXTE(etat)
  finsi
  si JSON_MOT(etat, "true")
    retourner vrai
  finsi
  si JSON_MOT(etat, "false")
    retourner faux
  finsi
  si JSON_MOT(etat, "null")
    retourner WLX.none
  finsi
  si JSON_MOT(etat, "NaN")
    retourner 1e308 * 10 - 1e308 * 10
  finsi
  si JSON_MOT(etat, "Infinity")
    retourner 1e308 * 10
  finsi
  si JSON_MOT(etat, "-Infinity")
    retourner -1e308 * 10
  finsi
  && nombre
  locale d = etat.i
  locale t = ""
  tantque etat.i <= #cs et contient("0123456789+-.eE", cs[etat.i])
    t = t + cs[etat.i]
    etat.i += 1
  fintantque
  locale n = nul
  si t <> "" et non contient(t, "x")
    n = nombre(t)
  finsi
  si n = nul
    etat.i = d
    JSON_ERREUR(etat, "Expecting value")
  finsi
retourner n

fonction JSON_MOT(etat, mot)
  locale cs = etat.cs
  locale n = #mot
  pour i = 1 a n
    si cs[etat.i + i - 1] <> souschaine(mot, i, 1)
      retourner faux
    finsi
  suivant
  etat.i += n
retourner vrai

fonction JSON_TEXTE(etat)
  locale cs = etat.cs
  etat.i += 1
  locale r = {}
  tantque vrai
    si etat.i > #cs
      JSON_ERREUR(etat, "Unterminated string starting at")
    finsi
    locale c = cs[etat.i]
    si c = '"'
      etat.i += 1
      sortir
    finsi
    si c = "\\"
      locale e = cs[etat.i + 1]
      etat.i += 2
      si e = "n"
        inserer(r, car(10))
      sinonsi e = "t"
        inserer(r, car(9))
      sinonsi e = "r"
        inserer(r, car(13))
      sinonsi e = "b"
        inserer(r, car(8))
      sinonsi e = "f"
        inserer(r, car(12))
      sinonsi e = "u"
        locale h = ""
        pour k = 0 a 3
          h = h + (cs[etat.i + k] ou "")
        suivant
        etat.i += 4
        locale n = nombre("0x" + h) ou 63
        si n >= 55296 et n <= 56319 et cs[etat.i] = "\\" et cs[etat.i + 1] = "u"
          locale h2 = ""
          pour k = 2 a 5
            h2 = h2 + (cs[etat.i + k] ou "")
          suivant
          locale n2 = nombre("0x" + h2) ou 0
          si n2 >= 56320 et n2 <= 57343
            n = 65536 + (n - 55296) * 1024 + (n2 - 56320)
            etat.i += 6
          finsi
        finsi
        inserer(r, car(n))
      sinon
        inserer(r, e)
      finsi
    sinon
      inserer(r, c)
      etat.i += 1
    finsi
  fintantque
retourner joindre(r, "")
