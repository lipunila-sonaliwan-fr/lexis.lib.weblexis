&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : noyau — état global, objets à métatables, affichage façon Python, utilitaires
&&   (dictionnaire insensible à la casse, tuples, base64, MD5, dates HTTP, conversions de jeux de caractères)

procedure WLX_INIT
  WLX = {}
  WLX.capture = nul
  WLX.rx = {}
  WLX.m = {}
  WLX.p = {}
  WLX.s = {}
  WLX.cle = {}
  WLX.ecr = {}
  WLX.repr = {}
  WLX.mt = {}
  WLX.none = {}
  WLX.compteur = 0
  WLX.pools = {}
  WLX.serveurs = {}
  fixermetatable(WLX.none, {__tostring = @WLX_NONE_TEXTE})
  pour chaque c dans {"tuple", "cidict", "regex", "match", "parse", "reponse", "session", "requete", "prepa", "jar", "cookie", "exception", "adaptateur", "retry", "mock", "auth", "flux", "tag", "chaine", "soupstrainer", "css", "formatter", "dammit", "temps", "fichier"}
    WLX_CLASSE(c)
  suivant
  WLX.mt_dict = {}
  WLX.mt_dict.__index = @WLX_DICT_INDEX
  WLX.mt_dict.__tostring = @REPR
  WLX.mt_dict.classe = "dict"
  WLX.mt_liste = {}
  WLX.mt_liste.__tostring = @REPR
  WLX.mt_liste.classe = "list"
  WLX_METHODES()
retourner

procedure WLX_CLASSE(c)
  WLX.m[c] = {}
  WLX.p[c] = {}
  WLX.s[c] = {}
  locale mt = {}
  mt.__index = @WLX_INDEX
  mt.__newindex = @WLX_NOUVEL
  mt.__tostring = @WLX_TOSTRING
  mt.classe = c
  WLX.mt[c] = mt
retourner

fonction WLX_NONE_TEXTE(v)
retourner "None"

fonction ISNONE(v)
retourner v = nul ou v = WLX.none

&& ------------------------------------------------------------------ objets

fonction WLX_OBJ(c, champs)
  && la classe est portée par la métatable : la table ne contient que ses données
retourner fixermetatable(champs, WLX.mt[c])

fonction WLX_CLASSE_DE(v)
  si type(v) <> "table"
    retourner nul
  finsi
  locale mt = obtenirmetatable(v)
  si mt = nul
    retourner nul
  finsi
retourner mt.classe

fonction WLX_EST(v, c)
retourner WLX_CLASSE_DE(v) = c

fonction WLX_INDEX(t, k)
  locale c = obtenirmetatable(t).classe
  si type(k) = "chaine"
    si commencepar(k, "_")
      retourner WLX.m[c][k]
    finsi
    si k = majuscule(k)
      locale m = WLX.m[c][k]
      si m <> nul
        retourner m
      finsi
      locale p = WLX.p[c][k]
      si p <> nul
        retourner appeler(p, t)
      finsi
    finsi
  finsi
  locale f = WLX.cle[c]
  si f <> nul
    retourner appeler(f, t, k)
  finsi
retourner nul

procedure WLX_NOUVEL(t, k, v)
  locale c = obtenirmetatable(t).classe
  si type(k) = "chaine"
    si commencepar(k, "_")
      ecrirebrut(t, k, v)
      retourner
    finsi
    si k = majuscule(k)
      locale s = WLX.s[c][k]
      si s <> nul
        appeler(s, t, v)
        retourner
      finsi
    finsi
  finsi
  locale f = WLX.ecr[c]
  si f <> nul
    appeler(f, t, k, v)
    retourner
  finsi
  ecrirebrut(t, k, v)
retourner

fonction WLX_TOSTRING(t)
  locale c = obtenirmetatable(t).classe
  si c = "exception"
    retourner lirebrut(t, "_TYPE") + ": " + lirebrut(t, "_MESSAGE")
  finsi
  locale f = WLX.repr[c]
  si f <> nul
    retourner appeler(f, t)
  finsi
retourner "<" + c + ">"

procedure WLX_M(c, noms, f)
  && inscrit une méthode sous un ou plusieurs noms (séparés par des espaces)
  pour chaque n dans decouper(noms, " ")
    si n <> ""
      WLX.m[c][majuscule(n)] = f
    finsi
  suivant
retourner

procedure WLX_P(c, noms, f)
  pour chaque n dans decouper(noms, " ")
    si n <> ""
      WLX.p[c][majuscule(n)] = f
    finsi
  suivant
retourner

procedure WLX_S(c, noms, f)
  pour chaque n dans decouper(noms, " ")
    si n <> ""
      WLX.s[c][majuscule(n)] = f
    finsi
  suivant
retourner

&& ------------------------------------------------------------------ dictionnaires, listes, tuples

