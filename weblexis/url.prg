&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : adresses façon urllib.parse (urlparse, urljoin, urlencode, quote, parse_qs…)

fonction QUOTE(s, safe, plus)
  && urllib.parse.quote(s, safe="/") ; plus = vrai : espace → + (quote_plus)
  si s = nul
    retourner ""
  finsi
  s = STR(s)
  si safe = nul
    safe = sisinon(plus, "", "/")
  finsi
  locale r = {}
  locale non_reserve = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_.-~"
  pour chaque b dans binaire.octets(s)
    locale c = car(b)
    si b < 128 et (contient(non_reserve, c) ou contient(safe, c))
      inserer(r, c)
    sinonsi plus et b = 32
      inserer(r, "+")
    sinon
      inserer(r, "%" + WLX_HEX(b, 2))
    finsi
  suivant
retourner joindre(r, "")

fonction QUOTE_PLUS(s, safe)
retourner QUOTE(s, safe ou "", vrai)

fonction UNQUOTE(s, plus)
  && urllib.parse.unquote ; plus = vrai : + → espace (unquote_plus)
  si s = nul
    retourner ""
  finsi
  si non contient(s, "%") et non (plus et contient(s, "+"))
    retourner s
  finsi
  locale o = binaire.octets(s)
  locale r = {}
  locale i = 1
  tantque i <= #o
    locale b = o[i]
    si b = 37 et i + 2 <= #o
      locale v = nombre("0x" + car(o[i + 1]) + car(o[i + 2]))
      si v <> nul
        inserer(r, v)
        i += 3
        boucler
      finsi
    finsi
    si plus et b = 43
      inserer(r, 32)
    sinon
      inserer(r, b)
    finsi
    i += 1
  fintantque
retourner WLX_DECODER(binaire.depuisoctets(r), "utf-8")

fonction UNQUOTE_PLUS(s)
retourner UNQUOTE(s, vrai)

fonction URLENCODE(q, o)
  && urlencode(dict | liste de paires, {doseq, safe, quote_via = "quote_plus" | "quote"})
  locale doseq = WLX_OPT(o, "doseq", faux)
  locale safe = WLX_OPT(o, "safe", "")
  locale via = WLX_OPT(o, "quote_via", "quote_plus")
  locale plus = via <> "quote"
  locale r = {}
  pour chaque p dans WLX_PAIRES(WLX_CLES(q, "min"))
    locale k = p[1], v = p[2]
    si type(v) = "table" et WLX_CLASSE_DE(v) = nul ou WLX_EST(v, "list") ou WLX_EST(v, "tuple")
      si doseq
        pour chaque x dans v
          inserer(r, QUOTE(STR(k), safe, plus) + "=" + QUOTE(WLX_VAL_URL(x), safe, plus))
        suivant
      sinon
        inserer(r, QUOTE(STR(k), safe, plus) + "=" + QUOTE(REPR(v), safe, plus))
      finsi
    sinon
      inserer(r, QUOTE(STR(k), safe, plus) + "=" + QUOTE(WLX_VAL_URL(v), safe, plus))
    finsi
  suivant
retourner joindre(r, "&")

fonction WLX_VAL_URL(v)
  si type(v) = "logique"
    retourner sisinon(v, "True", "False")
  finsi
retourner STR(v)

fonction PARSE_QSL(qs, o)
  && liste de tuples (clef, valeur) ; keep_blank_values
  locale garder = WLX_OPT(o, "keep_blank_values", faux)
  locale r = WLX_LISTE({})
  si qs = nul ou qs = ""
    retourner r
  finsi
  pour chaque morceau dans decouper(remplacertexte(qs, ";", "&"), "&")
    si morceau <> ""
      locale p = position("=", morceau)
      locale k = morceau, v = ""
      si p > 0
        k = gauche(morceau, p - 1)
        v = souschaine(morceau, p + 1)
      finsi
      si v <> "" ou garder
        inserer(r, TUPLE(UNQUOTE(k, vrai), UNQUOTE(v, vrai)))
      finsi
    finsi
  suivant
