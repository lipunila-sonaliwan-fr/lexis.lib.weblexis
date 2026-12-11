&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : sélecteurs CSS (select, select_one, css.match…), à la manière de soupsieve
&&   type, *, #id, .classe, [attr], [attr=v] ~= |= ^= $= *= != (et drapeau i), combinateurs « », >, +, ~,
&&   listes « a, b », :first-child, :last-child, :only-child, :nth-child(an+b [of S]), :nth-last-child,
&&   :first-of-type, :last-of-type, :only-of-type, :nth-of-type, :nth-last-of-type, :not(), :is(), :where(),
&&   :has(> x), :empty, :root, :scope, :checked, :disabled, :enabled, :required, :optional, :link,
&&   :any-link, :read-only, :read-write, :placeholder-shown, :lang(), :-soup-contains(), :-soup-contains-own()

fonction CSS_COMPILER(sel)
  si WLX.css = nul
    WLX.css = {}
  finsi
  locale p = WLX.css[sel]
  si p <> nul
    retourner p
  finsi
  locale etat = {cs = caracteres(sel), i = 1, source = sel}
  p = CSS_LISTE(etat, faux)
  CSS_BLANCS(etat)
  si etat.i <= #etat.cs
    CSS_ERREUR(etat, "Invalid character " + REPR(etat.cs[etat.i]))
  finsi
  WLX.css[sel] = p
retourner p

procedure CSS_ERREUR(etat, msg)
  erreur WLX_EXCEPTION("SelectorSyntaxError", msg + " at position " + (etat.i - 1) + " in " + REPR(etat.source))
retourner

procedure CSS_BLANCS(etat)
  tantque etat.i <= #etat.cs et BS_EST_BLANC(etat.cs[etat.i])
    etat.i += 1
  fintantque
retourner

fonction CSS_CAR(etat)
retourner etat.cs[etat.i] ou ""

fonction CSS_LISTE(etat, relatif)
  && liste de sélecteurs complexes séparés par des virgules
  locale l = {}
  tantque vrai
    CSS_BLANCS(etat)
    inserer(l, CSS_COMPLEXE(etat, relatif))
    CSS_BLANCS(etat)
    si CSS_CAR(etat) = ","
      etat.i += 1
    sinon
      sortir
    finsi
  fintantque
retourner l

fonction CSS_COMPLEXE(etat, relatif)
  && {parties = {{comp, comb}}, ancre = combinateur initial (sélecteur relatif)}
  locale parties = {}
  locale ancre = " "
  CSS_BLANCS(etat)
  si relatif et contient(">+~", CSS_CAR(etat)) et CSS_CAR(etat) <> ""
    ancre = CSS_CAR(etat)
    etat.i += 1
    CSS_BLANCS(etat)
  finsi
  locale comb = nul
  tantque vrai
    locale comp = CSS_COMPOSE(etat)
    si comp = nul
      si #parties = 0 ou comb <> nul
        CSS_ERREUR(etat, "Expected a selector")
      finsi
      sortir
    finsi
    inserer(parties, {comp = comp, comb = comb})
    && combinateur suivant
    locale avant = etat.i
    CSS_BLANCS(etat)
    locale c = CSS_CAR(etat)
    si c = ">" ou c = "+" ou c = "~"
      comb = c
      etat.i += 1
      CSS_BLANCS(etat)
    sinonsi etat.i > avant et c <> "" et c <> "," et c <> ")"
      comb = " "
    sinon
      etat.i = avant
      sortir
    finsi
  fintantque
retourner {parties = parties, ancre = ancre}

fonction CSS_IDENT(etat)
  locale r = ""
  tantque etat.i <= #etat.cs
    locale c = etat.cs[etat.i]
    si c = "\\"
      r = r + (etat.cs[etat.i + 1] ou "")
      etat.i += 2
    sinonsi BS_EST_LETTRE(c) ou contient("0123456789-_", c) ou code(c) > 127
      r = r + c
      etat.i += 1
    sinon
      sortir
    finsi
  fintantque
retourner r