fonction WLX_DICT(t)
  && dictionnaire Python : clefs exactes, accès par point insensible à la casse
retourner fixermetatable(t ou {}, WLX.mt_dict)

fonction WLX_LISTE(t)
  && liste Python (s'affiche [] même vide)
retourner fixermetatable(t ou {}, WLX.mt_liste)

fonction WLX_DICT_INDEX(t, k)
  si type(k) <> "chaine"
    retourner nul
  finsi
  locale ku = majuscule(k)
  pour chaque cle, v dans t
    si type(cle) = "chaine" et majuscule(cle) = ku
      retourner v
    finsi
  suivant
retourner nul

fonction DICT(t)
  && dict(...) : copie d'un dictionnaire (ou d'une liste de paires)
  locale r = WLX_DICT({})
  si t = nul
    retourner r
  finsi
  si WLX_EST_LISTE(t) et #t > 0 et type(t[1]) = "table"
    pour chaque p dans t
      r[p[1]] = p[2]
    suivant
    retourner r
  finsi
  pour chaque k, v dans WLX_ITEMS_BRUTS(t)
    r[k] = v
  suivant
retourner r

fonction LIST(t)
  locale r = WLX_LISTE({})
  pour chaque v dans t ou {}
    inserer(r, v)
  suivant
retourner r

fonction TUPLE(a, b, c, d, e, f)
  locale v = {a, b, c, d, e, f}
retourner TUPLE_LISTE(v)