retourner r

fonction PARSE_QS(qs, o)
  && dictionnaire clef → liste de valeurs
  locale r = WLX_DICT({})
  pour chaque p dans PARSE_QSL(qs, o)
    si r[p[1]] = nul
      ecrirebrut(r, p[1], WLX_LISTE({}))
    finsi
    inserer(r[p[1]], p[2])
  suivant
retourner r

&& ------------------------------------------------------------------ urlparse / urlsplit

fonction URLSPLIT(u, schema_defaut)
  && SplitResult(scheme, netloc, path, query, fragment)
  locale r = URL_DECOMPOSER(u, schema_defaut)
  r.params = nul
retourner WLX_OBJ("parse", {_P = r, _SPLIT = vrai})

fonction URLPARSE(u, schema_defaut)
  && ParseResult(scheme, netloc, path, params, query, fragment)
  locale r = URL_DECOMPOSER(u, schema_defaut)
  locale p = position(";", r.path)
  si p > 0 et non contient(r.path, "/") ou p > 0 et position("/", souschaine(r.path, p)) = 0
    r.params = souschaine(r.path, p + 1)
    r.path = gauche(r.path, p - 1)
  sinon
    r.params = ""
  finsi
retourner WLX_OBJ("parse", {_P = r, _SPLIT = faux})

fonction URL_DECOMPOSER(u, schema_defaut)
  u = rogner(STR(u ou ""))
  locale r = {scheme = schema_defaut ou "", netloc = "", path = "", query = "", fragment = ""}
  locale p = position("#", u)
  si p > 0
    r.fragment = souschaine(u, p + 1)
    u = gauche(u, p - 1)
  finsi
  p = position("?", u)
  si p > 0
    r.query = souschaine(u, p + 1)
    u = gauche(u, p - 1)
  finsi
  && schéma : lettres, chiffres, + - . avant « : »
  p = position(":", u)
  si p > 1
    locale sch = gauche(u, p - 1)
    locale ok = vrai
    pour chaque c dans caracteres(sch)
      si non contient("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+-.", c)
        ok = faux
      finsi
    suivant
    si ok et contient("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", gauche(sch, 1))
      r.scheme = minuscule(sch)
      u = souschaine(u, p + 1)
    finsi
  finsi
  si commencepar(u, "//")
    u = souschaine(u, 3)
    locale q = position("/", u)
    si q > 0
      r.netloc = gauche(u, q - 1)
      u = souschaine(u, q)
    sinon
      r.netloc = u
      u = ""
    finsi
  finsi
  r.path = u
retourner r

fonction PARSE_P(t, nom)
retourner lirebrut(t, "_P")[nom]

fonction PARSE_SCHEME(t)
retourner PARSE_P(t, "SCHEME")

fonction PARSE_NETLOC(t)
retourner PARSE_P(t, "NETLOC")

fonction PARSE_PATH(t)
retourner PARSE_P(t, "PATH")

fonction PARSE_PARAMS(t)
retourner PARSE_P(t, "PARAMS")

fonction PARSE_QUERY(t)
retourner PARSE_P(t, "QUERY")

fonction PARSE_FRAGMENT(t)
retourner PARSE_P(t, "FRAGMENT")

fonction PARSE_HOTE_PORT(t)
  && {userinfo, hote, port}
  locale n = PARSE_NETLOC(t)
  locale info = nul
  locale p = 0
  pour i = #n a 1 pas -1
    si souschaine(n, i, 1) = "@"
      p = i
      sortir
    finsi
  suivant
  si p > 0
    info = gauche(n, p - 1)
    n = souschaine(n, p + 1)
  finsi
  locale hote = n, port = nul
  si commencepar(n, "[")
    locale f = position("]", n)
    hote = souschaine(n, 2, f - 2)
    si souschaine(n, f + 1, 1) = ":"
      port = souschaine(n, f + 2)
    finsi
  sinon
    locale q = position(":", n)
    si q > 0
      hote = gauche(n, q - 1)
      port = souschaine(n, q + 1)
    finsi
  finsi
