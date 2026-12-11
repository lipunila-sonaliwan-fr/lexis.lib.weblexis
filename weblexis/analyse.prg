&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : analyse HTML / XML et construction de l'arbre (BeautifulSoup)
&&   "html.parser" : comme le html.parser de Python (aucune balise ajoutée, balises non fermées imbriquées)
&&   "lxml" / "html5lib" / "html5" : html, head et body ajoutés, fermetures implicites (p, li, td, option…)
&&   "xml" / "lxml-xml" : casse conservée, <a/> vides, espaces de noms préfixés

fonction BS_VIDES()
  && éléments vides (void) du HTML
  si WLX.vides = nul
    WLX.vides = {}
    pour chaque n dans decouper("area base br col embed hr img input keygen link menuitem meta param source track wbr basefont bgsound command frame image isindex nextid spacer", " ")
      WLX.vides[n] = vrai
    suivant
  finsi
retourner WLX.vides

fonction BS_EST_LETTRE(c)
  locale n = code(c)
retourner (n >= 65 et n <= 90) ou (n >= 97 et n <= 122)

fonction BS_EST_BLANC(c)
retourner c = " " ou c = car(10) ou c = car(9) ou c = car(13) ou c = car(12)

fonction BS_MULTI_ATTRS(nom_tag, nom_attr)
  && attributs à valeurs multiples (séparées par des espaces) du constructeur HTML
  si nom_attr = "class" ou nom_attr = "accesskey" ou nom_attr = "dropzone"
    retourner vrai
  finsi
  si (nom_tag = "a" ou nom_tag = "link") et (nom_attr = "rel" ou nom_attr = "rev")
    retourner vrai
  finsi
  si (nom_tag = "td" ou nom_tag = "th") et nom_attr = "headers"
    retourner vrai
  finsi
  si nom_tag = "form" et nom_attr = "accept-charset"
    retourner vrai
  finsi
  si nom_tag = "area" et nom_attr = "rel"
    retourner vrai
  finsi
  si nom_tag = "iframe" et nom_attr = "sandbox"
    retourner vrai
  finsi
  si nom_tag = "output" et nom_attr = "for"
    retourner vrai
  finsi
  si nom_tag = "object" et nom_attr = "archive"
    retourner vrai
  finsi
retourner faux

&& ------------------------------------------------------------------ entités

fonction BS_DECODER_ENTITES(s, mode)
  && mode "attribut" : html.unescape (attributs) ; "texte" : html.parser de BeautifulSoup ; "xml" : 5 entités + numériques
  si non contient(s, "&")
    retourner s
  finsi
  locale ent = BS_ENTITES()
  locale cs = caracteres(s)
  locale n = #cs
  locale r = {}
  locale i = 1
  tantque i <= n
    locale c = cs[i]
    si c <> "&"
      inserer(r, c)
      i += 1
      boucler
    finsi
    && &#123; &#x1F;
    si cs[i + 1] = "#"
      locale j = i + 2
      locale hexa = faux
      si cs[j] = "x" ou cs[j] = "X"
        hexa = vrai
        j += 1
      finsi
      locale chiffres = ""
      tantque j <= n et contient(sisinon(hexa, "0123456789abcdefABCDEF", "0123456789"), cs[j])
        chiffres = chiffres + cs[j]
        j += 1
      fintantque
      si chiffres <> ""
        locale v = nombre(sisinon(hexa, "0x", "") + chiffres) ou 65533
        si cs[j] = ";"
          j += 1
        finsi
        inserer(r, BS_CAR_NUMERIQUE(v, mode))
        i = j
        boucler
      finsi
      inserer(r, "&")
      i += 1
      boucler
    finsi
    && entité nommée
    locale j = i + 1
    locale nom = ""
    tantque j <= n et j - i <= 32 et (BS_EST_LETTRE(cs[j]) ou contient("0123456789", cs[j]) ou (mode = "texte" et contient("-.", cs[j])))
      nom = nom + cs[j]
      j += 1
    fintantque
    si nom = ""
      inserer(r, "&")
      i += 1
      boucler
    finsi
    locale pv = cs[j] = ";"
    si mode = "xml"
      locale x = {lt = "<", gt = ">", amp = "&", quot = '"', apos = "'"}
      si pv et x[majuscule(nom)] <> nul et nom = minuscule(nom)
        inserer(r, x[majuscule(nom)])
        i = j + 1
      sinon
        inserer(r, "&")
        i += 1
      finsi
      boucler
    finsi
    si mode = "texte"
      && html.parser : &nom (avec ou sans « ; ») ; inconnu → « &nom » (le « ; » est absorbé)
      si BS_EST_LETTRE(gauche(nom, 1))
        locale v = ent[nom + ";"]
        si v = nul
          v = ent[nom]
        finsi
        si v <> nul
          inserer(r, v)
        sinon
          inserer(r, "&" + nom)
        finsi
        i = sisinon(pv, j + 1, j)
      sinon
        inserer(r, "&")
        i += 1
      finsi
      boucler
    finsi
    && html.unescape : nom complet avec « ; », sinon le plus long préfixe connu sans « ; »
    si pv et ent[nom + ";"] <> nul
      inserer(r, ent[nom + ";"])
      i = j + 1
      boucler
    finsi
    locale trouve_ = faux
    pour k = #nom a 1 pas -1
      locale pre = gauche(nom, k)
      si ent[pre] <> nul
        inserer(r, ent[pre])
        i = i + 1 + k
        trouve_ = vrai
        sortir
      finsi
    suivant
    si non trouve_
      inserer(r, "&")
      i += 1
    finsi
  fintantque
