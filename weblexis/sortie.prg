&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : sorties de BeautifulSoup — str(), decode(), prettify(), encode(), formateurs
&&   formateurs : "minimal" (défaut), "html" (entités nommées), "html5" (<br>, attributs booléens), nul / faux (aucun)

fonction HTMLFORMATTER(o)
  && HTMLFormatter({indent = 4, entity_substitution = "html" | @F, void_element_close_prefix = "/", empty_attributes_are_booleans = faux})
  locale f = BS_FORMATEUR("minimal")
  f = copier(f)
  si o <> nul
    locale ind = WLX_OPT(o, "indent", nul)
    si type(ind) = "nombre"
      f.indent = espace(ind)
    sinonsi type(ind) = "chaine"
      f.indent = ind
    finsi
    locale subst_ = WLX_OPT(o, "entity_substitution", nul)
    si subst_ <> nul
      f.subst = subst_
    finsi
    si WLX_A_OPT(o, "void_element_close_prefix")
      f.vide = WLX_OPT(o, "void_element_close_prefix", "")
      si f.vide = WLX.none
        f.vide = ""
      finsi
    finsi
    f.booleens = WLX_OPT(o, "empty_attributes_are_booleans", f.booleens)
  finsi
retourner WLX_OBJ("formatter", {_F = f})

fonction XMLFORMATTER(o)
  locale h = HTMLFORMATTER(o)
  lirebrut(h, "_F").xml = vrai
retourner h

fonction FMT_REPR(f)
retourner "<Formatter>"

fonction BS_FORMATEUR(nom)
  && nom → {subst, indent, vide, booleens, cdata, xml}
  si WLX_EST(nom, "formatter")
    retourner lirebrut(nom, "_F")
  finsi
  si type(nom) = "procedure"
    retourner {subst = nom, indent = " ", vide = "/", booleens = faux}
  finsi
  si nom = faux ou nom = WLX.none
    retourner {subst = nul, indent = " ", vide = "/", booleens = faux}
  finsi
  locale n = minuscule(STR(nom ou "minimal"))
  si n = "html"
    retourner {subst = "html", indent = " ", vide = "/", booleens = faux}
  finsi
  si n = "html5"
    retourner {subst = "html", indent = " ", vide = "", booleens = vrai}
  finsi
retourner {subst = "minimal", indent = " ", vide = "/", booleens = faux}

fonction BS_SUBSTITUER(f, s, parent_nom, xml)
  && remplacement des caractères selon le formateur
  si f.subst = nul ou s = ""
    retourner s
  finsi
  si non xml et (parent_nom = "script" ou parent_nom = "style")
    retourner s
  finsi
  si type(f.subst) = "procedure"
    retourner STR(appeler(f.subst, s))
  finsi
  si f.subst = "html"
    locale noms = BS_NOMS_HTML4()
    locale r = {}
    pour chaque c dans caracteres(s)
      locale n = code(c)
      si c = "&"
        inserer(r, "&amp;")
      sinonsi c = "<"
        inserer(r, "&lt;")
      sinonsi c = ">"
        inserer(r, "&gt;")
      sinonsi n > 127 et noms[n] <> nul
        inserer(r, "&" + noms[n] + ";")
      sinon
        inserer(r, c)
      finsi
    suivant
    retourner joindre(r, "")
  finsi
  si non contient(s, "&") et non contient(s, "<") et non contient(s, ">")
    retourner s
  finsi
