&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : BeautifulSoup — analyser, naviguer, chercher

procedure EX_SOUPE_DEBUT
  && Premiers pas : analyser un document et accéder aux balises
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  print(soupe.title)
  print(soupe.title.name, "|", soupe.title.string, "|", soupe.title.parent.name)
  print(soupe.p)
  print(soupe.p["class"])
  print(soupe.a)
  print(soupe:find_all("a"))
  print(soupe:find({id = "lien3"}))
  pour chaque lien dans soupe:find_all("a")
    print(lien:get("href"))
  suivant
retourner

procedure EX_GET_TEXT
  && Extraire le texte : get_text, séparateur, strip, .text, .string, stripped_strings
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  locale p = soupe:find("p", "histoire")
  print(web.repr(p.text))
  print(p:get_text(" ", vrai))
  print(p:get_text({separator = " | ", strip = vrai}))
  print("string d'un <a> :", p.a.string, "| d'un <p> à plusieurs enfants :", p.string)
  print(web.list(soupe.stripped_strings))
retourner

procedure EX_ENFANTS
  && Descendre dans l'arbre : contents, children, descendants, balises par nom
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  locale head = soupe.head
  print(head.contents, "| nombre :", #head.contents)
  print(head.contents[1].contents)
  print("titre par chaînage :", soupe.html.head.title.string)
  locale p = soupe:find("p", "histoire")
  pour chaque enfant dans p.children
    print("  ", web.ljust(web.type_noeud(enfant), 16), web.repr(enfant))
  suivant
  print(#soupe.descendants, "descendants dans le document,", #soupe.p.descendants, "dans le premier <p>")
retourner

procedure EX_PARENTS_FRERES
  && Remonter et se déplacer latéralement : parent, parents, frères suivants et précédents
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  locale lien = soupe:find("a", {id = "lien2"})
  print("parent :", lien.parent.name, lien.parent["class"])
  locale noms = {}
  pour chaque p dans lien.parents
    inserer(noms, p.name)
  suivant
  print("ancêtres :", web.list(noms))
  print("frère suivant :", web.repr(lien.next_sibling))
  print("frère suivant du suivant :", lien.next_sibling.next_sibling)
  print("frère précédent :", web.repr(lien.previous_sibling))
  print("frères suivants (balises) :", lien:find_next_siblings("a"))
  print("élément suivant :", web.repr(lien.next_element), "→", web.repr(lien.next_element.next_element))
  print("élément précédent :", web.repr(lien.previous_element))
retourner

procedure EX_FIND_ALL
  && find_all : nom, liste de noms, vrai, regex, attributs, class_, string, limit, recursive
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  print("b                 :", soupe:find_all("b"))
  print("{a, b}            :", #soupe:find_all({"a", "b"}), "balises")
  print("regex ^t          :", web.list_noms(soupe:find_all(web.re_compile("^t"))))
  print("vrai              :", #soupe:find_all(vrai), "balises")
  print("class_ = titre    :", soupe:find_all({class_ = "titre"}))
  print("2e arg = classe   :", #soupe:find_all("p", "histoire"))
  print("attrs href regex  :", #soupe:find_all({href = web.re_compile("lacie|tillie")}))
  print("id présent        :", #soupe:find_all({id = vrai}))
  print("string            :", soupe:find_all({string = {"Elsie", "Tillie"}}))
  print("string regex      :", soupe:find_all({string = web.re_compile("puits")}))
  print("limit = 2         :", soupe:find_all("a", {limit = 2}))
  print("non récursif      :", soupe.html:find_all("title", {recursive = faux}), soupe.html.head:find_all("title", {recursive = faux}))
  print("appel direct      :", #soupe("a"), "| find :", soupe:find("a", {string = "Lacie"}))
retourner

procedure EX_FIND_FONCTION
  && Filtres personnalisés : une procédure qui reçoit la balise (ou la valeur de l'attribut)
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  print("class sans id :", soupe:find_all(@CLASSE_SANS_ID))
  print("href hors lacie :", soupe:find_all({href = @PAS_LACIE}))
  print("texte entouré de chaînes :", soupe:find_all(@ENTRE_CHAINES))
retourner

fonction CLASSE_SANS_ID(tag)
retourner tag:has_attr("class") et non tag:has_attr("id")

fonction PAS_LACIE(href)
retourner href <> NONE et non contient(href, "lacie")

fonction ENTRE_CHAINES(tag)
  && balises dont les deux voisins sont des chaînes
retourner web.type_noeud(tag.previous_sibling) = "NavigableString" et web.type_noeud(tag.next_sibling) = "NavigableString"

procedure EX_FIND_AUTRES
  && find_parent(s), find_next_sibling(s), find_previous_sibling(s), find_all_next, find_previous
  locale soupe = web.BeautifulSoup(DOC_LOIR(), "html.parser")
  locale elsie = soupe:find({string = "Elsie"})
  print(web.repr(elsie), "→ parent <a> :", elsie:find_parent("a")["id"], "| parent <p> :", elsie:find_parent("p")["class"])
  locale lien1 = soupe:find("a", {id = "lien1"})
  print("frère suivant <a> :", lien1:find_next_sibling("a")["id"], "| tous :", #lien1:find_next_siblings("a"))
  print("frère précédent <a> du 3e :", soupe:find({id = "lien3"}):find_previous_sibling("a")["id"])
  print("tous les <p> après le titre :", #soupe.b:find_all_next("p"))
  print("chaînes suivantes :", soupe:find({id = "lien3"}):find_all_next({string = vrai}, {limit = 2}))
  print("<p> précédent du dernier lien :", soupe:find({id = "lien3"}):find_previous("p")["class"])
  print("tous les éléments précédents :", #soupe:find({id = "lien3"}):find_all_previous())
retourner

procedure EX_ATTRIBUTS
  && Attributs : attrs, ["…"], get, valeurs multiples (class), has_attr, modification
  locale soupe = web.BeautifulSoup([[<a href="/x" class="btn  btn-primaire" rel="next nofollow" data-id="7" title='Dire "oui"'>Suivant</a>]], "html.parser")
  locale a = soupe.a
  print(a.attrs)
  print("class :", a["class"], "| rel :", a["rel"], "| data-id :", a["data-id"], "| title :", a["title"])
  print("get absent :", a:get("target"), "| get avec défaut :", a:get("target", "_self"))
  print("has_attr :", a:has_attr("href"), a:has_attr("target"), "| get_attribute_list :", a:get_attribute_list("href"))
  a["target"] = "_blank"
  a["class"] = {"btn", "actif"}
  a["data-id"] = nul
  print(a)
  locale p = web.BeautifulSoup('<p class="a b" id="x">t</p>', "xml").p
  print("en XML, class reste un texte :", web.repr(p["class"]))
retourner

procedure EX_CHAINES_SPECIALES
  && Types de chaînes : NavigableString, Comment, CData, Doctype, entités HTML
  locale soupe = web.BeautifulSoup("<!DOCTYPE html><p>Prix&nbsp;: 5&euro; &amp; plus<!-- remise ? --><![CDATA[x < y]]>&#233;t&#xE9; &copy;</p>", "html.parser")
  pour chaque x dans soupe.descendants
    print(web.ljust(web.type_noeud(x), 16), web.repr(x))
  suivant
  print(soupe)
  locale c = soupe.p:find({string = @EST_COMMENTAIRE})
  print("commentaire :", web.repr(c), "| texte :", c:strip())
  soupe.p:append(web.Comment(" ajouté "))
  print(soupe.p.contents[#soupe.p.contents])
retourner
