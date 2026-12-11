&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : l'API de BeautifulSoup — BeautifulSoup, Tag, NavigableString, navigation,
&&   recherche (find, find_all…), modification de l'arbre

&& ------------------------------------------------------------------ création

fonction BEAUTIFULSOUP(markup, features, o)
  && BeautifulSoup(markup, "html.parser" | "lxml" | "html5lib" | "xml", {from_encoding, parse_only, …})
  si type(features) = "table" et o = nul
    o = features
    features = WLX_OPT(o, "features", nul)
  finsi
  locale mode = BS_MODE(features ou "html.parser")
  locale soupe = WLX_OBJ("tag", {})
  soupe._NOM = "[document]"
  soupe._ATTRS = {}
  soupe._ENFANTS = {}
  soupe._CACHE = vrai
  soupe._EST_SOUPE = vrai
  soupe._XML = mode = "xml"
  soupe._MODE = mode
  soupe._FEATURES = features ou "html.parser"
  soupe._SOUPE = soupe
  locale texte_ = markup
  si WLX_EST(markup, "reponse")
    texte_ = RESP_P_CONTENT(markup)
  sinonsi WLX_EST(markup, "fichier")
    texte_ = lirebrut(markup, "_DONNEES")
  sinonsi WLX_EST(markup, "chaine")
    texte_ = lirebrut(markup, "_S")
  sinonsi WLX_EST(markup, "tag")
    texte_ = TAG_DECODE(markup)
  sinonsi markup = nul
    texte_ = ""
  finsi
  texte_ = STR(texte_)
  locale dec = BS_DECODER_MARKUP(texte_, WLX_OPT(o, "from_encoding", nul))
  soupe._ORIG_ENC = dec.encodage
  BS_ANALYSER(soupe, dec.texte, mode)
  locale filtre = WLX_OPT(o, "parse_only", nul)
  si filtre <> nul
    BS_APPLIQUER_STRAINER(soupe, filtre)
  finsi
retourner soupe

fonction BS_MODE(f)
  locale fl = minuscule(STR(f))
  si fl = "xml" ou fl = "lxml-xml" ou fl = "lxml-xml-parser"
    retourner "xml"
  finsi
  si fl = "lxml" ou fl = "html5lib" ou fl = "html5"
    retourner "html5"
  finsi
  si fl = "html.parser" ou fl = "html" ou fl = ""
    retourner "html"
  finsi
  erreur WLX_EXCEPTION("FeatureNotFound", "Couldn't find a tree builder with the features you requested: " + STR(f) + ". Do you need to install a parser library?")
retourner nul

fonction BS_DECODER_MARKUP(s, enc)
  && octets → texte : encodage donné, UTF-8, sinon <meta charset> / déclaration XML, sinon Windows-1252
  si commencepar(s, car(65279))
    s = souschaine(s, 2)
  finsi
  si enc <> nul
    retourner {texte = WLX_DECODER(s, enc), encodage = minuscule(enc)}
  finsi
  si WLX_EST_UTF8(s)
    retourner {texte = s, encodage = nul}
  finsi
  locale declare = BS_CHARSET_DECLARE(s)
  si declare <> nul
    retourner {texte = WLX_DECODER(s, declare), encodage = declare}
  finsi
retourner {texte = WLX_DECODER(s, "windows-1252"), encodage = "windows-1252"}