retourner {info = info, hote = hote, port = port}

fonction PARSE_HOSTNAME(t)
  locale h = PARSE_HOTE_PORT(t).hote
  si h = ""
    retourner nul
  finsi
retourner minuscule(h)

fonction PARSE_PORT(t)
  locale p = PARSE_HOTE_PORT(t).port
  si p = nul ou p = ""
    retourner nul
  finsi
  locale n = nombre(p)
  si n = nul ou n < 0 ou n > 65535 ou contient(p, ".")
    erreur WLX_EXCEPTION("ValueError", "Port could not be cast to integer value as " + REPR(p))
  finsi
retourner n

fonction PARSE_USERNAME(t)
  locale i = PARSE_HOTE_PORT(t).info
  si i = nul
    retourner nul
  finsi
  locale p = position(":", i)
  si p > 0
    retourner gauche(i, p - 1)
  finsi
retourner i

fonction PARSE_PASSWORD(t)
  locale i = PARSE_HOTE_PORT(t).info
  si i = nul ou position(":", i) = 0
    retourner nul
  finsi
retourner souschaine(i, position(":", i) + 1)

fonction PARSE_GETURL(t)
  si lirebrut(t, "_SPLIT")
    retourner URLUNSPLIT(t)
  finsi
retourner URLUNPARSE(t)

fonction PARSE_INDEX_NUM(t, k)
  && accès positionnel p[1]… (comme un tuple, à partir de 1)
  si type(k) = "nombre"
    locale noms = sisinon(lirebrut(t, "_SPLIT"), {"SCHEME", "NETLOC", "PATH", "QUERY", "FRAGMENT"}, {"SCHEME", "NETLOC", "PATH", "PARAMS", "QUERY", "FRAGMENT"})
    si noms[k] <> nul
      retourner PARSE_P(t, noms[k])
    finsi
  finsi
retourner nul

fonction PARSE_REPLACE(t, o)
  && p._replace(path = "/x", query = "a=1")
  locale p = copier(lirebrut(t, "_P"))
  pour chaque k, v dans o
    p[majuscule(k)] = v
  suivant
retourner WLX_OBJ("parse", {_P = p, _SPLIT = lirebrut(t, "_SPLIT")})

fonction PARSE_REPR(t)
  locale nom = sisinon(lirebrut(t, "_SPLIT"), "SplitResult", "ParseResult")
  locale champs = sisinon(lirebrut(t, "_SPLIT"), {"scheme", "netloc", "path", "query", "fragment"}, {"scheme", "netloc", "path", "params", "query", "fragment"})
  locale l = {}
  pour chaque c dans champs
    inserer(l, c + "=" + REPR(PARSE_P(t, majuscule(c))))
  suivant
retourner nom + "(" + joindre(l, ", ") + ")"

fonction URLUNPARSE(t)
  && urlunparse : ParseResult ou liste {scheme, netloc, path, params, query, fragment}
  locale p = WLX_URL_PARTIES(t, faux)
  locale chemin = p.path
  si p.params <> nul et p.params <> ""
    chemin = chemin + ";" + p.params
  finsi
retourner WLX_URL_ASSEMBLER(p.scheme, p.netloc, chemin, p.query, p.fragment)

fonction URLUNSPLIT(t)
  locale p = WLX_URL_PARTIES(t, vrai)
retourner WLX_URL_ASSEMBLER(p.scheme, p.netloc, p.path, p.query, p.fragment)

fonction WLX_URL_PARTIES(t, split)
  si WLX_EST(t, "parse")
    retourner lirebrut(t, "_P")
  finsi
  si split
    retourner {scheme = t[1] ou "", netloc = t[2] ou "", path = t[3] ou "", query = t[4] ou "", fragment = t[5] ou ""}
  finsi