fonction CSS_COMPOSE(etat)
  && sélecteur composé : type, #id, .classe, [attr], :pseudo
  locale comp = {type = nul, ids = {}, classes = {}, attrs = {}, pseudos = {}, prefixe = nul}
  locale vu = faux
  locale c = CSS_CAR(etat)
  si c = "*"
    comp.type = "*"
    etat.i += 1
    vu = vrai
  sinonsi BS_EST_LETTRE(c) ou c = "_" ou c = "\\" ou (c <> "" et code(c) > 127)
    comp.type = CSS_IDENT(etat)
    vu = vrai
  finsi
  si CSS_CAR(etat) = "|" et etat.cs[etat.i + 1] <> "="
    && espace de noms : prefixe|type
    comp.prefixe = comp.type
    etat.i += 1
    si CSS_CAR(etat) = "*"
      comp.type = "*"
      etat.i += 1
    sinon
      comp.type = CSS_IDENT(etat)
    finsi
  finsi
  tantque etat.i <= #etat.cs
    c = CSS_CAR(etat)
    si c = "#"
      etat.i += 1
      inserer(comp.ids, CSS_IDENT(etat))
      vu = vrai
    sinonsi c = "."
      etat.i += 1
      locale cl = CSS_IDENT(etat)
      si cl = ""
        CSS_ERREUR(etat, "Malformed class selector")
      finsi
      inserer(comp.classes, cl)
      vu = vrai
    sinonsi c = "["
      etat.i += 1
      inserer(comp.attrs, CSS_ATTRIBUT(etat))
      vu = vrai
    sinonsi c = ":"
      etat.i += 1
      si CSS_CAR(etat) = ":"
        CSS_ERREUR(etat, "Pseudo-elements are not supported")
      finsi
      inserer(comp.pseudos, CSS_PSEUDO(etat))
      vu = vrai
    sinon
      sortir
    finsi
  fintantque
  si non vu
    retourner nul
  finsi
retourner comp

fonction CSS_CHAINE(etat)
  && valeur entre guillemets ou identifiant
  locale q = CSS_CAR(etat)
  si q = '"' ou q = "'"
    etat.i += 1
    locale r = ""
    tantque etat.i <= #etat.cs et etat.cs[etat.i] <> q
      si etat.cs[etat.i] = "\\"
        etat.i += 1
      finsi
      r = r + etat.cs[etat.i]
      etat.i += 1
    fintantque
    etat.i += 1
    retourner r
  finsi
retourner CSS_IDENT(etat)

fonction CSS_ATTRIBUT(etat)
  CSS_BLANCS(etat)
  locale nom = CSS_IDENT(etat)
  si nom = ""
    CSS_ERREUR(etat, "Malformed attribute selector")
  finsi
  CSS_BLANCS(etat)
  locale a = {nom = nom, op = nul, valeur = nul, icase = faux}
  locale c = CSS_CAR(etat)
  si c = "]"
    etat.i += 1
    retourner a
  finsi
  si c = "="
    a.op = "="
    etat.i += 1
  sinonsi contient("~|^$*!", c) et etat.cs[etat.i + 1] = "="
    a.op = c + "="
    etat.i += 2
  sinon
    CSS_ERREUR(etat, "Malformed attribute selector")
  finsi
  CSS_BLANCS(etat)
  a.valeur = CSS_CHAINE(etat)
  CSS_BLANCS(etat)
  si CSS_CAR(etat) = "i" ou CSS_CAR(etat) = "I"
    a.icase = vrai
    etat.i += 1
    CSS_BLANCS(etat)
  sinonsi CSS_CAR(etat) = "s" ou CSS_CAR(etat) = "S"
    etat.i += 1
    CSS_BLANCS(etat)
  finsi
  si CSS_CAR(etat) <> "]"
    CSS_ERREUR(etat, "Malformed attribute selector")
  finsi
  etat.i += 1
retourner a