fonction BS_CHARSET_DECLARE(s)
  && charset annoncé dans les 2 000 premiers octets (meta ou déclaration XML)
  locale tete = minuscule(WLX_DECODER(binaire.extraire(s, 1, 2000), "latin-1"))
  pour chaque m dans {"charset=", "encoding="}
    locale p = position(m, tete)
    si p > 0
      locale reste = souschaine(tete, p + #m)
      locale r = ""
      pour chaque c dans caracteres(reste)
        si c = '"' ou c = "'"
          si r <> ""
            sortir
          finsi
        sinonsi contient("abcdefghijklmnopqrstuvwxyz0123456789-_", c)
          r = r + c
        sinon
          sortir
        finsi
      suivant
      si r <> ""
        retourner r
      finsi
    finsi
  suivant
retourner nul

fonction UNICODEDAMMIT(s, encodages)
  && UnicodeDammit(octets) : .unicode_markup, .original_encoding
  locale r = nul
  pour chaque e dans encodages ou {}
    si r = nul et (minuscule(e) <> "utf-8" ou WLX_EST_UTF8(s))
      r = {texte = WLX_DECODER(s, e), encodage = minuscule(e)}
    finsi
  suivant
  si r = nul
    r = BS_DECODER_MARKUP(s, nul)
    si r.encodage = nul
      r.encodage = sisinon(WLX_DETECTER_ENCODAGE(s) = "ascii", "ascii", "utf-8")
    finsi
  finsi
retourner WLX_OBJ("dammit", {UNICODE_MARKUP = r.texte, ORIGINAL_ENCODING = r.encodage, MARKUP = s})

fonction BS_NOUVEAU_TAG(soupe, nom, attrs, prefixe, parent_)
  locale t = WLX_OBJ("tag", {})
  t._NOM = nom
  t._ATTRS = attrs ou {}
  t._ENFANTS = {}
  t._PARENT = parent_
  t._SOUPE = soupe
  t._PREFIXE = prefixe
retourner t

fonction BS_NOUVELLE_CHAINE(s, genre, parent_)
retourner WLX_OBJ("chaine", {_S = s, _GENRE = genre ou "NavigableString", _PARENT = parent_})

fonction NAVIGABLESTRING(s)
retourner BS_NOUVELLE_CHAINE(STR(s), "NavigableString", nul)

fonction COMMENT(s)
retourner BS_NOUVELLE_CHAINE(STR(s), "Comment", nul)

fonction CDATA(s)
retourner BS_NOUVELLE_CHAINE(STR(s), "CData", nul)

fonction DOCTYPE(s)
retourner BS_NOUVELLE_CHAINE(STR(s), "Doctype", nul)

fonction DOCTYPE_FOR_NAME_AND_IDS(nom, pub_id, sys_id)
  locale v = nom ou ""
  si pub_id <> nul
    v = v + ' PUBLIC "' + pub_id + '"'
    si sys_id <> nul
      v = v + ' "' + sys_id + '"'
    finsi
  sinonsi sys_id <> nul
    v = v + ' SYSTEM "' + sys_id + '"'
  finsi
retourner DOCTYPE(v)

fonction BS_NEW_TAG(soupe, nom, o, a3)
  && soupe:new_tag("a", {href = "…", string = "texte", attrs = {…}})
  si type(o) = "chaine" et type(a3) = "table"
    o = a3
  finsi
  locale attrs = {}
  locale texte_ = nul
  si type(o) = "table"
    pour chaque k, v dans o
      locale kk = BS_CLE_ATTR(k)
      si kk = "string"
        texte_ = v
      sinonsi kk = "attrs"
        pour chaque k2, v2 dans v
          ecrirebrut(attrs, BS_CLE_ATTR(k2), v2)
        suivant
      sinonsi kk <> "namespace" et kk <> "nsprefix"
        ecrirebrut(attrs, kk, v)
      finsi
    suivant
  finsi
  locale prefixe = WLX_OPT(o, "nsprefix", nul)
  si lirebrut(soupe, "_XML") et contient(nom, ":")
    prefixe = gauche(nom, position(":", nom) - 1)
    nom = souschaine(nom, position(":", nom) + 1)
  finsi
  locale t = BS_NOUVEAU_TAG(soupe, nom, attrs, prefixe, nul)
  si non lirebrut(soupe, "_XML") et BS_VIDES()[nom]
    t._VIDE = vrai
  finsi
  si lirebrut(soupe, "_XML")
    t._VIDE = vrai
  finsi
  si texte_ <> nul
    TAG_APPEND(t, texte_)
  finsi
retourner t

fonction BS_CLE_ATTR(k)
  si type(k) = "chaine" et k = majuscule(k) et k <> minuscule(k)
    k = minuscule(k)
  finsi
  si k = "class_"
    k = "class"
  finsi
retourner k

fonction BS_NEW_STRING(soupe, s, genre)
  && soupe:new_string("texte", "Comment")
  si type(genre) = "procedure"
    retourner appeler(genre, s)
  finsi
retourner BS_NOUVELLE_CHAINE(STR(s), genre ou "NavigableString", nul)

&& ------------------------------------------------------------------ propriétés de base

fonction TAG_P_NAME(t)
  locale n = lirebrut(t, "_NOM")
  si n = nul
    retourner WLX.none
  finsi
retourner n

procedure TAG_S_NAME(t, v)
  ecrirebrut(t, "_NOM", v)
retourner

fonction TAG_P_ATTRS(t)
  locale a = lirebrut(t, "_ATTRS")
  si obtenirmetatable(a) = nul
    fixermetatable(a, WLX.mt_dict)
  finsi
retourner a

procedure TAG_S_ATTRS(t, v)
  locale a = {}
  pour chaque k, x dans v ou {}
    ecrirebrut(a, BS_CLE_ATTR(k), x)
  suivant
  ecrirebrut(t, "_ATTRS", a)
retourner

fonction TAG_P_CONTENTS(t)
  locale l = WLX_LISTE({})
  pour chaque c dans lirebrut(t, "_ENFANTS") ou {}
    inserer(l, c)
  suivant
retourner l

fonction TAG_P_PREFIX(t)
retourner lirebrut(t, "_PREFIXE") ou WLX.none

fonction TAG_P_HIDDEN(t)
retourner lirebrut(t, "_CACHE") = vrai

fonction TAG_P_SOURCELINE(t)
retourner lirebrut(t, "_LIGNE") ou WLX.none

fonction TAG_P_SOURCEPOS(t)
retourner lirebrut(t, "_COL") ou WLX.none

fonction TAG_P_IS_EMPTY_ELEMENT(t)
retourner #lirebrut(t, "_ENFANTS") = 0 et lirebrut(t, "_VIDE") = vrai

fonction TAG_P_CAN_BE_EMPTY_ELEMENT(t)
retourner lirebrut(t, "_VIDE") = vrai

fonction TAG_P_IS_XML(t)
  locale s = lirebrut(t, "_SOUPE")
retourner s <> nul et lirebrut(s, "_XML") = vrai

fonction TAG_P_ORIGINAL_ENCODING(t)
retourner lirebrut(t, "_ORIG_ENC") ou WLX.none

fonction TAG_P_BUILDER(t)
retourner lirebrut(t, "_FEATURES") ou WLX.none

fonction TAG_P_DECOMPOSED(t)
retourner lirebrut(t, "_DETRUIT") = vrai

fonction CH_P_NAME(c)
retourner WLX.none

fonction CH_P_TYPE(c)
retourner lirebrut(c, "_GENRE")

fonction TAG_LEN(t)
retourner #lirebrut(t, "_ENFANTS")

&& ------------------------------------------------------------------ attributs

fonction TAG_CLE(t, k)
  && t["href"] : attribut ; t.b (clef en capitales) : première balise <b> descendante
  si type(k) = "nombre"
    retourner nul
  finsi
  si type(k) <> "chaine"
    retourner nul
  finsi
  si k = majuscule(k) et k <> minuscule(k)
    locale a = lirebrut(t, "_ATTRS")[k]
    si a <> nul
      retourner a
    finsi
    locale f = TAG_FIND(t, minuscule(k))
    si f = WLX.none et TAG_P_IS_XML(t)
      && XML : nom de balise insensible à la casse pour l'accès par point
      pour chaque d dans BS_DESCENDANTS(t)
        si WLX_EST(d, "tag") et majuscule(lirebrut(d, "_NOM")) = k
          retourner d
        finsi
      suivant
    finsi
    si f = WLX.none
      retourner nul
    finsi
    retourner f
  finsi
retourner lirebrut(t, "_ATTRS")[k]

procedure TAG_ECR(t, k, v)
  && t["href"] = "…" ; t["href"] = nul supprime l'attribut
  locale a = lirebrut(t, "_ATTRS")
  si v = nul
    && suppression en gardant l'ordre des autres attributs
    locale a2 = {}
    pour chaque kk, vv dans a
      si kk <> k
        ecrirebrut(a2, kk, vv)
      finsi
    suivant
    ecrirebrut(t, "_ATTRS", a2)
    retourner
  finsi
  si type(v) = "table" et WLX_CLASSE_DE(v) = nul
    v = WLX_LISTE(v)
  finsi
  ecrirebrut(a, k, v)
retourner

fonction TAG_GET(t, k, defaut)
  locale v = lirebrut(t, "_ATTRS")[BS_CLE_ATTR(k)]
  si v = nul
    si defaut = nul
      retourner WLX.none
    finsi
    retourner defaut
  finsi
retourner v

fonction TAG_GET_ATTRIBUTE_LIST(t, k, defaut)
  locale v = lirebrut(t, "_ATTRS")[BS_CLE_ATTR(k)] ou defaut
  si v = nul
    retourner WLX_LISTE({})
  finsi
  si type(v) = "table"
    retourner v
  finsi
retourner WLX_LISTE({v})

fonction TAG_HAS_ATTR(t, k)
retourner lirebrut(t, "_ATTRS")[BS_CLE_ATTR(k)] <> nul

&& ------------------------------------------------------------------ navigation

fonction BS_ENFANTS(x)
  si WLX_EST(x, "tag")
    retourner lirebrut(x, "_ENFANTS")
  finsi
retourner {}

fonction BS_INDEX_DANS(x)
  && position (1…) dans le parent, 0 si détaché
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    retourner 0
  finsi
  locale l = lirebrut(p, "_ENFANTS")
  pour i = 1 a #l
    si l[i] = x
      retourner i
    finsi
  suivant
retourner 0

fonction TAG_P_PARENT(x)
retourner lirebrut(x, "_PARENT") ou WLX.none

fonction TAG_P_PARENTS(x)
  locale r = WLX_LISTE({})
  locale p = lirebrut(x, "_PARENT")
  tantque p <> nul
    inserer(r, p)
    p = lirebrut(p, "_PARENT")
  fintantque
retourner r

fonction TAG_P_CHILDREN(t)
retourner TAG_P_CONTENTS(t)

fonction BS_DESCENDANTS(t)
  && parcours en profondeur (ordre du document), sans récursion
  locale r = {}
  locale pile = {}
  locale e = BS_ENFANTS(t)
  pour i = #e a 1 pas -1
    inserer(pile, e[i])
  suivant
  tantque #pile > 0
    locale x = retirer(pile)
    inserer(r, x)
    si WLX_EST(x, "tag")
      locale ee = lirebrut(x, "_ENFANTS")
      pour i = #ee a 1 pas -1
        inserer(pile, ee[i])
      suivant
    finsi
  fintantque
retourner r

fonction TAG_P_DESCENDANTS(t)
retourner WLX_LISTE(BS_DESCENDANTS(t))

fonction TAG_P_NEXT_SIBLING(x)
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    retourner WLX.none
  finsi
  locale i = BS_INDEX_DANS(x)
retourner lirebrut(p, "_ENFANTS")[i + 1] ou WLX.none

fonction TAG_P_PREVIOUS_SIBLING(x)
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    retourner WLX.none
  finsi
  locale i = BS_INDEX_DANS(x)
  si i <= 1
    retourner WLX.none
  finsi
retourner lirebrut(p, "_ENFANTS")[i - 1]

fonction TAG_P_NEXT_SIBLINGS(x)
  locale r = WLX_LISTE({})
  locale p = lirebrut(x, "_PARENT")
  si p <> nul
    locale l = lirebrut(p, "_ENFANTS")
    pour i = BS_INDEX_DANS(x) + 1 a #l
      inserer(r, l[i])
    suivant
  finsi
retourner r

fonction TAG_P_PREVIOUS_SIBLINGS(x)
  locale r = WLX_LISTE({})
  locale p = lirebrut(x, "_PARENT")
  si p <> nul
    locale l = lirebrut(p, "_ENFANTS")
    pour i = BS_INDEX_DANS(x) - 1 a 1 pas -1
      inserer(r, l[i])
    suivant
  finsi
retourner r

fonction BS_RACINE(x)
  locale r = x
  tantque lirebrut(r, "_PARENT") <> nul
    r = lirebrut(r, "_PARENT")
  fintantque
retourner r

fonction BS_ORDRE(x)
  && {liste du document, position de x}
  locale rac = BS_RACINE(x)
  locale l = {rac}
  pour chaque d dans BS_DESCENDANTS(rac)
    inserer(l, d)
  suivant
  locale pos_ = 0
  pour i = 1 a #l
    si l[i] = x
      pos_ = i
      sortir
    finsi
  suivant
retourner {l = l, pos = pos_}

fonction TAG_P_NEXT_ELEMENT(x)
  && élément suivant dans l'ordre d'analyse (le premier enfant d'une balise)
  si WLX_EST(x, "tag") et #lirebrut(x, "_ENFANTS") > 0
    retourner lirebrut(x, "_ENFANTS")[1]
  finsi
  locale n = x
  tantque n <> nul
    locale s = TAG_P_NEXT_SIBLING(n)
    si s <> WLX.none
      retourner s
    finsi
    n = lirebrut(n, "_PARENT")
  fintantque
retourner WLX.none

fonction TAG_P_PREVIOUS_ELEMENT(x)
  locale s = TAG_P_PREVIOUS_SIBLING(x)
  si s = WLX.none
    retourner lirebrut(x, "_PARENT") ou WLX.none
  finsi
  && dernier descendant du frère précédent
  tantque WLX_EST(s, "tag") et #lirebrut(s, "_ENFANTS") > 0
    locale e = lirebrut(s, "_ENFANTS")
    s = e[#e]
  fintantque
retourner s

fonction TAG_P_NEXT_ELEMENTS(x)
  locale o = BS_ORDRE(x)
  locale r = WLX_LISTE({})
  pour i = o.pos + 1 a #o.l
    inserer(r, o.l[i])
  suivant
retourner r

fonction TAG_P_PREVIOUS_ELEMENTS(x)
  locale o = BS_ORDRE(x)
  locale r = WLX_LISTE({})
  pour i = o.pos - 1 a 1 pas -1
    inserer(r, o.l[i])
  suivant
retourner r

&& ------------------------------------------------------------------ textes

fonction BS_TYPES_INTERESSANTS(t)
  locale c = BS_STRING_CONTAINER(lirebrut(t, "_NOM"))
  si c <> nul et non TAG_P_IS_XML(t)
    retourner {c}
  finsi
retourner {"NavigableString", "CData"}

fonction BS_TOUTES_CHAINES(t, epurer, types)
  && _all_strings : chaînes des descendants, des genres retenus
  locale r = WLX_LISTE({})
  si WLX_EST(t, "chaine")
    locale s = lirebrut(t, "_S")
    si epurer
      s = STRIP(s)
    finsi
    si s <> "" ou non epurer
      inserer(r, s)
    finsi
    retourner r
  finsi
  si types = nul
    types = BS_TYPES_INTERESSANTS(t)
  sinonsi type(types) = "chaine"
    types = {types}
  finsi
  pour chaque d dans BS_DESCENDANTS(t)
    si WLX_EST(d, "chaine") et contient(types, lirebrut(d, "_GENRE"))
      locale s = lirebrut(d, "_S")
      si epurer
        s = STRIP(s)
        si s <> ""
          inserer(r, s)
        finsi
      sinon
        inserer(r, s)
      finsi
    finsi
  suivant
retourner r

fonction TAG_GET_TEXT(t, separateur, epurer, types)
  && get_text(separator = "", epurer = faux) ; get_text({separator, epurer, types})
  si type(separateur) = "table"
    epurer = WLX_OPT(separateur, "strip", faux)
    types = WLX_OPT(separateur, "types", nul)
    separateur = WLX_OPT(separateur, "separator", "")
  sinonsi type(epurer) = "table"
    types = WLX_OPT(epurer, "types", nul)
    epurer = WLX_OPT(epurer, "strip", faux)
  finsi
retourner joindre(BS_TOUTES_CHAINES(t, epurer = vrai, types), separateur ou "")

fonction TAG_P_TEXT(t)
retourner TAG_GET_TEXT(t)

fonction TAG_P_STRINGS(t)
retourner BS_TOUTES_CHAINES(t, faux)

fonction TAG_P_STRIPPED_STRINGS(t)
retourner BS_TOUTES_CHAINES(t, vrai)

fonction TAG_P_STRING(t)
  && .string : l'unique chaîne (ou la chaîne de l'unique enfant), sinon None
  si WLX_EST(t, "chaine")
    retourner t
  finsi
  locale e = lirebrut(t, "_ENFANTS")
  si #e <> 1
    retourner WLX.none
  finsi
  si WLX_EST(e[1], "chaine")
    retourner e[1]
  finsi
retourner TAG_P_STRING(e[1])

procedure TAG_S_STRING(t, v)
  TAG_CLEAR(t)
  TAG_APPEND(t, v)
retourner

&& ------------------------------------------------------------------ filtres (find_all)

fonction BS_OPTIONS_RECHERCHE(a1, a2, a3, a4)
  && arguments de find_all(name, attrs, recursive, string, limit, **kwargs) → {nom, attrs, texte, recursif, limite}
  locale o = {recursif = vrai, attrs = {}}
  locale kws = {}
  si WLX_EST_KWARGS(a1)
    inserer(kws, a1)
    si WLX_EST_KWARGS(a2)
      inserer(kws, a2)
    finsi
  sinon
    o.nom = a1
    si type(a2) = "chaine" ou WLX_EST(a2, "regex") ou type(a2) = "procedure" ou a2 = vrai
      o.attrs["class"] = a2
    sinonsi WLX_EST_KWARGS(a2) et BS_SONT_OPTIONS(a2)
      inserer(kws, a2)
    sinonsi type(a2) = "table" et WLX_CLASSE_DE(a2) = nul
      pour chaque k, v dans a2
        o.attrs[BS_CLE_ATTR(k)] = v
      suivant
    finsi
  finsi
  pour chaque x dans {a3, a4}
    si type(x) = "logique"
      o.recursif = x
    sinonsi WLX_EST_KWARGS(x)
      inserer(kws, x)
    finsi
  suivant
  pour chaque kw dans kws
    pour chaque k, v dans kw
      locale kk = BS_CLE_ATTR(k)
      si kk = "name"
        o.nom = v
      sinonsi kk = "attrs"
        pour chaque k2, v2 dans v
          o.attrs[BS_CLE_ATTR(k2)] = v2
        suivant
      sinonsi kk = "recursive"
        o.recursif = v
      sinonsi kk = "string" ou kk = "text"
        o.texte = v
      sinonsi kk = "limit"
        o.limite = v
      sinon
        o.attrs[kk] = v
      finsi
    suivant
  suivant
retourner o

fonction BS_SONT_OPTIONS(t)
  && find_all("a", {limit = 2}) : des options nommées (clefs en capitales) plutôt qu'un dictionnaire d'attributs
  pour chaque k, v dans t
    si type(k) = "chaine" et k <> majuscule(k)
      retourner faux
    finsi
  suivant
retourner vrai

fonction WLX_EST_KWARGS(t)
  && table d'options nommées (clefs non numériques, pas un objet, pas une liste)
  si type(t) <> "table" ou WLX_CLASSE_DE(t) <> nul
    retourner faux
  finsi
  locale n = 0
  pour chaque k, v dans t
    si type(k) = "nombre"
      retourner faux
    finsi
    n += 1
  suivant
retourner n > 0

fonction BS_TEXTE_CORRESPOND(f, s, noeud)
  && filtre de texte : chaîne exacte, vrai, regex, liste, procédure (qui reçoit la NavigableString)
  si type(f) = "procedure" et noeud <> nul
    locale r0 = appeler(f, noeud)
    retourner r0 <> nul et r0 <> faux et r0 <> WLX.none
  finsi
  si f = nul
    retourner vrai
  finsi
  si f = vrai
    retourner s <> nul
  finsi
  si s = nul
    retourner f = faux ou f = WLX.none
  finsi
  si f = faux ou f = WLX.none
    retourner faux
  finsi
  si type(f) = "chaine"
    retourner s = f
  finsi
  si WLX_EST(f, "regex")
    retourner RE_SEARCH(f, s) <> nul
  finsi
  si type(f) = "procedure"
    locale r = appeler(f, s)
    retourner r <> nul et r <> faux et r <> WLX.none
  finsi
  si type(f) = "table"
    pour chaque x dans f
      si BS_TEXTE_CORRESPOND(x, s, noeud)
        retourner vrai
      finsi
    suivant
    retourner faux
  finsi
retourner STR(f) = s

fonction BS_ATTR_CORRESPOND(f, v)
  && v : valeur de l'attribut (texte, liste pour class…, nul si absent)
  si f = vrai
    retourner v <> nul
  finsi
  si f = faux ou f = WLX.none
    retourner v = nul
  finsi
  si type(f) = "procedure"
    si type(v) = "table"
      pour chaque x dans v
        locale r = appeler(f, x)
        si r <> nul et r <> faux et r <> WLX.none
          retourner vrai
        finsi
      suivant
      retourner faux
    finsi
    locale r = appeler(f, v ou WLX.none)
    retourner r <> nul et r <> faux et r <> WLX.none
  finsi
  si v = nul
    retourner faux
  finsi
  si type(f) = "table" et WLX_CLASSE_DE(f) = nul
    pour chaque x dans f
      si BS_ATTR_CORRESPOND(x, v)
        retourner vrai
      finsi
    suivant
    retourner faux
  finsi
  si type(v) = "table"
    && attribut à valeurs multiples : un des mots, ou la valeur entière
    pour chaque x dans v
      si BS_TEXTE_CORRESPOND(f, x)
        retourner vrai
      finsi
    suivant
    retourner BS_TEXTE_CORRESPOND(f, joindre(v, " "))
  finsi
retourner BS_TEXTE_CORRESPOND(f, STR(v))

fonction BS_NOM_CORRESPOND(f, t)
  si f = nul ou f = vrai
    retourner vrai
  finsi
  locale n = lirebrut(t, "_NOM")
  locale p = lirebrut(t, "_PREFIXE")
  si type(f) = "chaine"
    si f = n
      retourner vrai
    finsi
    retourner p <> nul et f = p + ":" + n
  finsi
  si type(f) = "procedure"
    locale r = appeler(f, t)
    retourner r <> nul et r <> faux et r <> WLX.none
  finsi
  si WLX_EST(f, "regex")
    retourner RE_SEARCH(f, n) <> nul
  finsi
  si type(f) = "table"
    pour chaque x dans f
      si BS_NOM_CORRESPOND(x, t)
        retourner vrai
      finsi
    suivant
  finsi
retourner faux

fonction BS_CORRESPOND(o, x)
  && x correspond-il au filtre ? (balise, ou chaîne si seul « string » est donné)
  si WLX_EST(x, "chaine")
    si o.nom <> nul ou nbelements(o.attrs) > 0 ou o.texte = nul
      retourner faux
    finsi
    retourner BS_TEXTE_CORRESPOND(o.texte, lirebrut(x, "_S"), x)
  finsi
  si non WLX_EST(x, "tag")
    retourner faux
  finsi
  si o.nom = nul et nbelements(o.attrs) = 0 et o.texte <> nul
    retourner faux
  finsi
  si non BS_NOM_CORRESPOND(o.nom, x)
    retourner faux
  finsi
  locale a = lirebrut(x, "_ATTRS")
  pour chaque k, f dans o.attrs
    si non BS_ATTR_CORRESPOND(f, a[k])
      retourner faux
    finsi
  suivant
  si o.texte <> nul
    locale s = TAG_P_STRING(x)
    si s = WLX.none
      retourner faux
    finsi
    retourner BS_TEXTE_CORRESPOND(o.texte, lirebrut(s, "_S"), s)
  finsi
retourner vrai

fonction BS_FILTRER(liste, o)
  locale r = WLX_LISTE({})
  pour chaque x dans liste
    si BS_CORRESPOND(o, x)
      inserer(r, x)
      si o.limite <> nul et o.limite > 0 et #r >= o.limite
        sortir
      finsi
    finsi
  suivant
retourner r

fonction TAG_FIND_ALL(t, a1, a2, a3, a4)
  && find_all(nom, attrs, recursive, string, limit, …) ; t("a") fait de même
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3, a4)
  locale source = nul
  si o.recursif = faux
    source = BS_ENFANTS(t)
  sinon
    source = BS_DESCENDANTS(t)
  finsi
retourner BS_FILTRER(source, o)

fonction TAG_FIND(t, a1, a2, a3, a4)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3, a4)
  o.limite = 1
  locale source = nul
  si o.recursif = faux
    source = BS_ENFANTS(t)
  sinon
    source = BS_DESCENDANTS(t)
  finsi
