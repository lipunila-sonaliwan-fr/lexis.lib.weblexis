&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : BeautifulSoup — sélecteurs CSS, modification de l'arbre, sorties, analyseurs, XML

procedure EX_CSS_BASES
  && select / select_one : balise, .classe, #id, descendant, enfant, attribut
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  print("title          :", soupe:select("title"))
  print("#principal h2  :", soupe:select("#principal h2"))
  print("li.important   :", LIST_TEXTES(soupe:select("li.important")))
  print(".important.rappel :", soupe:select_one(".important.rappel").text)
  print("nav > a        :", #soupe:select("nav > a"), "liens directs")
  print("a[href^=http]  :", soupe:select("a[href^=http]"))
  print("meta[property] :", LIST_ATTR(soupe:select("meta[property]"), "property"))
  print("table td       :", LIST_TEXTES(soupe:select("table.calendrier td")))
  print("select_one absent :", soupe:select_one("aside"))
  print("h1, h2         :", LIST_TEXTES(soupe:select("h1, h2")))
retourner

procedure EX_CSS_AVANCE
  && Pseudo-classes et combinateurs : :nth-child, :not, :has, :is, + et ~, :-soup-contains, attributs
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  print("tr:nth-child(odd) td:first-child :", LIST_TEXTES(soupe:select("tr:nth-child(odd) td:first-child")))
  print("tr:nth-of-type(n+3) :", #soupe:select("tr:nth-of-type(n+3)"), "lignes")
  print("li:not(.important) :", LIST_TEXTES(soupe:select("li:not(.important)")))
  print("li:last-child   :", soupe:select_one("ul.conseils li:last-child")["class"])
  print("h2 + table      :", soupe:select_one("h2 + table")["class"])
  print("h2 ~ ul         :", soupe:select_one("h2 ~ ul")["class"])
  print("p:has(> em)     :", LIST_TEXTES(soupe:select("p:has(> em)")))
  print(":is(h1, h2)     :", #soupe:select("article :is(h1, h2)"))
  print(":-soup-contains :", LIST_TEXTES(soupe:select("li:-soup-contains('hiver')")))
  print("[class~=rappel] :", #soupe:select("[class~=rappel]"), "| [lang|=fr] :", soupe:select_one("[lang|=fr]").name)
  print("[href$=erable]  :", soupe:select_one("a[href$=erable]").text, "| [href*=chene] :", soupe:select_one("[href*=chene]")["href"])
  print("[data-categorie=ARBRES i] :", #soupe:select("[data-categorie=ARBRES i]"))
  print(":root           :", soupe:select_one(":root").name, "| :empty :", #soupe:select("td:empty"))
  locale li = soupe:select_one("li.rappel")
  print("css.match / closest :", li.css:match("ul > li"), li.css:closest("article")["id"])
  essayer
    soupe:select("li::before")
  capturer e
    print(e.type)
  finessayer
retourner

procedure EX_MODIFIER
  && Modifier l'arbre : renommer, attributs, texte, new_tag, append, insert, insert_before/after
  locale soupe = web.BeautifulSoup("<ul id='courses'><li>pain</li><li>sel</li></ul>", "html.parser")
  locale ul = soupe.ul
  ul.name = "ol"
  ul["class"] = "liste"
  ul.li.string = "pain de campagne"
  locale nouveau = soupe:new_tag("li", {class_ = "urgent", string = "thé"})
  ul:append(nouveau)
  ul:insert(0, soupe:new_tag("li", {string = "farine"}))
  ul.li:insert_after(soupe:new_tag("li", {string = "levure"}))
  nouveau:insert_before(web.Comment(" à ne pas oublier "))
  ul:find({string = "sel"}):replace_with("gros sel")
  print(soupe)
  print("index de « thé » :", ul:index(nouveau), "| enfants :", #ul.contents)
  locale lien = soupe:new_tag("a", {href = "https://exemple.org"})
  lien.string = "recettes"
  soupe.ol:insert_before(lien)
  print(soupe:prettify())
retourner

procedure EX_SUPPRIMER
  && Retirer et restructurer : extract, decompose, replace_with, wrap, unwrap, clear, smooth
  locale soupe = web.BeautifulSoup("<div><p>Un <b>très</b> <i>beau</i> jour<script>pub()</script></p><p class='pub'>Publicité</p></div>", "html.parser")
  locale retire = soupe.script:extract()
  print("extrait :", retire, "| reste :", soupe)
  soupe:find("p", "pub"):decompose()
  print("après decompose :", soupe)
  soupe.b:unwrap()
  print("après unwrap :", soupe.p, "| chaînes :", soupe.p.contents)
  soupe.p:smooth()
  print("après smooth :", soupe.p.contents)
  soupe.i:wrap(soupe:new_tag("mark"))
  print("après wrap :", soupe.p)
  soupe.mark:replace_with(soupe:new_tag("br"))
  print("après replace_with :", soupe)
  soupe.p:clear()
  print("après clear :", soupe, "| décomposé :", retire.decomposed)
retourner

procedure EX_SORTIES
  && Sorties : str, prettify, decode_contents, formateurs (minimal, html, html5, aucun), encode
  locale soupe = web.BeautifulSoup("<p class='a'>Crème &amp; brûlée &lt;3<br><input disabled></p>", "html.parser")
  print("str           :", soupe)
  print("formatter html:", soupe:decode({formatter = "html"}))
  print("html5         :", soupe:decode({formatter = "html5"}))
  print("aucun         :", soupe:decode({formatter = faux}))
  print("decode_contents :", soupe.p:decode_contents())
  print("encode        :", web.repr(soupe.p:encode("latin-1")))
  print(soupe:prettify())
  print(soupe:prettify({formatter = web.HTMLFormatter({indent = 4})}))
retourner

procedure EX_ANALYSEURS
  && Comparer les analyseurs sur du HTML mal formé : html.parser, lxml, html5lib, xml
  locale bancal = "<p>Un<p>Deux<li>a<li>b</ul><br/><TITLE>X</Title>"
  pour chaque a dans {"html.parser", "lxml", "html5lib", "xml"}
    print(web.ljust(a, 12), web.BeautifulSoup(bancal, a))
  suivant
  print("balise vide auto-fermée :", web.BeautifulSoup("<a><b/></a>", "html.parser"), "|", web.BeautifulSoup("<a><b/></a>", "xml"))
retourner

procedure EX_XML
  && XML : flux RSS du site (espaces de noms dc:, CDATA) et plan du site
  locale r = web.get(SERVEUR + "/librairie/flux.rss")
  locale x = web.BeautifulSoup(r.content, "xml")
  print("canal :", x.channel.title.string, "| is_xml :", x.is_xml)
  pour chaque item dans x:find_all("item")
    print("-", item.title.text, "|", item:find("dc:creator").text, "|", item.category.text)
  suivant
  print("description (CDATA lue comme texte) :", x.item.description.string)
  locale plan = web.BeautifulSoup(web.get(SERVEUR + "/librairie/plan.xml").content, "xml")
  print(#plan:find_all("url"), "pages | images :", #plan:find_all("image:image"), "| préfixe :", plan:find("loc", {recursive = vrai}).parent.name, plan:find("image:loc").prefix)
  print(plan.url)
retourner

procedure EX_STRAINER
  && SoupStrainer : n'analyser que ce qui intéresse (parse_only)
  locale html_ = web.get(SERVEUR + "/librairie/catalogue").text
  locale seulement_liens = web.SoupStrainer("a")
  locale s = web.BeautifulSoup(html_, "html.parser", {parse_only = seulement_liens})
  print(#s.contents, "liens conservés ; premier :", s.contents[1])
  locale prix = web.BeautifulSoup(html_, "html.parser", {parse_only = web.SoupStrainer("p", "prix")})
  print(LIST_TEXTES(prix:find_all("p")))
retourner

procedure EX_UNICODEDAMMIT
  && Encodages des documents : UnicodeDammit, from_encoding, original_encoding
  locale octets_ = web.encode("<p>Noël à Saint-Étienne, 25 €</p>", "windows-1252")
  print("octets :", web.repr(octets_))
  locale d = web.UnicodeDammit(octets_)
  print("détecté :", d.original_encoding, "→", d.unicode_markup)
  print(web.UnicodeDammit(octets_, {"latin-1"}).unicode_markup)
  locale s = web.BeautifulSoup(octets_, "html.parser", {from_encoding = "windows-1252"})
  print(s.p.string, "|", s.original_encoding)
  print(web.BeautifulSoup("<p>déjà</p>", "html.parser").original_encoding)
retourner

procedure EX_TABLEAU_HTML
  && Lire un tableau HTML en liste de dictionnaires (en-têtes → valeurs), puis calculer
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  locale lignes = soupe:select("table.calendrier tr")
  locale entetes = LIST_TEXTES(lignes[1]:find_all("th"))
  locale tableau = {}
  pour i = 2 a #lignes
    locale d = web.dict()
    locale cellules = lignes[i]:find_all("td")
    pour j = 1 a #entetes
      d[entetes[j]] = cellules[j]:get_text(nul, vrai)
    suivant
    inserer(tableau, d)
  suivant
  pprint(tableau)
  locale total = 0
  pour chaque d dans tableau
    total += web.float(d["Durée (h)"])
  suivant
  print("durée totale :", total, "h")
retourner