retourner {scheme = t[1] ou "", netloc = t[2] ou "", path = t[3] ou "", params = t[4] ou "", query = t[5] ou "", fragment = t[6] ou ""}

fonction WLX_URL_ASSEMBLER(scheme, netloc, chemin, query, fragment)
  locale u = ""
  si scheme <> nul et scheme <> ""
    u = scheme + ":"
  finsi
  si (netloc <> nul et netloc <> "") ou (scheme = "http" ou scheme = "https" ou scheme = "ftp" ou scheme = "file")
    si netloc <> nul et netloc <> "" ou scheme = "file"
      u = u + "//" + (netloc ou "")
      si chemin <> "" et non commencepar(chemin, "/")
        chemin = "/" + chemin
      finsi
    finsi
  finsi
  u = u + chemin
  si query <> nul et query <> ""
    u = u + "?" + query
  finsi
  si fragment <> nul et fragment <> ""
    u = u + "#" + fragment
  finsi
retourner u

fonction URLDEFRAG(u)
  locale p = position("#", u)
  si p = 0
    retourner TUPLE(u, "")
  finsi
retourner TUPLE(gauche(u, p - 1), souschaine(u, p + 1))

fonction URLJOIN(base_, ref, fragments)
  && urljoin (RFC 3986, section 5.2)
  si base_ = nul ou base_ = ""
    retourner ref
  finsi
  si ref = nul ou ref = ""
    retourner base_
  finsi
  locale b = URL_DECOMPOSER(base_)
  locale r = URL_DECOMPOSER(ref)
  si r.scheme <> "" et r.scheme <> b.scheme
    retourner ref
  finsi
  locale t = {scheme = b.scheme, netloc = "", path = "", query = "", fragment = r.fragment}
  si r.netloc <> "" ou commencepar(rogner(ref), "//")
    t.netloc = r.netloc
    t.path = URL_POINTS(r.path)
    t.query = r.query
  sinon
    t.netloc = b.netloc
    si r.path = ""
      t.path = b.path
      t.query = sisinon(position("?", ref) > 0, r.query, b.query)
    sinon
      si commencepar(r.path, "/")
        t.path = URL_POINTS(r.path)
      sinon
        locale bp = b.path
        si b.netloc <> "" et bp = ""
          bp = "/"
        finsi
        locale dernier = 0
        pour i = #bp a 1 pas -1
          si souschaine(bp, i, 1) = "/"
            dernier = i
            sortir
          finsi
        suivant
        t.path = URL_POINTS(gauche(bp, dernier) + r.path)
      finsi
      t.query = r.query
    finsi
  finsi
retourner WLX_URL_ASSEMBLER(t.scheme, t.netloc, t.path, t.query, t.fragment)

fonction URL_POINTS(chemin)
  && supprime les segments « . » et « .. »
  si non contient(chemin, ".")
    retourner chemin
  finsi
  locale segs = decouper(chemin, "/")
  locale sortie = {}
  pour i = 1 a #segs
    locale s = segs[i]
    si s = ".."
      si #sortie > 1 ou (#sortie = 1 et sortie[1] <> "")
        retirer(sortie)
      finsi
      si i = #segs
        inserer(sortie, "")
      finsi
    sinonsi s = "."
      si i = #segs
        inserer(sortie, "")
      finsi
    sinon
      inserer(sortie, s)
    finsi
  suivant
  locale r = joindre(sortie, "/")
  si commencepar(chemin, "/") et non commencepar(r, "/")
    r = "/" + r
  finsi
retourner r

fonction REQUOTE_URI(u)
  && requote_uri : encode ce qui doit l'être sans toucher aux %XX existants
  locale garder = "!#$%&'()*+,/:;=?@[]~"
  locale r = {}
  pour chaque b dans binaire.octets(u)
    locale c = car(b)
    si b < 128 et b > 32 et (contient("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._", c) ou contient(garder, c))
      inserer(r, c)
    sinon
      inserer(r, "%" + WLX_HEX(b, 2))
    finsi
  suivant
retourner joindre(r, "")