fonction CSS_PSEUDO(etat)
  locale nom = minuscule(CSS_IDENT(etat))
  si nom = ""
    CSS_ERREUR(etat, "Malformed pseudo-class selector")
  finsi
  locale p = {nom = nom}
  si CSS_CAR(etat) = "("
    etat.i += 1
    CSS_BLANCS(etat)
    si nom = "not" ou nom = "is" ou nom = "matches" ou nom = "any" ou nom = "where"
      p.liste = CSS_LISTE(etat, faux)
    sinonsi nom = "has"
      p.liste = CSS_LISTE(etat, vrai)
    sinonsi commencepar(nom, "nth-")
      && an+b [of S]
      locale t = ""
      tantque etat.i <= #etat.cs et etat.cs[etat.i] <> ")" et non (etat.cs[etat.i] = "o" et etat.cs[etat.i + 1] = "f" et BS_EST_BLANC(etat.cs[etat.i + 2] ou " "))
        t = t + etat.cs[etat.i]
        etat.i += 1
      fintantque
      p.ab = CSS_AN_B(rogner(minuscule(t)), etat)
      si CSS_CAR(etat) = "o"
        etat.i += 2
        p.liste = CSS_LISTE(etat, faux)
      finsi
    sinonsi nom = "-soup-contains" ou nom = "-soup-contains-own" ou nom = "contains"
      p.textes = {}
      tantque vrai
        CSS_BLANCS(etat)
        inserer(p.textes, CSS_CHAINE(etat))
        CSS_BLANCS(etat)
        si CSS_CAR(etat) = ","
          etat.i += 1
        sinon
          sortir
        finsi
      fintantque
    sinon
      locale t = ""
      tantque etat.i <= #etat.cs et etat.cs[etat.i] <> ")"
        t = t + etat.cs[etat.i]
        etat.i += 1
      fintantque
      p.arg = STRIP(rogner(t), '"' + "'")
    finsi
    CSS_BLANCS(etat)
    si CSS_CAR(etat) <> ")"
      CSS_ERREUR(etat, "Unclosed pseudo-class")
    finsi
    etat.i += 1
  finsi
retourner p

fonction CSS_AN_B(t, etat)
  && « odd », « even », « 3 », « 2n+1 », « -n+3 » → {a, b}
  t = remplacertexte(t, " ", "")
  si t = "odd"
    retourner {a = 2, b = 1}
  finsi
  si t = "even"
    retourner {a = 2, b = 0}
  finsi
  locale p = position("n", t)
  si p = 0
    locale n = nombre(t)
    si n = nul
      CSS_ERREUR(etat, "Invalid nth expression")
    finsi
    retourner {a = 0, b = n}
  finsi
  locale sa = gauche(t, p - 1)
  locale a = 0
  si sa = "" ou sa = "+"
    a = 1
  sinonsi sa = "-"
    a = -1
  sinon
    a = nombre(sa) ou 1
  finsi
  locale sb = souschaine(t, p + 1)
  locale b = 0
  si sb <> ""
    b = nombre(sb) ou 0
  finsi
retourner {a = a, b = b}

&& ------------------------------------------------------------------ correspondance

fonction CSS_EST_ELEMENT(x)
retourner WLX_EST(x, "tag") et non lirebrut(x, "_CACHE")

fonction CSS_PARENT_EL(x)
  locale p = lirebrut(x, "_PARENT")
  si p = nul ou lirebrut(p, "_CACHE")
    retourner nul
  finsi
retourner p

fonction CSS_FRERES_TAGS(x)
  && balises sœurs (dont x) et position de x
  locale p = lirebrut(x, "_PARENT")
  locale r = {}
  locale pos_ = 0
  si p = nul
    retourner {l = {x}, pos = 1}
  finsi
  pour chaque c dans lirebrut(p, "_ENFANTS")
    si WLX_EST(c, "tag")
      inserer(r, c)
      si c = x
        pos_ = #r
      finsi
    finsi
  suivant
retourner {l = r, pos = pos_}

fonction CSS_ATTR_VALEUR(t, nom)
  locale a = lirebrut(t, "_ATTRS")
  locale v = a[nom]
  si v = nul et non TAG_P_IS_XML(t)
    pour chaque k, x dans a
      si minuscule(k) = minuscule(nom)
        v = x
      finsi
    suivant
  finsi
  si type(v) = "table"
    retourner joindre(v, " ")
  finsi