retourner joindre(r, "")

fonction BS_CAR_NUMERIQUE(v, mode)
  si mode = "texte" et v >= 128 et v < 160
    && &#147; : interprété en Windows-1252, comme BeautifulSoup
    locale t = WLX_CP1252()
    retourner car(t[v - 127])
  finsi
  si v = 0 ou v > 1114111 ou (v >= 55296 et v <= 57343)
    retourner car(65533)
  finsi
  si mode = "attribut" et v >= 128 et v < 160
    locale t = WLX_CP1252()
    retourner car(t[v - 127])
  finsi
retourner car(v)

&& ------------------------------------------------------------------ constructeur

fonction BS_CONSTRUCTEUR(soupe, mode)
  locale b = {soupe = soupe, mode = mode, pile = {soupe}, texte = {}, fermes_vides = {}, conteneurs = {}, ouverts = {}, avant_body = vrai}
  b.xml = mode = "xml"
  b.html5 = mode = "html5"
  b.preserver = {pre = vrai, textarea = vrai}
  si b.xml
    b.preserver = {}
  finsi
retourner b

procedure BS_FIN_TEXTE(b, genre)
  && endData de BeautifulSoup : le texte accumulé devient une NavigableString
  si #b.texte = 0
    retourner
  finsi
  locale t = joindre(b.texte, "")
  b.texte = {}
  si genre = nul ou genre = "NavigableString"
    && un texte fait seulement d'espaces ASCII devient « \n » ou « »
    locale blanc = vrai
    pour chaque c dans caracteres(t)
      si non BS_EST_BLANC(c)
        blanc = faux
        sortir
      finsi
    suivant
    si blanc et b.html5 et b.avant_body et BS_H5_HORS_CONTENU(b)
      && html5 : espaces ignorés avant le corps
      retourner
    finsi
    si blanc
      locale preserve = faux
      pour chaque tg dans b.pile
        si b.preserver[majuscule(lirebrut(tg, "_NOM"))]
          preserve = vrai
        finsi
      suivant
      si non preserve
        t = sisinon(contient(t, car(10)), car(10), " ")
      finsi
    finsi
    genre = "NavigableString"
    si #b.conteneurs > 0
      genre = b.conteneurs[#b.conteneurs]
    finsi
  finsi
  si b.html5 et genre = "NavigableString" et b.avant_body et BS_H5_HORS_CONTENU(b)
    BS_H5_BODY(b)
  finsi
  locale parent_ = b.pile[#b.pile]
  locale enfants = lirebrut(parent_, "_ENFANTS")
  && fusion avec la chaîne précédente de même genre (cas d'un texte coupé)
  inserer(enfants, BS_NOUVELLE_CHAINE(t, genre, parent_))
retourner

fonction BS_H5_HORS_CONTENU(b)
  && le sommet de la pile est la soupe, html ou head (pas title, style, script…)
  locale n = lirebrut(b.pile[#b.pile], "_NOM")
retourner n = "[document]" ou n = "html" ou n = "head"

procedure BS_TEXTE(b, t)
  inserer(b.texte, t)
retourner

fonction BS_STRING_CONTAINER(nom)
  si nom = "script"
    retourner "Script"
  finsi
  si nom = "style"
    retourner "Stylesheet"
  finsi
  si nom = "template"
    retourner "TemplateString"
  finsi
  si nom = "rt"
    retourner "RubyTextString"
  finsi
  si nom = "rp"
    retourner "RubyParenthesisString"
  finsi
retourner nul

procedure BS_OUVRIR(b, nom, attrs, prefixe, auto_ferme, ligne_, colonne)
  && handle_starttag
  BS_FIN_TEXTE(b)
  si b.html5
    BS_H5_AVANT(b, nom)
    && html, head et body déjà créés : on complète leurs attributs
    locale existant = nul
    si nom = "html"
      existant = b.html_tag
    sinonsi nom = "head"
      existant = b.head_tag
    sinonsi nom = "body"
      existant = b.body_tag
    finsi
    si existant <> nul
      pour chaque k, v dans attrs
        si lirebrut(existant, "_ATTRS")[k] = nul
          ecrirebrut(lirebrut(existant, "_ATTRS"), k, v)
        finsi
      suivant
      si nom = "head"
        BS_H5_HEAD(b)
      finsi
      retourner
    finsi
  finsi
  locale parent_ = b.pile[#b.pile]
  locale t = BS_NOUVEAU_TAG(b.soupe, nom, attrs, prefixe, parent_)
  ecrirebrut(t, "_LIGNE", ligne_)
  ecrirebrut(t, "_COL", colonne)
  si non b.xml et BS_VIDES()[nom]
    ecrirebrut(t, "_VIDE", vrai)
  finsi
  inserer(lirebrut(parent_, "_ENFANTS"), t)
  inserer(b.pile, t)
  b.ouverts[nom] = (b.ouverts[nom] ou 0) + 1
  si b.html5
    si nom = "html"
      b.html_tag = t
    sinonsi nom = "head"
      b.head_tag = t
    sinonsi nom = "body"
      b.body_tag = t
      b.avant_body = faux
    finsi
  finsi
  si non b.xml et BS_STRING_CONTAINER(nom) <> nul
    inserer(b.conteneurs, BS_STRING_CONTAINER(nom))
    ecrirebrut(t, "_CONTENEUR", vrai)
  finsi
  si auto_ferme
    && élément est_vide : fermé tout de suite
    BS_DEPILER(b)
  finsi
retourner

procedure BS_DEPILER(b)
  locale t = retirer(b.pile)
  locale nom = lirebrut(t, "_NOM")
  b.ouverts[nom] = (b.ouverts[nom] ou 1) - 1
  si lirebrut(t, "_CONTENEUR")
    retirer(b.conteneurs)
  finsi
retourner

procedure BS_FERMER(b, nom)
  && handle_endtag : dépile jusqu'à la balise de ce nom (rien si elle n'est pas ouverte)
  BS_FIN_TEXTE(b)
  si (b.ouverts[nom] ou 0) <= 0
    retourner
  finsi
  tantque #b.pile > 1
    locale t = b.pile[#b.pile]
    BS_DEPILER(b)
    si lirebrut(t, "_NOM") = nom
      sortir
    finsi
  fintantque
retourner

&& ------------------------------------------------------------------ règles HTML5 (approchées)

procedure BS_H5_AVANT(b, nom)
  && html / head / body implicites et fermetures implicites avant une balise ouvrante
  si nom = "html"
    retourner
  finsi
  BS_H5_HTML(b)
  locale tete = {title = vrai, meta = vrai, link = vrai, style = vrai, script = vrai, base = vrai, noscript = vrai, template = vrai}
  si nom = "head"
    retourner
  finsi
  si b.avant_body
    si tete[majuscule(nom)] et nom <> "noscript"
      BS_H5_HEAD(b)
      retourner
    finsi
    si nom = "body"
      BS_H5_FERMER_HEAD(b)
      b.avant_body = faux
      retourner
    finsi
    BS_H5_BODY(b)
  finsi
  locale ferme_p = {address = vrai, article = vrai, aside = vrai, blockquote = vrai, details = vrai, div = vrai, dl = vrai, fieldset = vrai, figcaption = vrai, figure = vrai, footer = vrai, form = vrai, h1 = vrai, h2 = vrai, h3 = vrai, h4 = vrai, h5 = vrai, h6 = vrai, header = vrai, hr = vrai, main = vrai, menu = vrai, nav = vrai, ol = vrai, p = vrai, pre = vrai, section = vrai, table = vrai, ul = vrai, li = vrai, dd = vrai, dt = vrai}
  si ferme_p[majuscule(nom)]
    BS_H5_FERMER_SI_OUVERT(b, "p", {button = vrai, table = vrai, td = vrai, th = vrai, div = vrai, li = vrai})
  finsi
  si nom = "li"
    BS_H5_FERMER_SI_OUVERT(b, "li", {ul = vrai, ol = vrai, menu = vrai})
  sinonsi nom = "dt" ou nom = "dd"
    BS_H5_FERMER_SI_OUVERT(b, "dt", {dl = vrai})
    BS_H5_FERMER_SI_OUVERT(b, "dd", {dl = vrai})
  sinonsi nom = "option"
    BS_H5_FERMER_SI_OUVERT(b, "option", {select = vrai, optgroup = vrai, datalist = vrai})
  sinonsi nom = "optgroup"
    BS_H5_FERMER_SI_OUVERT(b, "option", {select = vrai})
    BS_H5_FERMER_SI_OUVERT(b, "optgroup", {select = vrai})
  sinonsi nom = "tr"
    BS_H5_FERMER_SI_OUVERT(b, "td", {table = vrai, tr = vrai})
    BS_H5_FERMER_SI_OUVERT(b, "th", {table = vrai, tr = vrai})
    BS_H5_FERMER_SI_OUVERT(b, "tr", {table = vrai, tbody = vrai, thead = vrai, tfoot = vrai})
  sinonsi nom = "td" ou nom = "th"
    BS_H5_FERMER_SI_OUVERT(b, "td", {table = vrai, tr = vrai})
    BS_H5_FERMER_SI_OUVERT(b, "th", {table = vrai, tr = vrai})
  sinonsi nom = "tbody" ou nom = "thead" ou nom = "tfoot"
    pour chaque x dans {"td", "th", "tr", "tbody", "thead", "tfoot"}
      BS_H5_FERMER_SI_OUVERT(b, x, {table = vrai})
    suivant
  finsi
retourner

procedure BS_H5_FERMER_SI_OUVERT(b, nom, bornes)
  && ferme « nom » s'il est ouvert avant d'atteindre une borne
  pour i = #b.pile a 2 pas -1
    locale n = lirebrut(b.pile[i], "_NOM")
    si n = nom
      tantque #b.pile >= i
        BS_DEPILER(b)
      fintantque
      retourner
    finsi
    si bornes[majuscule(n)]
      retourner
    finsi
  suivant
retourner

procedure BS_H5_HTML(b)
  si b.html_tag = nul
    locale soupe = b.soupe
    locale t = BS_NOUVEAU_TAG(soupe, "html", {}, nul, soupe)
    inserer(lirebrut(soupe, "_ENFANTS"), t)
    inserer(b.pile, t)
    b.ouverts["html"] = 1
    b.html_tag = t
  finsi
retourner

procedure BS_H5_HEAD(b)
  BS_H5_HTML(b)
  si b.head_tag = nul
    locale t = BS_NOUVEAU_TAG(b.soupe, "head", {}, nul, b.html_tag)
    inserer(lirebrut(b.html_tag, "_ENFANTS"), t)
    b.head_tag = t
  finsi
  && on (re)ouvre head s'il n'est pas déjà au sommet
  si b.pile[#b.pile] <> b.head_tag
    locale dans = faux
    pour chaque t dans b.pile
      si t = b.head_tag
        dans = vrai
      finsi
    suivant
    si non dans
      tantque #b.pile > 2
        BS_DEPILER(b)
      fintantque
      inserer(b.pile, b.head_tag)
      b.ouverts["head"] = 1
    finsi
  finsi
retourner

procedure BS_H5_FERMER_HEAD(b)
  si b.head_tag <> nul
    pour i = #b.pile a 1 pas -1
      si b.pile[i] = b.head_tag
        tantque #b.pile >= i
          BS_DEPILER(b)
        fintantque
        sortir
      finsi
    suivant
  finsi
retourner

procedure BS_H5_BODY(b)
  && ouvre body (implicite) à la première balise ou au premier texte de contenu
  si non b.avant_body
    retourner
  finsi
  b.avant_body = faux
  BS_H5_HTML(b)
  BS_H5_HEAD(b)
  BS_H5_FERMER_HEAD(b)
  locale t = BS_NOUVEAU_TAG(b.soupe, "body", {}, nul, b.html_tag)
  inserer(lirebrut(b.html_tag, "_ENFANTS"), t)
  inserer(b.pile, t)
  b.ouverts["body"] = 1
  b.body_tag = t
retourner

&& ------------------------------------------------------------------ lecture du texte source

procedure BS_ANALYSER(soupe, markup, mode)
  locale b = BS_CONSTRUCTEUR(soupe, mode)
  locale cs = caracteres(markup)
  locale n = #cs
  locale i = 1
  locale ligne_ = 1
  locale debut_ligne = 1
  locale brut_fin = nul
  tantque i <= n
    locale c = cs[i]
    && contenu brut de script / style
    si brut_fin <> nul
      locale j = i
      locale trouve_ = 0
      tantque j <= n
        si cs[j] = "<" et cs[j + 1] = "/"
          locale nm = ""
          pour k = 0 a #brut_fin - 1
            nm = nm + (cs[j + 2 + k] ou "")
          suivant
          si minuscule(nm) = brut_fin et (j + 2 + #brut_fin > n ou non BS_EST_LETTRE(cs[j + 2 + #brut_fin]))
            trouve_ = j
            sortir
          finsi
        finsi
        j += 1
      fintantque
      si trouve_ = 0
        trouve_ = n + 1
      finsi
      si trouve_ > i
        locale t = {}
        pour k = i a trouve_ - 1
          inserer(t, cs[k])
        suivant
        BS_TEXTE(b, joindre(t, ""))
      finsi
      i = trouve_
      brut_fin = nul
      boucler
    finsi
    si c <> "<"
      locale j = i
      locale t = {}
      tantque j <= n et cs[j] <> "<"
        inserer(t, cs[j])
        si cs[j] = car(10)
          ligne_ += 1
          debut_ligne = j + 1
        finsi
        j += 1
      fintantque
      BS_TEXTE(b, BS_DECODER_ENTITES(joindre(t, ""), sisinon(b.xml, "xml", sisinon(b.html5, "attribut", "texte"))))
      i = j
      boucler
    finsi
    locale c2 = cs[i + 1] ou ""
    && commentaire
    si c2 = "!" et cs[i + 2] = "-" et cs[i + 3] = "-"
      locale j = i + 4
      locale t = {}
      tantque j <= n et non (cs[j] = "-" et cs[j + 1] = "-" et cs[j + 2] = ">")
        inserer(t, cs[j])
        j += 1
      fintantque
      BS_FIN_TEXTE(b)
      BS_TEXTE(b, joindre(t, ""))
      BS_FIN_TEXTE(b, "Comment")
      i = j + 3
      boucler
    finsi
    && CDATA
    si c2 = "!" et cs[i + 2] = "[" et majuscule(joindre({cs[i + 3], cs[i + 4], cs[i + 5], cs[i + 6], cs[i + 7], cs[i + 8]}, "")) = "CDATA["
      locale j = i + 9
      locale t = {}
      tantque j <= n et non (cs[j] = "]" et cs[j + 1] = "]" et cs[j + 2] = ">")
        inserer(t, cs[j])
        j += 1
      fintantque
      si b.xml
        BS_TEXTE(b, joindre(t, ""))
      sinon
        BS_FIN_TEXTE(b)
        BS_TEXTE(b, joindre(t, ""))
        BS_FIN_TEXTE(b, "CData")
      finsi
      i = j + 3
      boucler
    finsi
    && déclaration (DOCTYPE) ou commentaire factice
    si c2 = "!"
      locale j = i + 2
      locale t = {}
      tantque j <= n et cs[j] <> ">"
        inserer(t, cs[j])
        j += 1
      fintantque
      locale d = joindre(t, "")
      BS_FIN_TEXTE(b)
      si majuscule(gauche(d, 7)) = "DOCTYPE"
        d = rognerg(souschaine(d, 8))
        BS_TEXTE(b, d)
        BS_FIN_TEXTE(b, "Doctype")
      sinon
        BS_TEXTE(b, d)
        BS_FIN_TEXTE(b, sisinon(b.xml, "Declaration", "Comment"))
      finsi
      i = j + 1
      boucler
    finsi
    && instruction de traitement
    si c2 = "?"
      locale j = i + 2
      locale t = {}
      tantque j <= n et cs[j] <> ">"
        inserer(t, cs[j])
        j += 1
      fintantque
      locale d = joindre(t, "")
      BS_FIN_TEXTE(b)
      si b.xml
        si finitpar(d, "?")
          d = gauche(d, #d - 1)
        finsi
        si non commencepar(minuscule(d), "xml ") et minuscule(d) <> "xml"
          BS_TEXTE(b, d)
          BS_FIN_TEXTE(b, "XMLProcessingInstruction")
        finsi
      sinon
        BS_TEXTE(b, d)
        BS_FIN_TEXTE(b, "ProcessingInstruction")
      finsi
      i = j + 1
      boucler
    finsi
    && balise fermante
    si c2 = "/"
      si BS_EST_LETTRE(cs[i + 2] ou "")
        locale j = i + 2
        locale nom = ""
        tantque j <= n et non BS_EST_BLANC(cs[j]) et cs[j] <> ">" et cs[j] <> "/"
          nom = nom + cs[j]
          j += 1
        fintantque
        tantque j <= n et cs[j] <> ">"
          j += 1
        fintantque
        si non b.xml
          nom = minuscule(nom)
        finsi
        si b.xml
          locale p = position(":", nom)
          si p > 0
            nom = souschaine(nom, p + 1)
          finsi
        finsi
        && </br> après un <br> déjà fermé : ignoré une fois
        locale deja = faux
        pour k = 1 a #b.fermes_vides
          si b.fermes_vides[k] = nom
            retirer(b.fermes_vides, k)
            deja = vrai
            sortir
          finsi
        suivant
        si b.html5 et (nom = "body" ou nom = "html")
          deja = vrai
        finsi
        si non deja
          BS_FERMER(b, nom)
        finsi
        i = j + 1
        boucler
      finsi
      si cs[i + 2] = ">"
        i += 3
        boucler
      finsi
      && </ suivi d'autre chose : commentaire factice
      locale j = i + 2
      locale t = {}
      tantque j <= n et cs[j] <> ">"
        inserer(t, cs[j])
        j += 1
      fintantque
      BS_FIN_TEXTE(b)
      BS_TEXTE(b, joindre(t, ""))
      BS_FIN_TEXTE(b, "Comment")
      i = j + 1
      boucler
    finsi
    && balise ouvrante
    si BS_EST_LETTRE(c2)
      locale lig = ligne_, col = i - debut_ligne
      locale j = i + 1
      locale nom = ""
      tantque j <= n et non BS_EST_BLANC(cs[j]) et cs[j] <> ">" et cs[j] <> "/"
        nom = nom + cs[j]
        j += 1
      fintantque
      locale attrs = {}
      locale ordre = {}
      locale auto_ferme = faux
      tantque j <= n
        tantque j <= n et (BS_EST_BLANC(cs[j]) ou (cs[j] = "/" et cs[j + 1] <> ">"))
          si cs[j] = car(10)
            ligne_ += 1
            debut_ligne = j + 1
          finsi
          j += 1
        fintantque
        si j > n
          sortir
        finsi
        si cs[j] = ">"
          j += 1
          sortir
        finsi
        si cs[j] = "/" et cs[j + 1] = ">"
          auto_ferme = vrai
          j += 2
          sortir
        finsi
        locale an = cs[j]
        j += 1
        tantque j <= n et non BS_EST_BLANC(cs[j]) et cs[j] <> ">" et cs[j] <> "=" et non (cs[j] = "/" et cs[j + 1] = ">")
          an = an + cs[j]
          j += 1
        fintantque
        locale k = j
        tantque k <= n et BS_EST_BLANC(cs[k])
          k += 1
        fintantque
        locale av = nul
        si cs[k] = "="
          k += 1
          tantque k <= n et BS_EST_BLANC(cs[k])
            k += 1
          fintantque
          locale q = cs[k]
          locale t = {}
          si q = '"' ou q = "'"
            k += 1
            tantque k <= n et cs[k] <> q
              inserer(t, cs[k])
              si cs[k] = car(10)
                ligne_ += 1
                debut_ligne = k + 1
              finsi
              k += 1
            fintantque
            k += 1
          sinon
            tantque k <= n et non BS_EST_BLANC(cs[k]) et cs[k] <> ">"
              inserer(t, cs[k])
              k += 1
            fintantque
          finsi
          av = BS_DECODER_ENTITES(joindre(t, ""), sisinon(b.xml, "xml", "attribut"))
          j = k
        finsi
        si non b.xml
          an = minuscule(an)
        finsi
        si attrs[an] = nul
          inserer(ordre, an)
        finsi
        attrs[an] = av ou ""
      fintantque
      si non b.xml
        nom = minuscule(nom)
      finsi
      locale prefixe = nul
      si b.xml
        locale p = position(":", nom)
        si p > 0
          prefixe = gauche(nom, p - 1)
          nom = souschaine(nom, p + 1)
        finsi
      finsi
      && attributs dans l'ordre du source, valeurs multiples (class…) en listes
      locale a2 = {}
      pour chaque an dans ordre
        locale v = attrs[an]
        si non b.xml et BS_MULTI_ATTRS(nom, an)
          locale l = WLX_LISTE({})
          pour chaque morceau dans BS_MOTS(v)
            inserer(l, morceau)
          suivant
          v = l
        finsi
        ecrirebrut(a2, an, v)
      suivant
      si b.xml
        BS_OUVRIR(b, nom, a2, prefixe, auto_ferme, lig, col)
        si auto_ferme
          ecrirebrut(lirebrut(b.pile[#b.pile], "_ENFANTS")[#lirebrut(b.pile[#b.pile], "_ENFANTS")], "_VIDE", vrai)
        finsi
      sinonsi auto_ferme
        && <x/> : ouverture puis fermeture
        BS_OUVRIR(b, nom, a2, nul, faux, lig, col)
        BS_FERMER(b, nom)
      sinon
        locale est_vide = BS_VIDES()[nom] = vrai
        BS_OUVRIR(b, nom, a2, nul, est_vide, lig, col)
        si est_vide
          inserer(b.fermes_vides, nom)
        finsi
        si nom = "script" ou nom = "style"
          brut_fin = nom
        finsi
      finsi
      i = j
      boucler
    finsi
    && « < » isolé : du texte
    BS_TEXTE(b, "<")
    i += 1
  fintantque
  BS_FIN_TEXTE(b)
  si b.html5
    BS_H5_BODY(b)
  finsi
retourner

fonction BS_MOTS(v)
  && mots séparés par des espaces
  locale r = {}
  locale cour = ""
  pour chaque c dans caracteres(v ou "")
    si BS_EST_BLANC(c)
      si cour <> ""
        inserer(r, cour)
      finsi
      cour = ""
    sinon
      cour = cour + c
    finsi
  suivant
  si cour <> ""
    inserer(r, cour)
  finsi
retourner r