retourner BS_PREMIER(BS_FILTRER(source, o))

fonction TAG_APPEL(t, a1, a2, a3, a4)
retourner TAG_FIND_ALL(t, a1, a2, a3, a4)

fonction BS_PREMIER(l)
  si #l = 0
    retourner WLX.none
  finsi
retourner l[1]

fonction TAG_FIND_PARENTS(x, a1, a2, a3)
retourner BS_FILTRER(TAG_P_PARENTS(x), BS_OPTIONS_RECHERCHE(a1, a2, a3))

fonction TAG_FIND_PARENT(x, a1, a2, a3)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3)
  o.limite = 1
retourner BS_PREMIER(BS_FILTRER(TAG_P_PARENTS(x), o))

fonction TAG_FIND_NEXT_SIBLINGS(x, a1, a2, a3)
retourner BS_FILTRER(TAG_P_NEXT_SIBLINGS(x), BS_OPTIONS_RECHERCHE(a1, a2, a3))

fonction TAG_FIND_NEXT_SIBLING(x, a1, a2, a3)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3)
  o.limite = 1
retourner BS_PREMIER(BS_FILTRER(TAG_P_NEXT_SIBLINGS(x), o))

fonction TAG_FIND_PREVIOUS_SIBLINGS(x, a1, a2, a3)
retourner BS_FILTRER(TAG_P_PREVIOUS_SIBLINGS(x), BS_OPTIONS_RECHERCHE(a1, a2, a3))