retourner v

fonction CSS_ATTR_OK(t, a)
  locale v = CSS_ATTR_VALEUR(t, a.nom)
  si a.op = nul
    retourner v <> nul
  finsi
  si a.op = "!="
    retourner v = nul ou sisinon(a.icase, minuscule(v) <> minuscule(a.valeur), v <> a.valeur)
  finsi
  si v = nul
    retourner faux
  finsi
  locale x = a.valeur
  si a.icase
    v = minuscule(v)
    x = minuscule(x)
  finsi
  si a.op = "="
    retourner v = x
  finsi
  si a.op = "~="
    retourner x <> "" et contient(BS_MOTS(v), x)
  finsi
  si a.op = "|="
    retourner v = x ou commencepar(v, x + "-")
  finsi
  si a.op = "^="
    retourner x <> "" et commencepar(v, x)
  finsi
  si a.op = "$="
    retourner x <> "" et finitpar(v, x)
  finsi
  si a.op = "*="
    retourner x <> "" et contient(v, x)
  finsi
retourner faux

fonction CSS_NTH(pos_, ab)
  && pos_ = a·n + b pour un n >= 0 ?
  si ab.a = 0
    retourner pos_ = ab.b
  finsi
  locale n = (pos_ - ab.b) / ab.a
retourner n >= 0 et n = entier(n)

fonction CSS_COMPOSE_OK(t, comp, scope)
  si comp.type <> nul et comp.type <> "*"
    si TAG_P_IS_XML(t)
      si lirebrut(t, "_NOM") <> comp.type
        retourner faux
      finsi
    sinonsi minuscule(lirebrut(t, "_NOM")) <> minuscule(comp.type)
      retourner faux
    finsi
  finsi
  si comp.prefixe <> nul et comp.prefixe <> "*"
    si comp.prefixe = ""
      si lirebrut(t, "_PREFIXE") <> nul
        retourner faux
      finsi
    sinonsi lirebrut(t, "_PREFIXE") <> comp.prefixe
      retourner faux
    finsi
  finsi
  pour chaque id dans comp.ids
    si CSS_ATTR_VALEUR(t, "id") <> id
      retourner faux
    finsi
  suivant
  si #comp.classes > 0
    locale cl = lirebrut(t, "_ATTRS")["class"]
    si cl = nul
      retourner faux
    finsi
    si type(cl) <> "table"
      cl = BS_MOTS(cl)
    finsi
    pour chaque c dans comp.classes
      si non contient(cl, c)
        retourner faux
      finsi
    suivant
  finsi
  pour chaque a dans comp.attrs
    si non CSS_ATTR_OK(t, a)
      retourner faux
    finsi
  suivant
  pour chaque p dans comp.pseudos
    si non CSS_PSEUDO_OK(t, p, scope)
      retourner faux
    finsi
  suivant
retourner vrai