retourner remplacertexte(remplacertexte(remplacertexte(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")

fonction BS_SORTIE_CHAINE(c, f)
  && output_ready : préfixe + texte (remplacé pour les NavigableString) + suffixe
  locale g = lirebrut(c, "_GENRE")
  locale s = lirebrut(c, "_S")
  si g = "Comment"
    retourner "<!--" + s + "-->"
  finsi
  si g = "CData"
    retourner "<![CDATA[" + s + "]]>"
  finsi
  si g = "Doctype"
    retourner "<!DOCTYPE " + s + ">" + car(10)
  finsi
  si g = "Declaration" ou g = "XMLProcessingInstruction"
    retourner "<?" + s + "?>"
  finsi
  si g = "ProcessingInstruction"
    retourner "<?" + s + ">"
  finsi
  locale p = lirebrut(c, "_PARENT")
  locale pn = nul
  locale xml = faux
  si p <> nul
    pn = lirebrut(p, "_NOM")
    xml = TAG_P_IS_XML(p)
  finsi
retourner BS_SUBSTITUER(f, s, pn, xml)

fonction BS_BALISE_OUVRANTE(t, f)
  locale nom = lirebrut(t, "_NOM")
  si lirebrut(t, "_PREFIXE") <> nul
    nom = lirebrut(t, "_PREFIXE") + ":" + nom
  finsi
  locale l = {"<" + nom}
  locale a = lirebrut(t, "_ATTRS")
  locale ks = {}
  pour chaque k, v dans a
    inserer(ks, k)
  suivant
  && les attributs sont triés, comme le fait BeautifulSoup
  trier(ks, @JSON_CLE_AVANT)
  locale xml = TAG_P_IS_XML(t)
  pour chaque k dans ks
    locale v = a[k]
    si v = nul ou v = WLX.none
      inserer(l, " " + k)
    sinon
      si type(v) = "table"
        v = joindre(v, " ")
      sinon
        v = STR(v)
      finsi
      si f.booleens et v = ""
        inserer(l, " " + k)
      sinon
        v = BS_SUBSTITUER(f, v, nul, xml)
        locale q = '"'
        si contient(v, '"')
          si contient(v, "'")
            v = remplacertexte(v, '"', "&quot;")
          sinon
            q = "'"
          finsi
        finsi
        inserer(l, " " + k + "=" + q + v + q)
      finsi
    finsi
  suivant
  si TAG_P_IS_EMPTY_ELEMENT(t)
    inserer(l, sisinon(xml, "/", f.vide) + ">")
  sinon
    inserer(l, ">")
  finsi
retourner joindre(l, "")

fonction BS_BALISE_FERMANTE(t)
  si TAG_P_IS_EMPTY_ELEMENT(t)
    retourner ""
  finsi
  locale nom = lirebrut(t, "_NOM")
  si lirebrut(t, "_PREFIXE") <> nul
    nom = lirebrut(t, "_PREFIXE") + ":" + nom
  finsi
retourner "</" + nom + ">"

fonction BS_PRESERVER(t)
  && pre et textarea ne sont pas réindentés (HTML)
  locale n = lirebrut(t, "_NOM")
retourner non TAG_P_IS_XML(t) et (n = "pre" ou n = "textarea")

fonction BS_INDENT(f, n)
  si n = nul ou n <= 0
    retourner ""
  finsi
retourner repliquer(f.indent, n)

fonction BS_RENDU(rac, niveau, f, contenu_seul)
  && Tag.decode de BeautifulSoup (4.11), écrit sans récursion
  locale pieces = {}
  locale pile = {}
  locale suivant_racine = faux
  si non contenu_seul et non lirebrut(rac, "_CACHE")
    suivant_racine = TAG_P_NEXT_SIBLING(rac) <> WLX.none
  finsi
  inserer(pile, {n = rac, l = niveau, etape = 0, suivant = suivant_racine, seul = contenu_seul})
  tantque #pile > 0
    locale fr = pile[#pile]
    locale t = fr.n
    si fr.etape = 0
      locale cache = lirebrut(t, "_CACHE") = vrai ou fr.seul
      locale joli = fr.l <> nul et non BS_PRESERVER(t)
      fr.joli = joli
      fr.cache = cache
      si fr.seul
        && decode_contents(niveau) : le niveau est celui des enfants
        fr.lc = fr.l
        fr.joli = faux
      sinon
        fr.lc = sisinon(joli, sisinon(fr.l = nul, 0, fr.l) + 1, nul)
      finsi
      si non cache
        si fr.l <> nul
          inserer(pieces, BS_INDENT(f, fr.l - 1))
        finsi
        inserer(pieces, BS_BALISE_OUVRANTE(t, f))
        si joli
          inserer(pieces, car(10))
        finsi
      finsi
      fr.debut = #pieces
      fr.i = 1
      fr.etape = 1
    sinonsi fr.etape = 1
      locale enfants = lirebrut(t, "_ENFANTS")
      si fr.i > #enfants
        fr.etape = 2
      sinon
        locale c = enfants[fr.i]
        fr.i += 1
        si WLX_EST(c, "tag")
          inserer(pile, {n = c, l = fr.lc, etape = 0, suivant = fr.i <= #enfants, seul = faux})
        sinon
          locale texte_ = BS_SORTIE_CHAINE(c, f)
          locale preserve = BS_PRESERVER(t)
          si texte_ <> "" et fr.lc <> nul et fr.lc <> 0 et non preserve
            texte_ = STRIP(texte_)
          finsi
          si texte_ <> ""
            si fr.lc <> nul et non preserve
              inserer(pieces, BS_INDENT(f, fr.lc - 1))
            finsi
            inserer(pieces, texte_)
            si fr.lc <> nul et non preserve
              inserer(pieces, car(10))
            finsi
          finsi
        finsi
      finsi
    sinon
      si non fr.cache
        locale fermante = BS_BALISE_FERMANTE(t)
        si fr.joli
          && le contenu non vide doit finir par une fin de ligne
          locale dernier = ""
          pour k = #pieces a fr.debut + 1 pas -1
            si pieces[k] <> ""
              dernier = pieces[k]
              sortir
            finsi
          suivant
          si dernier <> "" et droite(dernier, 1) <> car(10)
            inserer(pieces, car(10))
          finsi
          si fermante <> ""
            inserer(pieces, BS_INDENT(f, fr.l - 1))
          finsi
        finsi
        inserer(pieces, fermante)
        si fr.l <> nul et fermante <> "" et fr.suivant
          inserer(pieces, car(10))
        finsi
      finsi
      retirer(pile)
    finsi
  fintantque
retourner joindre(pieces, "")

fonction TAG_DECODE(t, joli, formateur)
  && str(tag) ; decode(pretty_print, formatter = "minimal")
  si type(joli) = "table"
    formateur = WLX_OPT(joli, "formatter", nul)
    joli = WLX_OPT(joli, "pretty_print", WLX_OPT(joli, "indent_level", nul))
  sinonsi type(joli) = "chaine" ou WLX_EST(joli, "formatter")
    formateur = joli
    joli = nul
  finsi
  si WLX_EST(t, "chaine")
    retourner BS_SORTIE_CHAINE(t, BS_FORMATEUR(formateur ou "minimal"))
  finsi
  locale f = BS_FORMATEUR(sisinon(formateur = nul, "minimal", formateur))
  si formateur = faux
    f = BS_FORMATEUR(faux)
  finsi
  locale niveau = nul
  si joli = vrai
    niveau = sisinon(lirebrut(t, "_EST_SOUPE"), 0, 1)
  sinonsi type(joli) = "nombre"
    niveau = joli
  finsi
  locale prefixe = ""
  si lirebrut(t, "_EST_SOUPE") et lirebrut(t, "_XML")
    prefixe = '<?xml version="1.0" encoding="utf-8"?>' + car(10)
  finsi
retourner prefixe + BS_RENDU(t, niveau, f, faux)

fonction TAG_PRETTIFY(t, encodage, formateur)
  && prettify(encoding = nul, formatter = "minimal")
  si type(encodage) = "table"
    formateur = WLX_OPT(encodage, "formatter", nul)
    encodage = WLX_OPT(encodage, "encoding", nul)
  sinonsi encodage <> nul et (WLX_EST(encodage, "formatter") ou contient({"minimal", "html", "html5"}, encodage))
    formateur = encodage
    encodage = nul
  finsi
  locale r = TAG_DECODE(t, vrai, formateur)
  si encodage <> nul
    r = WLX_ENCODER(r, encodage)
  finsi
retourner r

fonction TAG_ENCODE(t, encodage, formateur)
  && encode("utf-8") : octets
retourner WLX_ENCODER(TAG_DECODE(t, faux, formateur), encodage ou "utf-8")

fonction TAG_DECODE_CONTENTS(t, niveau, formateur)
  && decode_contents(indent_level = nul, formatter = "minimal")
  si type(niveau) = "table"
    formateur = WLX_OPT(niveau, "formatter", nul)
    niveau = WLX_OPT(niveau, "indent_level", nul)
  sinonsi type(niveau) = "chaine"
    formateur = niveau
    niveau = nul
  finsi
retourner BS_RENDU(t, niveau, BS_FORMATEUR(sisinon(formateur = nul, "minimal", formateur)), vrai)

fonction TAG_ENCODE_CONTENTS(t, niveau, encodage, formateur)
retourner WLX_ENCODER(TAG_DECODE_CONTENTS(t, niveau, formateur), encodage ou "utf-8")

fonction TAG_REPR(t)
retourner TAG_DECODE(t)