fonction TAG_FIND_PREVIOUS_SIBLING(x, a1, a2, a3)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3)
  o.limite = 1
retourner BS_PREMIER(BS_FILTRER(TAG_P_PREVIOUS_SIBLINGS(x), o))

fonction TAG_FIND_ALL_NEXT(x, a1, a2, a3)
retourner BS_FILTRER(TAG_P_NEXT_ELEMENTS(x), BS_OPTIONS_RECHERCHE(a1, a2, a3))

fonction TAG_FIND_NEXT(x, a1, a2, a3)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3)
  o.limite = 1
retourner BS_PREMIER(BS_FILTRER(TAG_P_NEXT_ELEMENTS(x), o))

fonction TAG_FIND_ALL_PREVIOUS(x, a1, a2, a3)
retourner BS_FILTRER(TAG_P_PREVIOUS_ELEMENTS(x), BS_OPTIONS_RECHERCHE(a1, a2, a3))

fonction TAG_FIND_PREVIOUS(x, a1, a2, a3)
  locale o = BS_OPTIONS_RECHERCHE(a1, a2, a3)
  o.limite = 1
retourner BS_PREMIER(BS_FILTRER(TAG_P_PREVIOUS_ELEMENTS(x), o))

&& ------------------------------------------------------------------ SoupStrainer