fonction CSS_LISTE_OK(t, liste, scope)
  pour chaque cx dans liste
    si CSS_COMPLEXE_OK(t, cx, #cx.parties, scope, nul)
      retourner vrai
    finsi
  suivant
retourner faux

fonction CSS_COMPLEXE_OK(t, cx, idx, scope, ancre)
  && correspondance de droite à gauche ; ancre : élément de référence d'un sélecteur relatif (:has)
  locale partie = cx.parties[idx]
  si non CSS_COMPOSE_OK(t, partie.comp, scope)
    retourner faux
  finsi
  si idx = 1
    si ancre = nul
      retourner vrai
    finsi
    retourner CSS_RELATION(t, ancre, cx.ancre)
  finsi
  locale comb = partie.comb
  si comb = ">"
    locale p = CSS_PARENT_EL(t)
    retourner p <> nul et CSS_COMPLEXE_OK(p, cx, idx - 1, scope, ancre)
  finsi
  si comb = " "
    locale p = CSS_PARENT_EL(t)
    tantque p <> nul
      si CSS_COMPLEXE_OK(p, cx, idx - 1, scope, ancre)
        retourner vrai
      finsi
      p = CSS_PARENT_EL(p)
    fintantque
    retourner faux
  finsi
  locale fr = CSS_FRERES_TAGS(t)
  si comb = "+"
    retourner fr.pos > 1 et CSS_COMPLEXE_OK(fr.l[fr.pos - 1], cx, idx - 1, scope, ancre)
  finsi
  si comb = "~"
    pour k = fr.pos - 1 a 1 pas -1
      si CSS_COMPLEXE_OK(fr.l[k], cx, idx - 1, scope, ancre)
        retourner vrai
      finsi
    suivant
  finsi
retourner faux

fonction CSS_RELATION(t, ancre, comb)
  && t est-il dans la relation « comb » avec l'ancre ?
  si comb = ">"
    retourner lirebrut(t, "_PARENT") = ancre
  finsi
  si comb = " "
    locale p = lirebrut(t, "_PARENT")
    tantque p <> nul
      si p = ancre
        retourner vrai
      finsi
      p = lirebrut(p, "_PARENT")
    fintantque
    retourner faux
  finsi
  locale fr = CSS_FRERES_TAGS(t)
  si comb = "+"
    retourner fr.pos > 1 et fr.l[fr.pos - 1] = ancre
  finsi
  pour k = fr.pos - 1 a 1 pas -1
    si fr.l[k] = ancre
      retourner vrai
    finsi
  suivant
retourner faux

fonction CSS_PSEUDO_OK(t, p, scope)
  locale n = p.nom
  faire cas
  cas n = "first-child"
    retourner CSS_FRERES_TAGS(t).pos = 1
  cas n = "last-child"
    locale fr = CSS_FRERES_TAGS(t)
    retourner fr.pos = #fr.l
  cas n = "only-child"
    retourner #CSS_FRERES_TAGS(t).l = 1
  cas n = "first-of-type" ou n = "last-of-type" ou n = "only-of-type" ou n = "nth-of-type" ou n = "nth-last-of-type"
    locale fr = CSS_FRERES_TAGS(t)
    locale meme = {}
    locale pos_ = 0
    pour chaque x dans fr.l
      si lirebrut(x, "_NOM") = lirebrut(t, "_NOM")
        inserer(meme, x)
        si x = t
          pos_ = #meme
        finsi
      finsi
    suivant
    si n = "first-of-type"
      retourner pos_ = 1
    finsi
    si n = "last-of-type"
      retourner pos_ = #meme
    finsi
    si n = "only-of-type"
      retourner #meme = 1
    finsi
    si n = "nth-of-type"
      retourner CSS_NTH(pos_, p.ab)
    finsi
    retourner CSS_NTH(#meme - pos_ + 1, p.ab)
  cas n = "nth-child" ou n = "nth-last-child"
    locale fr = CSS_FRERES_TAGS(t)
    locale l = fr.l
    si p.liste <> nul
      && :nth-child(an+b of S)
      locale l2 = {}
      pour chaque x dans l
        si CSS_LISTE_OK(x, p.liste, scope)
          inserer(l2, x)
        finsi
      suivant
      l = l2
    finsi
    locale pos_ = 0
    pour k = 1 a #l
      si l[k] = t
        pos_ = k
      finsi
    suivant
    si pos_ = 0
      retourner faux
    finsi
    si n = "nth-child"
      retourner CSS_NTH(pos_, p.ab)
    finsi
    retourner CSS_NTH(#l - pos_ + 1, p.ab)
  cas n = "not"
    retourner non CSS_LISTE_OK(t, p.liste, scope)
  cas n = "is" ou n = "matches" ou n = "any" ou n = "where"
    retourner CSS_LISTE_OK(t, p.liste, scope)
  cas n = "has"
    pour chaque cx dans p.liste
      locale candidats = nul
      si cx.ancre = " " ou cx.ancre = ">"
        candidats = BS_DESCENDANTS(t)
      sinon
        candidats = {}
        locale fr = CSS_FRERES_TAGS(t)
        pour k = fr.pos + 1 a #fr.l
          inserer(candidats, fr.l[k])
          pour chaque d dans BS_DESCENDANTS(fr.l[k])
            inserer(candidats, d)
          suivant
        suivant
      finsi
      pour chaque x dans candidats
        si WLX_EST(x, "tag") et CSS_COMPLEXE_OK(x, cx, #cx.parties, scope, t)
          retourner vrai
        finsi
      suivant
    suivant
    retourner faux
  cas n = "empty"
    pour chaque c dans lirebrut(t, "_ENFANTS")
      si WLX_EST(c, "tag")
        retourner faux
      finsi
      si lirebrut(c, "_GENRE") <> "Comment" et lirebrut(c, "_S") <> ""
        retourner faux
      finsi
    suivant
    retourner vrai
  cas n = "root"
    locale par = lirebrut(t, "_PARENT")
    si par = nul ou non lirebrut(par, "_CACHE")
      retourner faux
    finsi
    && seule balise du document (hors textes blancs)
    pour chaque c dans lirebrut(par, "_ENFANTS")
      si WLX_EST(c, "tag") et c <> t
        retourner faux
      finsi
    suivant
    retourner vrai
  cas n = "scope"
    si scope = nul ou lirebrut(scope, "_CACHE")
      retourner CSS_PSEUDO_OK(t, {nom = "root"}, scope)
    finsi
    retourner t = scope
  cas n = "checked"
    locale nm = lirebrut(t, "_NOM")
    si nm = "option"
      retourner TAG_HAS_ATTR(t, "selected")
    finsi
    locale ty = minuscule(CSS_ATTR_VALEUR(t, "type") ou "")
    retourner nm = "input" et (ty = "checkbox" ou ty = "radio") et TAG_HAS_ATTR(t, "checked")
  cas n = "disabled" ou n = "enabled"
    locale nm = lirebrut(t, "_NOM")
    locale formulaire = contient({"button", "input", "select", "textarea", "optgroup", "option", "fieldset"}, nm)
    si non formulaire
      retourner faux
    finsi
    locale d = TAG_HAS_ATTR(t, "disabled")
    si non d
      && dans un fieldset désactivé
      locale par = lirebrut(t, "_PARENT")
      tantque par <> nul
        si lirebrut(par, "_NOM") = "fieldset" et TAG_HAS_ATTR(par, "disabled")
          d = vrai
        finsi
        par = lirebrut(par, "_PARENT")
      fintantque
    finsi
    retourner sisinon(n = "disabled", d, non d)
  cas n = "required" ou n = "optional"
    locale nm = lirebrut(t, "_NOM")
    si non contient({"input", "select", "textarea"}, nm)
      retourner faux
    finsi
    retourner sisinon(n = "required", TAG_HAS_ATTR(t, "required"), non TAG_HAS_ATTR(t, "required"))
  cas n = "link" ou n = "any-link"
    retourner contient({"a", "area", "link"}, lirebrut(t, "_NOM")) et TAG_HAS_ATTR(t, "href")
  cas n = "read-only" ou n = "read-write"
    locale nm = lirebrut(t, "_NOM")
    locale ecrit = (nm = "textarea" ou (nm = "input" et non contient({"checkbox", "radio", "button", "submit", "reset", "hidden", "image", "file", "color", "range"}, minuscule(CSS_ATTR_VALEUR(t, "type") ou "text")))) et non TAG_HAS_ATTR(t, "readonly") et non TAG_HAS_ATTR(t, "disabled")
    retourner sisinon(n = "read-write", ecrit, non ecrit)
  cas n = "placeholder-shown"
    retourner TAG_HAS_ATTR(t, "placeholder") et (CSS_ATTR_VALEUR(t, "value") ou "") = ""
  cas n = "lang"
    locale par = t
    tantque par <> nul
      locale lg = CSS_ATTR_VALEUR(par, "lang")
      si lg <> nul
        locale cible = minuscule(p.arg)
        retourner minuscule(lg) = cible ou commencepar(minuscule(lg), cible + "-")
      finsi
      par = lirebrut(par, "_PARENT")
    fintantque
    retourner faux
  cas n = "-soup-contains" ou n = "contains" ou n = "-soup-contains-own"
    locale texte_ = ""
    si n = "-soup-contains-own"
      locale l = {}
      pour chaque c dans lirebrut(t, "_ENFANTS")
        si WLX_EST(c, "chaine") et lirebrut(c, "_GENRE") <> "Comment"
          inserer(l, lirebrut(c, "_S"))
        finsi
      suivant
      texte_ = joindre(l, "")
    sinon
      texte_ = TAG_GET_TEXT(t, "", faux, {"NavigableString", "CData", "Script", "Stylesheet", "TemplateString"})
    finsi
    pour chaque x dans p.textes
      si contient(texte_, x)
        retourner vrai
      finsi
    suivant
    retourner faux
  cas n = "defined"
    retourner vrai
  fincas
retourner faux

&& ------------------------------------------------------------------ API

fonction TAG_SELECT(t, sel, limite, o)
  && select("css", limite) : balises descendantes, dans l'ordre du document
  si type(limite) = "table"
    o = limite
    limite = WLX_OPT(o, "limit", nul)
  finsi
  locale prog = CSS_COMPILER(sel)
  locale r = WLX_LISTE({})
  pour chaque x dans BS_DESCENDANTS(t)
    si WLX_EST(x, "tag") et CSS_LISTE_OK(x, prog, t)
      inserer(r, x)
      si limite <> nul et limite > 0 et #r >= limite
        sortir
      finsi
    finsi
  suivant
retourner r

fonction TAG_SELECT_ONE(t, sel)
  locale r = TAG_SELECT(t, sel, 1)
  si #r = 0
    retourner WLX.none
  finsi
retourner r[1]

fonction TAG_CSS_MATCH(t, sel)
retourner CSS_LISTE_OK(t, CSS_COMPILER(sel), nul)

fonction TAG_CSS_FILTER(t, sel)
  && enfants directs qui correspondent
  locale prog = CSS_COMPILER(sel)
  locale r = WLX_LISTE({})
  pour chaque c dans lirebrut(t, "_ENFANTS")
    si WLX_EST(c, "tag") et CSS_LISTE_OK(c, prog, t)
      inserer(r, c)
    finsi
  suivant
retourner r

fonction TAG_CSS_CLOSEST(t, sel)
  && l'élément lui-même ou l'ancêtre le plus proche qui correspond
  locale prog = CSS_COMPILER(sel)
  locale x = t
  tantque x <> nul et non lirebrut(x, "_CACHE")
    si CSS_LISTE_OK(x, prog, nul)
      retourner x
    finsi
    x = lirebrut(x, "_PARENT")
  fintantque
retourner WLX.none

fonction CSS_ESCAPE(s)
  locale r = {}
  locale i = 0
  pour chaque c dans caracteres(STR(s))
    i += 1
    si BS_EST_LETTRE(c) ou c = "_" ou code(c) > 127 ou (c = "-" et i > 1) ou (contient("0123456789", c) et i > 1)
      inserer(r, c)
    sinonsi contient("0123456789", c)
      inserer(r, "\\" + minuscule(WLX_HEX(code(c))) + " ")
    sinon
      inserer(r, "\\" + c)
    finsi
  suivant
retourner joindre(r, "")

fonction TAG_P_CSS(t)
  && tag.css : select, select_one, iselect, filter, match, closest, escape
retourner WLX_OBJ("css", {_T = t})

fonction CSSO_SELECT(c, sel, limite)
retourner TAG_SELECT(lirebrut(c, "_T"), sel, limite)

fonction CSSO_SELECT_ONE(c, sel)
retourner TAG_SELECT_ONE(lirebrut(c, "_T"), sel)

fonction CSSO_MATCH(c, sel)
retourner TAG_CSS_MATCH(lirebrut(c, "_T"), sel)

fonction CSSO_FILTER(c, sel)
retourner TAG_CSS_FILTER(lirebrut(c, "_T"), sel)

fonction CSSO_CLOSEST(c, sel)
retourner TAG_CSS_CLOSEST(lirebrut(c, "_T"), sel)

fonction CSSO_ESCAPE(c, s)
retourner CSS_ESCAPE(s)

fonction CSSO_REPR(c)
retourner "<CSS>"