fonction TUPLE_LISTE(l)
  locale t = WLX_OBJ("tuple", {})
  pour chaque v dans l
    ecrirebrut(t, #t + 1, v)
  suivant
retourner t

fonction WLX_EST_LISTE(t)
  && vrai si la table n'a qu'une partie liste
  si type(t) <> "table"
    retourner faux
  finsi
  locale c = WLX_CLASSE_DE(t)
  si c = "list" ou c = "tuple"
    retourner vrai
  finsi
  si c <> nul
    retourner faux
  finsi
  locale n = 0
  pour chaque k, v dans t
    si type(k) <> "nombre"
      retourner faux
    finsi
    n += 1
  suivant
retourner n > 0 et n = #t

fonction WLX_ITEMS_BRUTS(t)
  && paires clef/valeur d'une table (sans le champ interne _CLASSE)
  locale r = {}
  pour chaque k, v dans t
    si k <> "_CLASSE"
      r[k] = v
    finsi
  suivant
retourner r

fonction WLX_PAIRES(t)
  && liste de paires {clef, valeur} : dictionnaire, liste de tuples ou CaseInsensitiveDict
  locale r = {}
  si t = nul
    retourner r
  finsi
  si WLX_EST(t, "cidict")
    pour chaque k dans lirebrut(t, "_K")
      inserer(r, {k, lirebrut(t, "_V")[minuscule(k)]})
    suivant
    retourner r
  finsi
  si WLX_EST(t, "jar")
    pour chaque c dans lirebrut(t, "_COOKIES")
      inserer(r, {c.name, c.value})
    suivant
    retourner r
  finsi
  si WLX_EST_LISTE(t)
    pour chaque p dans t
      inserer(r, {p[1], p[2]})
    suivant
    retourner r
  finsi
  pour chaque k, v dans t
    si k <> "_CLASSE"
      inserer(r, {k, v})
    finsi
  suivant
retourner r

fonction WLX_REPETER(v, n)
  locale r = {}
  pour i = 1 a n
    r[i] = v
  suivant
retourner r

fonction WLX_OPT(o, nom, defaut)
  && option d'une table d'options (clef insensible à la casse)
  si type(o) <> "table"
    retourner defaut
  finsi
  locale v = o[majuscule(nom)]
  si v = nul
    v = o[nom]
  finsi
  si v = nul
    retourner defaut
  finsi
retourner v

fonction WLX_A_OPT(o, nom)
  si type(o) <> "table"
    retourner faux
  finsi
retourner o[majuscule(nom)] <> nul ou o[nom] <> nul

fonction WLX_EST_OPTIONS(t)
  && une table d'options : clefs non numériques, pas d'objet
  si type(t) <> "table" ou WLX_CLASSE_DE(t) <> nul
    retourner faux
  finsi
  pour chaque k, v dans t
    si type(k) = "nombre"
      retourner faux
    finsi
  suivant
retourner vrai

&& ------------------------------------------------------------------ CaseInsensitiveDict

fonction CASEINSENSITIVEDICT(t)
  locale d = WLX_OBJ("cidict", {_K = {}, _V = {}})
  si type(t) = "table" et WLX_CLASSE_DE(t) = nul
    t = WLX_CLES(t, "titre")
  finsi
  pour chaque p dans WLX_PAIRES(t)
    CID_SET(d, p[1], p[2])
  suivant
retourner d

procedure CID_SET(d, k, v)
  locale kl = minuscule(k)
  locale vs = lirebrut(d, "_V")
  locale ks = lirebrut(d, "_K")
  si v = nul
    si vs[kl] <> nul
      vs[kl] = nul
      pour i = 1 a #ks
        si minuscule(ks[i]) = kl
          retirer(ks, i)
          sortir
        finsi
      suivant
    finsi
    retourner
  finsi
  si vs[kl] = nul
    inserer(ks, k)
  sinon
    pour i = 1 a #ks
      si minuscule(ks[i]) = kl
        ks[i] = k
        sortir
      finsi
    suivant
  finsi
  vs[kl] = v
retourner

fonction CID_GET(d, k, defaut)
  locale v = lirebrut(d, "_V")[minuscule(k)]
  si v = nul
    retourner defaut
  finsi
retourner v

fonction CID_CLE(d, k)
retourner lirebrut(d, "_V")[minuscule(chaine(k))]

procedure CID_ECR(d, k, v)
  CID_SET(d, chaine(k), v)
retourner

fonction CID_ITEMS(d)
  locale r = WLX_LISTE({})
  pour chaque k dans lirebrut(d, "_K")
    inserer(r, TUPLE(k, lirebrut(d, "_V")[minuscule(k)]))
  suivant
retourner r

fonction CID_KEYS(d)
retourner WLX_LISTE(copier(lirebrut(d, "_K")))

fonction CID_VALUES(d)
  locale r = WLX_LISTE({})
  pour chaque k dans lirebrut(d, "_K")
    inserer(r, lirebrut(d, "_V")[minuscule(k)])
  suivant
retourner r

fonction CID_LOWER_ITEMS(d)
  locale r = WLX_LISTE({})
  pour chaque k dans lirebrut(d, "_K")
    inserer(r, TUPLE(minuscule(k), lirebrut(d, "_V")[minuscule(k)]))
  suivant
retourner r

fonction CID_COPY(d)
retourner CASEINSENSITIVEDICT(d)

fonction CID_UPDATE(d, t)
  pour chaque p dans WLX_PAIRES(t)
    CID_SET(d, p[1], p[2])
  suivant
retourner d

fonction CID_POP(d, k, defaut)
  locale v = CID_GET(d, k, defaut)
  CID_SET(d, k, nul)
retourner v

fonction CID_CONTAINS(d, k)
retourner lirebrut(d, "_V")[minuscule(k)] <> nul

fonction CID_SETDEFAULT(d, k, v)
  si non CID_CONTAINS(d, k)
    CID_SET(d, k, v)
  finsi
retourner CID_GET(d, k)

fonction CID_LEN(d)
retourner #lirebrut(d, "_K")

fonction CID_DICT(d)
  locale r = WLX_DICT({})
  pour chaque k dans lirebrut(d, "_K")
    r[k] = lirebrut(d, "_V")[minuscule(k)]
  suivant
retourner r

fonction CID_REPR(d)
  locale l = {}
  pour chaque k dans lirebrut(d, "_K")
    inserer(l, REPR(k) + ": " + REPR(lirebrut(d, "_V")[minuscule(k)]))
  suivant
retourner "{" + joindre(l, ", ") + "}"

&& ------------------------------------------------------------------ affichage façon Python

fonction REPR(v)
  && repr() de Python
  si v = nul ou v = WLX.none
    retourner "None"
  finsi
  locale ty = type(v)
  si ty = "logique"
    retourner sisinon(v, "True", "False")
  finsi
  si ty = "nombre"
    retourner WLX_NOMBRE_TEXTE(v)
  finsi
  si ty = "chaine"
    retourner WLX_CHAINE_REPR(v)
  finsi
  si ty = "procedure"
    retourner "<function " + minuscule(chaine(v)) + ">"
  finsi
  si ty <> "table"
    retourner chaine(v)
  finsi
  locale c = WLX_CLASSE_DE(v)
  si c = "tuple"
    locale l = {}
    pour chaque x dans v
      inserer(l, REPR(x))
    suivant
    si #l = 1
      retourner "(" + l[1] + ",)"
    finsi
    retourner "(" + joindre(l, ", ") + ")"
  finsi
  si c = "chaine"
    retourner WLX_CHAINE_REPR(lirebrut(v, "_S"))
  finsi
  si c <> nul et c <> "dict" et c <> "list"
    locale f = WLX.repr[c]
    si f <> nul
      retourner appeler(f, v)
    finsi
    retourner "<" + c + ">"
  finsi
  si c = "list" ou (c = nul et WLX_EST_LISTE(v))
    locale l = {}
    pour chaque x dans v
      inserer(l, REPR(x))
    suivant
    retourner "[" + joindre(l, ", ") + "]"
  finsi
  locale l = {}
  pour chaque k, x dans v
    si k <> "_CLASSE"
      inserer(l, REPR(k) + ": " + REPR(x))
    finsi
  suivant
retourner "{" + joindre(l, ", ") + "}"

fonction STR(v)
  && str() de Python
  si type(v) = "chaine"
    retourner v
  finsi
  si WLX_EST(v, "chaine")
    retourner lirebrut(v, "_S")
  finsi
  si WLX_EST(v, "tag")
    retourner TAG_DECODE(v)
  finsi
  si WLX_EST(v, "exception")
    retourner lirebrut(v, "_MESSAGE")
  finsi
retourner REPR(v)

fonction WLX_NOMBRE_TEXTE(v)
  si v <> v
    retourner "nan"
  finsi
  si v = 1e308 * 10
    retourner "inf"
  finsi
  si v = -1e308 * 10
    retourner "-inf"
  finsi
retourner chaine(v)

fonction WLX_CHAINE_REPR(s)
  si non WLX_EST_UTF8(s)
    retourner WLX_OCTETS_REPR(s)
  finsi
  locale q = "'"
  si contient(s, "'") et non contient(s, '"')
    q = '"'
  finsi
  locale r = {}
  pour chaque c dans caracteres(s)
    locale n = code(c)
    si c = "\\"
      inserer(r, "\\\\")
    sinonsi c = q
      inserer(r, "\\" + q)
    sinonsi n = 10
      inserer(r, "\\n")
    sinonsi n = 13
      inserer(r, "\\r")
    sinonsi n = 9
      inserer(r, "\\t")
    sinonsi n < 32 ou n = 127
      inserer(r, "\\x" + minuscule(WLX_HEX(n, 2)))
    sinonsi n = 160
      inserer(r, "\\xa0")
    sinon
      inserer(r, c)
    finsi
  suivant
retourner q + joindre(r, "") + q

fonction WLX_OCTETS_REPR(s)
  && repr de bytes : b'...' avec \xNN
  locale r = {}
  pour chaque b dans binaire.octets(s)
    si b = 92
      inserer(r, "\\\\")
    sinonsi b = 39
      inserer(r, "\\'")
    sinonsi b = 10
      inserer(r, "\\n")
    sinonsi b = 13
      inserer(r, "\\r")
    sinonsi b = 9
      inserer(r, "\\t")
    sinonsi b >= 32 et b < 127
      inserer(r, car(b))
    sinon
      inserer(r, "\\x" + minuscule(WLX_HEX(b, 2)))
    finsi
  suivant
retourner "b'" + joindre(r, "") + "'"

fonction WLX_HEX(n, chiffres)
  locale h = "0123456789ABCDEF"
  locale r = ""
  tantque n > 0 ou #r < (chiffres ou 1)
    r = souschaine(h, n % 16 + 1, 1) + r
    n = entier(n / 16)
  fintantque
retourner r

procedure PRINT(a, b, c, d, e, f, g, h, i_, j, k, l_)
  && print() de Python : les valeurs séparées par une espace (str de chacune), jusqu'à 12 valeurs
  locale vs = {a, b, c, d, e, f, g, h, i_, j, k, l_}
  locale n = 0
  pour i = 1 a 12
    si vs[i] <> nul
      n = i
    finsi
  suivant
  locale l = {}
  pour i = 1 a n
    inserer(l, STR(vs[i]))
  suivant
  WLX_SORTIR(joindre(l, " "))
retourner

procedure PPRINT(v, largeur)
  && pprint.pprint : dictionnaires et listes sur plusieurs lignes s'ils dépassent la largeur
  WLX_SORTIR(PFORMAT(v, largeur))
retourner

fonction PFORMAT(v, largeur, retrait)
  && pprint.pformat : clefs triées, une entrée par ligne au-delà de la largeur (80)
  largeur = largeur ou 80
  retrait = retrait ou 0
  locale r = PREPR(v)
  si #r + retrait <= largeur ou type(v) <> "table"
    retourner r
  finsi
  locale c = WLX_CLASSE_DE(v)
  si c <> nul et c <> "dict" et c <> "list"
    retourner r
  finsi
  locale l = {}
  si c = "list" ou (c = nul et WLX_EST_LISTE(v))
    pour chaque x dans v
      inserer(l, PFORMAT(x, largeur, retrait + 1))
    suivant
    retourner "[" + joindre(l, "," + car(10) + espace(retrait + 1)) + "]"
  finsi
  pour chaque k dans WLX_CLES_TRIEES(v)
    locale kr = REPR(k) + ": "
    inserer(l, kr + PFORMAT(v[k], largeur, retrait + 1 + #kr))
  suivant
retourner "{" + joindre(l, "," + car(10) + espace(retrait + 1)) + "}"

fonction WLX_CLES_TRIEES(v)
  locale ks = {}
  pour chaque k, x dans v
    inserer(ks, k)
  suivant
  trier(ks, @JSON_CLE_AVANT)
retourner ks

fonction PREPR(v)
  && repr avec les clefs des dictionnaires triées (comme pprint)
  si type(v) <> "table" ou v = WLX.none
    retourner REPR(v)
  finsi
  locale c = WLX_CLASSE_DE(v)
  si c <> nul et c <> "dict" et c <> "list"
    retourner REPR(v)
  finsi
  locale l = {}
  si c = "list" ou (c = nul et WLX_EST_LISTE(v))
    pour chaque x dans v
      inserer(l, PREPR(x))
    suivant
    retourner "[" + joindre(l, ", ") + "]"
  finsi
  pour chaque k dans WLX_CLES_TRIEES(v)
    inserer(l, REPR(k) + ": " + PREPR(v[k]))
  suivant
retourner "{" + joindre(l, ", ") + "}"

procedure WLX_SORTIR(s)
  si WLX.capture <> nul
    inserer(WLX.capture, s)
  sinon
    ? s
  finsi
retourner

procedure CAPTURE_DEBUT
  WLX.capture = {}
retourner

fonction CAPTURE_FIN()
  locale l = WLX.capture ou {}
  WLX.capture = nul
retourner joindre(l, car(10))

&& ------------------------------------------------------------------ octets et textes

fonction WLX_LONGUEUR(s)
  && longueur en octets
retourner binaire.longueur(s)

fonction WLX_EST_UTF8(s)
  && vrai si les octets forment de l'UTF-8 valide
  locale o = binaire.octets(s)
  locale n = #o
  locale i = 1
  tantque i <= n
    locale b = o[i]
    si b < 128
      i += 1
    sinon
      locale k = 0
      si b >= 194 et b <= 223
        k = 1
      sinonsi b >= 224 et b <= 239
        k = 2
      sinonsi b >= 240 et b <= 244
        k = 3
      sinon
        retourner faux
      finsi
      si i + k > n
        retourner faux
      finsi
      pour j = 1 a k
        si o[i + j] < 128 ou o[i + j] > 191
          retourner faux
        finsi
      suivant
      i += k + 1
    finsi
  fintantque
retourner vrai

fonction WLX_CP1252()
  si WLX.cp1252 = nul
    WLX.cp1252 = {8364, 129, 8218, 402, 8222, 8230, 8224, 8225, 710, 8240, 352, 8249, 338, 141, 381, 143, 144, 8216, 8217, 8220, 8221, 8226, 8211, 8212, 732, 8482, 353, 8250, 339, 157, 382, 376}
  finsi
retourner WLX.cp1252

fonction WLX_DECODER(s, enc)
  && octets → texte (UTF-8 en interne) selon l'encodage
  si s = nul
    retourner ""
  finsi
  enc = minuscule(remplacertexte(enc ou "utf-8", "_", "-"))
  si enc = "utf-8" ou enc = "utf8" ou enc = "ascii" ou enc = "us-ascii"
    si WLX_EST_UTF8(s)
      retourner s
    finsi
    retourner WLX_UTF8_REMPLACER(s)
  finsi
  locale cp = enc = "windows-1252" ou enc = "cp1252"
  si cp ou enc = "iso-8859-1" ou enc = "latin-1" ou enc = "latin1" ou enc = "iso8859-1" ou enc = "l1" ou enc = "iso-8859-15"
    locale t = WLX_CP1252()
    locale r = {}
    pour chaque b dans binaire.octets(s)
      si b < 128
        inserer(r, car(b))
      sinonsi cp et b < 160
        inserer(r, car(t[b - 127]))
      sinon
        inserer(r, car(b))
      finsi
    suivant
    retourner joindre(r, "")
  finsi
  && encodage inconnu : UTF-8 assaini
retourner WLX_DECODER(s, "utf-8")

fonction WLX_UTF8_REMPLACER(s)
  && UTF-8 avec octets invalides remplacés par U+FFFD
  locale o = binaire.octets(s)
  locale r = {}
  locale n = #o
  locale i = 1
  tantque i <= n
    locale b = o[i]
    si b < 128
      inserer(r, car(b))
      i += 1
    sinon
      locale k = sisinon(b >= 194 et b <= 223, 1, sisinon(b >= 224 et b <= 239, 2, sisinon(b >= 240 et b <= 244, 3, 0)))
      locale ok = k > 0 et i + k <= n
      si ok
        pour j = 1 a k
          si o[i + j] < 128 ou o[i + j] > 191
            ok = faux
          finsi
        suivant
      finsi
      si ok
        inserer(r, binaire.extraire(s, i, k + 1))
        i += k + 1
      sinon
        inserer(r, car(65533))
        i += 1
      finsi
    finsi
  fintantque
retourner joindre(r, "")

fonction WLX_ENCODER(s, enc)
  && texte → octets dans l'encodage demandé (latin-1 / cp1252 : ? pour les caractères absents)
  enc = minuscule(enc ou "utf-8")
  si enc = "utf-8" ou enc = "utf8"
    retourner s
  finsi
  locale t = WLX_CP1252()
  locale r = {}
  pour chaque c dans caracteres(s)
    locale n = code(c)
    si n < 256
      inserer(r, n)
    sinon
      locale trouve_ = 0
      pour i = 1 a #t
        si t[i] = n
          trouve_ = 127 + i
        finsi
      suivant
      inserer(r, sisinon(trouve_ > 0, trouve_, 63))
    finsi
  suivant
retourner binaire.depuisoctets(r)

&& ------------------------------------------------------------------ base64

fonction B64ENCODE(s, url_)
  && base64 (url_ = vrai : alphabet « URL » - _)
  locale a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" + sisinon(url_, "-_", "+/")
  locale cs = caracteres(a)
  locale o = binaire.octets(s)
  locale r = {}
  locale i = 1
  tantque i <= #o
    locale b1 = o[i], b2 = o[i + 1], b3 = o[i + 2]
    locale n = b1 * 65536 + (b2 ou 0) * 256 + (b3 ou 0)
    inserer(r, cs[entier(n / 262144) + 1])
    inserer(r, cs[entier(n / 4096) % 64 + 1])
    inserer(r, sisinon(b2 = nul, "=", cs[entier(n / 64) % 64 + 1]))
    inserer(r, sisinon(b3 = nul, "=", cs[n % 64 + 1]))
    i += 3
  fintantque
retourner joindre(r, "")

fonction B64DECODE(s)
  locale a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  locale v = {}
  pour i = 1 a 64
    v[souschaine(a, i, 1)] = i - 1
  suivant
  v["-"] = 62
  v["_"] = 63
  locale bits = 0, nb = 0
  locale r = {}
  pour chaque c dans caracteres(s)
    locale x = v[c]
    si x <> nul
      bits = bits * 64 + x
      nb += 6
      si nb >= 8
        nb -= 8
        locale p = 2 ^ nb
        inserer(r, entier(bits / p))
        bits = bits % p
      finsi
    finsi
  suivant
retourner binaire.depuisoctets(r)

&& ------------------------------------------------------------------ MD5 (authentification Digest)

fonction MD5(s)
  && empreinte MD5 en hexadécimal minuscule
  locale KT = {}
  pour i = 0 a 63
    KT[i + 1] = entier(abs(sin(i + 1)) * 4294967296)
  suivant
  locale DEC = {7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21}
  locale o = binaire.octets(s)
  locale lg = #o
  inserer(o, 128)
  tantque #o % 64 <> 56
    inserer(o, 0)
  fintantque
  locale bits = lg * 8
  pour i = 0 a 7
    inserer(o, entier(bits / (2 ^ (8 * i))) % 256)
  suivant
  locale M32 = 4294967295
  locale a0 = 1732584193, b0 = 4023233417, c0 = 2562383102, d0 = 271733878
  locale bloc = 0
  tantque bloc * 64 < #o
    locale vx = {}
    pour j = 0 a 15
      locale p = bloc * 64 + j * 4
      vx[j + 1] = o[p + 1] + o[p + 2] * 256 + o[p + 3] * 65536 + o[p + 4] * 16777216
    suivant
    locale va = a0, vb = b0, vc = c0, vd = d0
    pour i = 0 a 63
      locale vf = 0, g = 0
      si i < 16
        vf = binaire.ou(binaire.et(vb, vc), binaire.et(binaire.non(vb, 32), vd))
        g = i
      sinonsi i < 32
        vf = binaire.ou(binaire.et(vd, vb), binaire.et(binaire.non(vd, 32), vc))
        g = (5 * i + 1) % 16
      sinonsi i < 48
        vf = binaire.oux(vb, vc, vd)
        g = (3 * i + 5) % 16
      sinon
        vf = binaire.oux(vc, binaire.ou(vb, binaire.non(vd, 32)))
        g = (7 * i) % 16
      finsi
      vf = binaire.et(vf + va + KT[i + 1] + vx[g + 1], M32)
      va = vd
      vd = vc
      vc = vb
      locale sh = DEC[i + 1]
      locale rot = binaire.et(binaire.ou(binaire.decaler(vf, sh), binaire.decaler(vf, sh - 32)), M32)
      vb = binaire.et(vb + rot, M32)
    suivant
    a0 = binaire.et(a0 + va, M32)
    b0 = binaire.et(b0 + vb, M32)
    c0 = binaire.et(c0 + vc, M32)
    d0 = binaire.et(d0 + vd, M32)
    bloc += 1
  fintantque
  locale hexa = ""
  pour chaque w dans {a0, b0, c0, d0}
    pour i = 0 a 3
      hexa = hexa + minuscule(WLX_HEX(entier(w / (2 ^ (8 * i))) % 256, 2))
    suivant
  suivant
retourner hexa

fonction SHA256(s)
retourner minuscule(hachage(s))

&& ------------------------------------------------------------------ dates HTTP

fonction WLX_JOURS_CIVILS(a, m, j)
  && jours depuis le 1970-01-01
  locale y = a - sisinon(m <= 2, 1, 0)
  locale ere = plancher(y / 400)
  locale yoe = y - ere * 400
  locale mp = (m + 9) % 12
  locale doy = entier((153 * mp + 2) / 5) + j - 1
  locale doe = yoe * 365 + entier(yoe / 4) - entier(yoe / 100) + doy
retourner ere * 146097 + doe - 719468

fonction WLX_CIVIL(jours)
  locale z = jours + 719468
  locale ere = plancher(z / 146097)
  locale doe = z - ere * 146097
  locale yoe = entier((doe - entier(doe / 1460) + entier(doe / 36524) - entier(doe / 146096)) / 365)
  locale y = yoe + ere * 400
  locale doy = doe - (365 * yoe + entier(yoe / 4) - entier(yoe / 100))
  locale mp = entier((5 * doy + 2) / 153)
  locale j = doy - entier((153 * mp + 2) / 5) + 1
  locale m = sisinon(mp < 10, mp + 3, mp - 9)
retourner {sisinon(m <= 2, y + 1, y), m, j}

fonction FORMATDATE(t)
  && email.utils.formatdate(usegmt=True) : « Wed, 21 Oct 2015 07:28:00 GMT »
  t = entier(t ou horodatage())
  locale jours = plancher(t / 86400)
  locale s = t - jours * 86400
  locale c = WLX_CIVIL(jours)
  locale jn = {"Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed"}
  locale mn = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}
  locale js = jn[(jours % 7) + 1]
retourner js + ", " + WLX_ZERO(c[3]) + " " + mn[c[2]] + " " + c[1] + " " + WLX_ZERO(entier(s / 3600)) + ":" + WLX_ZERO(entier(s / 60) % 60) + ":" + WLX_ZERO(s % 60) + " GMT"

fonction WLX_ZERO(n)
retourner sisinon(n < 10, "0" + n, "" + n)

fonction PARSEDATE(s)
  && date HTTP (RFC 1123, RFC 850 ou asctime) → secondes Unix, nul si illisible
  si s = nul
    retourner nul
  finsi
  locale mn = {JAN = 1, FEB = 2, MAR = 3, APR = 4, MAY = 5, JUN = 6, JUL = 7, AUG = 8, SEP = 9, OCT = 10, NOV = 11, DEC = 12}
  locale mots = {}
  locale cour = ""
  pour chaque c dans caracteres(s + " ")
    si c = " " ou c = "," ou c = "-"
      si cour <> ""
        inserer(mots, cour)
      finsi
      cour = ""
    sinon
      cour = cour + c
    finsi
  suivant
  locale a = nul, m = nul, j = nul, hms = nul
  pour chaque w dans mots
    si contient(w, ":")
      hms = decouper(w, ":")
    sinonsi mn[majuscule(gauche(w, 3))] <> nul et #w >= 3 et nombre(w) = nul
      m = mn[majuscule(gauche(w, 3))]
    sinonsi nombre(w) <> nul
      locale n = nombre(w)
      si j = nul et n <= 31 et #w <= 2
        j = n
      sinon
        a = n
      finsi
    finsi
  suivant
  si a = nul ou m = nul ou j = nul
    retourner nul
  finsi
  si a < 70
    a += 2000
  sinonsi a < 100
    a += 1900
  finsi
  locale sec = 0
  si hms <> nul
    sec = (nombre(hms[1]) ou 0) * 3600 + (nombre(hms[2]) ou 0) * 60 + (nombre(hms[3]) ou 0)
  finsi
retourner WLX_JOURS_CIVILS(a, m, j) * 86400 + sec

fonction WLX_ALEA_HEX(n)
  locale r = ""
  pour i = 1 a n
    r = r + souschaine("0123456789abcdef", aleatoire(16), 1)
  suivant
retourner r

fonction WLX_REMPLACER_TOUT(s, paires)
  pour chaque p dans paires
    s = remplacertexte(s, p[1], p[2])
  suivant
retourner s

fonction WLX_ESPACE(c)
retourner c = " " ou c = car(9) ou c = car(10) ou c = car(13) ou c = car(12)

fonction STRIP(s, cars)
  && str.strip() (espaces ASCII et Unicode) ou des caractères donnés
  si s = nul
    retourner ""
  finsi
  locale cs = caracteres(s)
  locale d = 1, f = #cs
  tantque d <= f et WLX_A_RETIRER(cs[d], cars)
    d += 1
  fintantque
  tantque f >= d et WLX_A_RETIRER(cs[f], cars)
    f -= 1
  fintantque
  si d = 1 et f = #cs
    retourner s
  finsi
  locale r = {}
  pour i = d a f
    inserer(r, cs[i])
  suivant
retourner joindre(r, "")

fonction WLX_A_RETIRER(c, cars)
  si cars <> nul
    retourner contient(cars, c)
  finsi
  locale n = code(c)
retourner n = 32 ou (n >= 9 et n <= 13) ou n = 160 ou n = 8239 ou n = 12288 ou (n >= 8192 et n <= 8202) ou n = 133 ou n = 28 ou n = 29 ou n = 30 ou n = 31

fonction WLX_EST_BLANC(s)
  pour chaque c dans caracteres(s)
    si non WLX_A_RETIRER(c, nul)
      retourner faux
    finsi
  suivant
retourner vrai

&& ------------------------------------------------------------------ petites fonctions Python

fonction DICT_KEYS(d)
  && list(d.keys()) : clefs d'un dictionnaire (ou d'un CaseInsensitiveDict)
  si WLX_EST(d, "cidict")
    retourner CID_KEYS(d)
  finsi
  locale r = WLX_LISTE({})
  pour chaque k, v dans d
    inserer(r, k)
  suivant
retourner r

fonction DICT_VALUES(d)
  si WLX_EST(d, "cidict")
    retourner CID_VALUES(d)
  finsi
  locale r = WLX_LISTE({})
  pour chaque k, v dans d
    inserer(r, v)
  suivant
retourner r

fonction DICT_ITEMS(d)
  si WLX_EST(d, "cidict")
    retourner CID_ITEMS(d)
  finsi
  locale r = WLX_LISTE({})
  pour chaque k, v dans d
    inserer(r, TUPLE(k, v))
  suivant
retourner r

fonction LEN(x)
  && len() : caractères d'un texte, éléments d'une liste, clefs d'un dictionnaire, enfants d'une balise
  si type(x) = "chaine"
    retourner #x
  finsi
  si WLX_EST(x, "tag")
    retourner #lirebrut(x, "_ENFANTS")
  finsi
  si WLX_EST(x, "cidict")
    retourner CID_LEN(x)
  finsi
  si WLX_EST(x, "chaine")
    retourner #lirebrut(x, "_S")
  finsi
retourner nbelements(x)

fonction INT(x)
  && int() : texte ou nombre → entier
  si type(x) = "chaine"
    locale n = nombre(rogner(x))
    si n = nul
      erreur WLX_EXCEPTION("ValueError", "invalid literal for int() with base 10: " + REPR(x))
    finsi
    retourner entier(n)
  finsi
retourner entier(x)

fonction FLOAT(x)
  si type(x) = "chaine"
    locale n = nombre(remplacertexte(rogner(x), ",", "."))
    si n = nul
      erreur WLX_EXCEPTION("ValueError", "could not convert string to float: " + REPR(x))
    finsi
    retourner n
  finsi
retourner x

fonction SORTED(l, inverse)
  locale r = WLX_LISTE({})
  pour chaque x dans l
    inserer(r, x)
  suivant
  trier(r, sisinon(inverse, @WLX_APRES, @WLX_AVANT))
retourner r

fonction WLX_AVANT(a, b)
retourner a < b

fonction WLX_APRES(a, b)
retourner a > b

fonction GUNZIP(s)
retourner archive.gunzip(s)

fonction GZIP(s)
retourner archive.gzip(s)

fonction ENUMERATE(l, debut)
  && liste de tuples (i, x), i à partir de 0 (ou de debut)
  locale r = WLX_LISTE({})
  locale i = debut ou 0
  pour chaque x dans l
    inserer(r, TUPLE(i, x))
    i += 1
  suivant
retourner r

fonction LJUST(s, n, c)
  && str.ljust : complète à droite jusqu'à n caractères
  s = STR(s)
  si #s >= n
    retourner s
  finsi
retourner s + repliquer(c ou " ", n - #s)

fonction RJUST(s, n, c)
  s = STR(s)
  si #s >= n
    retourner s
  finsi
retourner repliquer(c ou " ", n - #s) + s

fonction ENCODE(s, enc)
  && "texte".encode(enc) : octets
retourner WLX_ENCODER(STR(s), enc ou "utf-8")

fonction DECODE(s, enc)
  && b"…".decode(enc) : texte
retourner WLX_DECODER(s, enc ou "utf-8")

fonction DATE_ISO(t)
  && secondes Unix → « AAAA-MM-JJ » (UTC)
  locale c = WLX_CIVIL(plancher(t / 86400))
retourner c[1] + "-" + WLX_ZERO(c[2]) + "-" + WLX_ZERO(c[3])