fonction SOUPSTRAINER(a1, a2, a3)
  && SoupStrainer("a") / SoupStrainer({class_ = "x"}) / SoupStrainer({string = …})
retourner WLX_OBJ("soupstrainer", {_O = BS_OPTIONS_RECHERCHE(a1, a2, a3)})

fonction STRAINER_REPR(s)
retourner "<SoupStrainer name=" + REPR(lirebrut(s, "_O").nom) + ">"

fonction STRAINER_SEARCH(s, x)
retourner BS_CORRESPOND(lirebrut(s, "_O"), x)

procedure BS_APPLIQUER_STRAINER(soupe, st)
  && ne garde que les éléments retenus (et leur contenu), au premier niveau de la soupe
  locale o = nul
  si WLX_EST(st, "soupstrainer")
    o = lirebrut(st, "_O")
  sinon
    o = BS_OPTIONS_RECHERCHE(st)
  finsi
  locale garder = {}
  locale pile = {}
  locale e = lirebrut(soupe, "_ENFANTS")
  pour i = #e a 1 pas -1
    inserer(pile, e[i])
  suivant
  tantque #pile > 0
    locale x = retirer(pile)
    si BS_CORRESPOND(o, x)
      inserer(garder, x)
    sinonsi WLX_EST(x, "tag")
      locale ee = lirebrut(x, "_ENFANTS")
      pour i = #ee a 1 pas -1
        inserer(pile, ee[i])
      suivant
    finsi
  fintantque
  ecrirebrut(soupe, "_ENFANTS", {})
  pour chaque x dans garder
    ecrirebrut(x, "_PARENT", soupe)
    inserer(lirebrut(soupe, "_ENFANTS"), x)
  suivant
retourner

&& ------------------------------------------------------------------ modification

fonction BS_NOEUD(v)
  && texte → NavigableString
  si WLX_EST(v, "tag") ou WLX_EST(v, "chaine")
    retourner v
  finsi
retourner BS_NOUVELLE_CHAINE(STR(v), "NavigableString", nul)

fonction TAG_EXTRACT(x)
  && retire x de l'arbre et le renvoie
  locale p = lirebrut(x, "_PARENT")
  si p <> nul
    locale i = BS_INDEX_DANS(x)
    si i > 0
      retirer(lirebrut(p, "_ENFANTS"), i)
    finsi
    ecrirebrut(x, "_PARENT", nul)
  finsi
retourner x

fonction TAG_INSERT(t, position_, v)
  && insert(position, x) : position à partir de 0, comme en Python
  locale x = BS_NOEUD(v)
  si x = t
    erreur WLX_EXCEPTION("ValueError", "Cannot insert a tag into itself.")
  finsi
  si lirebrut(x, "_PARENT") = t
    si BS_INDEX_DANS(x) - 1 < position_
      position_ -= 1
    finsi
  finsi
  TAG_EXTRACT(x)
  locale l = lirebrut(t, "_ENFANTS")
  si position_ < 0
    position_ = max(0, #l + position_)
  finsi
  si position_ >= #l
    inserer(l, x)
  sinon
    inserer(l, x, position_ + 1)
  finsi
  ecrirebrut(x, "_PARENT", t)
retourner x

fonction TAG_APPEND(t, v)
  locale x = BS_NOEUD(v)
  TAG_EXTRACT(x)
  inserer(lirebrut(t, "_ENFANTS"), x)
  ecrirebrut(x, "_PARENT", t)
retourner x

fonction TAG_EXTEND(t, l)
  si WLX_EST(l, "tag")
    l = copier(lirebrut(l, "_ENFANTS"))
  finsi
  pour chaque x dans l
    TAG_APPEND(t, x)
  suivant
retourner t

fonction TAG_INSERT_BEFORE(x, a, b, c, d)
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    erreur WLX_EXCEPTION("ValueError", "Element has no parent, so 'before' has no meaning.")
  finsi
  pour chaque v dans {a, b, c, d}
    locale n = BS_NOEUD(v)
    TAG_EXTRACT(n)
    TAG_INSERT(p, BS_INDEX_DANS(x) - 1, n)
  suivant
retourner nul

fonction TAG_INSERT_AFTER(x, a, b, c, d)
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    erreur WLX_EXCEPTION("ValueError", "Element has no parent, so 'after' has no meaning.")
  finsi
  locale apres = x
  pour chaque v dans {a, b, c, d}
    locale n = BS_NOEUD(v)
    TAG_EXTRACT(n)
    TAG_INSERT(p, BS_INDEX_DANS(apres), n)
    apres = n
  suivant
retourner nul

fonction TAG_REPLACE_WITH(x, a, b, c, d)
  && remplace x par un ou plusieurs éléments ; renvoie x
  locale p = lirebrut(x, "_PARENT")
  si p = nul
    erreur WLX_EXCEPTION("ValueError", "Cannot replace one element with another when the element to be replaced is not part of a tree.")
  finsi
  locale i = BS_INDEX_DANS(x)
  TAG_EXTRACT(x)
  locale pos_ = i - 1
  pour chaque v dans {a, b, c, d}
    TAG_INSERT(p, pos_, v)
    pos_ += 1
  suivant
retourner x

fonction TAG_WRAP(x, enveloppe)
  TAG_REPLACE_WITH(x, enveloppe)
  TAG_APPEND(enveloppe, x)
retourner enveloppe

fonction TAG_UNWRAP(t)
  && remplace la balise par son contenu ; renvoie la balise retirée
  locale p = lirebrut(t, "_PARENT")
  si p = nul
    erreur WLX_EXCEPTION("ValueError", "Cannot replace an element with its contents when that element is not part of a tree.")
  finsi
  locale i = BS_INDEX_DANS(t)
  TAG_EXTRACT(t)
  locale enfants = copier(lirebrut(t, "_ENFANTS"))
  locale pos_ = i - 1
  pour chaque c dans enfants
    TAG_INSERT(p, pos_, c)
    pos_ += 1
  suivant
retourner t

procedure TAG_DECOMPOSE(t)
  TAG_EXTRACT(t)
  pour chaque d dans BS_DESCENDANTS(t)
    ecrirebrut(d, "_DETRUIT", vrai)
  suivant
  ecrirebrut(t, "_ENFANTS", {})
  ecrirebrut(t, "_DETRUIT", vrai)
retourner

procedure TAG_CLEAR(t, detruire)
  pour chaque c dans lirebrut(t, "_ENFANTS")
    ecrirebrut(c, "_PARENT", nul)
    si detruire et WLX_EST(c, "tag")
      TAG_DECOMPOSE(c)
    finsi
  suivant
  ecrirebrut(t, "_ENFANTS", {})
retourner

procedure TAG_SMOOTH(t)
  && fusionne les NavigableString voisines
  locale r = {}
  pour chaque c dans lirebrut(t, "_ENFANTS")
    locale dernier = r[#r]
    si WLX_EST(c, "chaine") et dernier <> nul et WLX_EST(dernier, "chaine") et lirebrut(c, "_GENRE") = "NavigableString" et lirebrut(dernier, "_GENRE") = "NavigableString"
      ecrirebrut(dernier, "_S", lirebrut(dernier, "_S") + lirebrut(c, "_S"))
    sinon
      inserer(r, c)
      si WLX_EST(c, "tag")
        TAG_SMOOTH(c)
      finsi
    finsi
  suivant
  ecrirebrut(t, "_ENFANTS", r)
retourner

fonction TAG_INDEX(t, x)
  && position (à partir de 0) d'un enfant
  locale l = lirebrut(t, "_ENFANTS")
  pour i = 1 a #l
    si l[i] = x
      retourner i - 1
    finsi
  suivant
  erreur WLX_EXCEPTION("ValueError", "Tag.index: element not in tag")
retourner nul

fonction COPY(x)
  && copy.copy(tag) : copie profonde, détachée de l'arbre
  si WLX_EST(x, "chaine")
    retourner BS_NOUVELLE_CHAINE(lirebrut(x, "_S"), lirebrut(x, "_GENRE"), nul)
  finsi
  si non WLX_EST(x, "tag")
    si type(x) = "table"
      retourner copier(x)
    finsi
    retourner x
  finsi
  locale rac = BS_COPIE_TAG(x, nul)
  locale pile = {{x, rac}}
  tantque #pile > 0
    locale p = retirer(pile)
    pour chaque c dans lirebrut(p[1], "_ENFANTS")
      si WLX_EST(c, "tag")
        locale nc = BS_COPIE_TAG(c, p[2])
        inserer(lirebrut(p[2], "_ENFANTS"), nc)
        inserer(pile, {c, nc})
      sinon
        inserer(lirebrut(p[2], "_ENFANTS"), BS_NOUVELLE_CHAINE(lirebrut(c, "_S"), lirebrut(c, "_GENRE"), p[2]))
      finsi
    suivant
  fintantque
retourner rac

fonction BS_COPIE_TAG(t, parent_)
  locale a = {}
  pour chaque k, v dans lirebrut(t, "_ATTRS")
    si type(v) = "table"
      v = WLX_LISTE(copier(v))
    finsi
    ecrirebrut(a, k, v)
  suivant
  locale n = BS_NOUVEAU_TAG(lirebrut(t, "_SOUPE"), lirebrut(t, "_NOM"), a, lirebrut(t, "_PREFIXE"), parent_)
  ecrirebrut(n, "_VIDE", lirebrut(t, "_VIDE"))
  ecrirebrut(n, "_CACHE", lirebrut(t, "_CACHE"))
  si lirebrut(t, "_EST_SOUPE")
    pour chaque k dans {"_EST_SOUPE", "_XML", "_MODE", "_FEATURES", "_ORIG_ENC"}
      ecrirebrut(n, k, lirebrut(t, k))
    suivant
    ecrirebrut(n, "_SOUPE", n)
  finsi
retourner n

fonction TAG_EGAL(a, b)
  && égalité de structure (Tag.__eq__) : nom, attributs et contenu
  si WLX_EST(a, "chaine") ou WLX_EST(b, "chaine")
    retourner WLX_EST(a, "chaine") et WLX_EST(b, "chaine") et lirebrut(a, "_S") = lirebrut(b, "_S")
  finsi
retourner TAG_DECODE(a) = TAG_DECODE(b)

&& ------------------------------------------------------------------ chaînes (NavigableString)

fonction CH_STRIP(c, cars)
retourner STRIP(lirebrut(c, "_S"), cars)

fonction CH_LOWER(c)
retourner minuscule(lirebrut(c, "_S"))

fonction CH_UPPER(c)
retourner majuscule(lirebrut(c, "_S"))

fonction CH_REPLACE(c, a, b)
retourner remplacertexte(lirebrut(c, "_S"), a, b)

fonction CH_SPLIT(c, sep)
  si sep = nul
    retourner WLX_LISTE(BS_MOTS(lirebrut(c, "_S")))
  finsi
retourner WLX_LISTE(decouper(lirebrut(c, "_S"), sep))

fonction CH_STARTSWITH(c, p)
retourner commencepar(lirebrut(c, "_S"), p)

fonction CH_ENDSWITH(c, p)
retourner finitpar(lirebrut(c, "_S"), p)

fonction CH_LEN(c)
retourner #lirebrut(c, "_S")

fonction CH_CONCAT(a, b)
retourner STR(a) + STR(b)

fonction CH_REPR(c)
retourner WLX_CHAINE_REPR(lirebrut(c, "_S"))

fonction CH_TOSTRING(c)
retourner lirebrut(c, "_S")

fonction CH_OUTPUT_READY(c, formateur)
retourner BS_SORTIE_CHAINE(c, BS_FORMATEUR(formateur ou "minimal"))

&& ------------------------------------------------------------------ aides

fonction TYPE_NOEUD(x)
  && type(x).__name__ : Tag, BeautifulSoup, NavigableString, Comment, CData, Doctype… ou NoneType
  si x = nul ou x = WLX.none
    retourner "NoneType"
  finsi
  si WLX_EST(x, "chaine")
    retourner lirebrut(x, "_GENRE")
  finsi
  si WLX_EST(x, "tag")
    retourner sisinon(lirebrut(x, "_EST_SOUPE"), "BeautifulSoup", "Tag")
  finsi
  locale c = WLX_CLASSE_DE(x)
  si c = nul
    retourner sisinon(WLX_EST_LISTE(x), "list", type(x))
  finsi
retourner c

fonction LIST_NOMS(l)
  && noms des balises d'une liste
  locale r = WLX_LISTE({})
  pour chaque x dans l
    inserer(r, lirebrut(x, "_NOM"))
  suivant
retourner r
