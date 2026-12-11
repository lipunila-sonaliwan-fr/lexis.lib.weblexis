&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : scraping complet sur le site fictif « Librairie des Tilleuls » (Requests + BeautifulSoup)

procedure EX_SCRAPER_CATALOGUE
  && Parcourir toutes les pages du catalogue (lien rel=next) et collecter titre, auteur, prix, stock
  locale s = web.Session_()
  locale url_page = SERVEUR + "/librairie/catalogue"
  locale livres = {}
  locale pages = 0
  tantque url_page <> nul
    locale soupe = web.BeautifulSoup(s:get(url_page).text, "html.parser")
    pages += 1
    pour chaque art dans soupe:select("article.livre")
      locale prix = web.float(remplacertexte(STRIP_EURO(art:select_one(".prix").text), ",", "."))
      inserer(livres, {titre = art.h2.a.text, auteur = art:select_one(".auteur a").text, prix = prix, dispo = art:select_one(".stock.en-stock") <> NONE})
    suivant
    locale suivant_ = soupe:select_one("nav.pagination a[rel=next]")
    si suivant_ <> NONE
      url_page = web.urljoin(url_page, suivant_["href"])
    sinon
      url_page = nul
    finsi
  fintantque
  print(pages, "pages,", #livres, "livres")
  pour chaque l dans livres
    print(web.ljust(l.titre, 30), web.ljust(l.auteur, 18), web.rjust(chaine(l.prix, 1, 2), 6), "€", sisinon(l.dispo, "", "(épuisé)"))
  suivant
  locale total = 0
  pour chaque l dans livres
    total += l.prix
  suivant
  print("prix moyen :", chaine(total / #livres, 1, 2), "€")
retourner

fonction STRIP_EURO(t)
  && « 18,50 € » → « 18,50 » (espace insécable comprise)
retourner web.strip(t, " €" + car(160))

procedure EX_SCRAPER_FICHE
  && Fiche d'un livre : données structurées JSON-LD, tableau de caractéristiques, avis
  locale soupe = web.BeautifulSoup(web.get(SERVEUR + "/librairie/livre/6").text, "html.parser")
  locale ld = web.loads(soupe:find("script", {type = "application/ld+json"}).string)
  print("JSON-LD :", ld.name, "—", ld.author.name, "|", ld.offers.price, ld.offers.priceCurrency, "|", ld.offers.availability)
  locale fiche = web.dict()
  pour chaque tr dans soupe:select("table.caracteristiques tr")
    fiche[tr.th:get_text(nul, vrai)] = tr.td:get_text(nul, vrai)
  suivant
  print("caractéristiques :", fiche)
  pour chaque avis dans soupe:select("#avis .avis")
    print("avis de", avis:select_one(".lecteur").text, "(" + avis["data-note"] + "/5) :", avis.p.text)
  suivant
  print("résumé :", soupe:select_one("p.resume").text)
  print("bouton désactivé :", soupe:select_one("form button"):has_attr("disabled"))
retourner

procedure EX_CONNEXION
  && Se connecter : lire le jeton CSRF du formulaire, envoyer identifiants, cookie de session, page privée
  locale s = web.Session_()
  locale r = s:get(SERVEUR + "/librairie/compte")
  print("sans connexion → redirigé vers", web.urlparse(r.url).path)
  locale soupe = web.BeautifulSoup(r.text, "html.parser")
  locale form = soupe:find("form", {id = "connexion"})
  locale champs = web.dict()
  pour chaque entree dans form:find_all("input")
    champs[entree["name"]] = entree:get("value", "")
  suivant
  print("champs du formulaire :", web.dict_keys(champs), "| jeton :", champs["csrf_token"])
  champs["identifiant"] = "lecteur"
  champs["motdepasse"] = "tilleul"
  r = s:post(web.urljoin(r.url, form["action"]), {data = champs})
  print("après POST :", r.status_code, web.urlparse(r.url).path, "| historique :", r.history)
  print("cookies de session :", web.list(s.cookies:keys()))
  soupe = web.BeautifulSoup(r.text, "html.parser")
  print(soupe.h1.text)
  pour chaque ligne dans soupe:select("#commandes tbody tr")
    print("  ", LIST_TEXTES(ligne:find_all("td")))
  suivant
  champs["motdepasse"] = "erreur"
  r = web.Session_():post(SERVEUR + "/librairie/connexion", {data = champs})
  print("autre session, mauvais jeton :", web.BeautifulSoup(r.text, "html.parser"):select_one(".erreur").text)
retourner

procedure EX_LIENS
  && Collecter les liens d'une page : URL absolues, internes / externes, sans doublons
  locale base_page = "https://carnet.exemple/articles/tilleul"
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  locale internes = {}, externes = {}
  locale vus = {}
  pour chaque a dans soupe:find_all("a", {href = vrai})
    locale absolu = web.urldefrag(web.urljoin(base_page, a["href"]))[1]
    si non vus[absolu]
      vus[absolu] = vrai
      si web.urlparse(absolu).netloc = web.urlparse(base_page).netloc
        inserer(internes, web.urlparse(absolu).path)
      sinon
        inserer(externes, absolu)
      finsi
    finsi
  suivant
  print(#internes, "liens internes :", web.sorted(internes))
  print(#externes, "liens externes :", web.list(externes))
  print("liens <link> :", LIST_ATTR(soupe:find_all("link"), "href"))
retourner

procedure EX_METADONNEES
  && Métadonnées d'une page : titre, langue, meta description, Open Graph, URL canonique
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  print("titre    :", soupe.title.string)
  print("langue   :", soupe.html["lang"], "| charset :", soupe:find("meta", {charset = vrai})["charset"])
  print("description :", soupe:find("meta", {attrs = {name = "description"}})["content"])
  locale og = web.dict()
  pour chaque m dans soupe:select("meta[property^='og:']")
    og[m["property"]] = m["content"]
  suivant
  print("Open Graph :", og)
  print("canonique :", soupe:find("link", {rel = "canonical"})["href"])
  print("feuilles de style :", LIST_ATTR(soupe:find_all("link", {rel = "stylesheet"}), "href"), "| scripts :", LIST_ATTR(soupe:find_all("script", {src = vrai}), "src"))
retourner

procedure EX_NETTOYER
  && Extraire le texte « propre » : retirer scripts, styles, commentaires, menus ; normaliser les espaces
  locale soupe = web.BeautifulSoup(DOC_ARTICLE(), "html.parser")
  pour chaque t dans soupe({"script", "style", "nav", "footer"})
    t:decompose()
  suivant
  pour chaque c dans soupe:find_all({string = @EST_COMMENTAIRE})
    c:extract()
  suivant
  locale lignes = {}
  pour chaque bloc dans soupe.article:find_all({"h1", "h2", "p", "li", "tr"})
    inserer(lignes, web.re_sub("\\s+", " ", bloc:get_text(" ", vrai)))
  suivant
  print(joindre(lignes, car(10)))
  print("---")
  print("mots :", #web.re_findall("\\w+", soupe.article.text))
retourner

procedure EX_FORMULAIRE
  && Analyser un formulaire : action, méthode, champs, cases, listes ; construire puis envoyer la requête
  locale page = web.get(SERVEUR + "/librairie/")
  locale form = web.BeautifulSoup(page.text, "html.parser"):select_one("#lettre form")
  print("action :", form["action"], "| méthode :", majuscule(form["method"]))
  locale donnees = web.dict()
  pour chaque element dans form:select("input, select, textarea")
    locale nom = element["name"]
    si element.name = "select"
      locale choix = element:select_one("option[selected]") ou element:select_one("option")
      donnees[nom] = choix["value"]
      print("  select", nom, ":", LIST_ATTR(element:find_all("option"), "value"), "→ choisi :", choix["value"])
    sinonsi element:get("type") = "checkbox"
      si element:has_attr("checked")
        donnees[nom] = element["value"]
      finsi
      print("  case", nom, "cochée :", element:has_attr("checked"))
    sinon
      print("  champ", nom, "| type :", element:get("type"), "| obligatoire :", element:has_attr("required"), "| indication :", element:get("placeholder"))
    finsi
  suivant
  donnees["courriel"] = "lecteur@exemple.org"
  locale r = web.post(web.urljoin(page.url, form["action"]), {data = donnees})
  print(r.status_code, web.BeautifulSoup(r.text, "html.parser"):select_one(".confirmation").text)
retourner

procedure EX_RECHERCHE
  && Soumettre une recherche (GET) puis analyser les résultats
  pour chaque q dans {"jardin", "île", "xyz"}
    locale r = web.get(SERVEUR + "/librairie/recherche", {params = {q = q}})
    locale soupe = web.BeautifulSoup(r.text, "html.parser")
    print(web.unquote_plus(web.urlparse(r.url).query), "→", soupe:select_one(".resultats").text)
    pour chaque a dans soupe:select("article h2 a")
      print("    ", a.text, "(" + a["href"] + ")")
    suivant
  suivant
retourner

procedure EX_RSS_JSON
  && Convertir un flux RSS en JSON (liste de dictionnaires) avec dates lisibles
  locale x = web.BeautifulSoup(web.get(SERVEUR + "/librairie/flux.rss").content, "xml")
  locale sortie = {}
  pour chaque item dans x:find_all("item")
    locale d = web.dict()
    d["titre"] = item.title.text
    d["auteur"] = item:find("dc:creator").text
    d["lien"] = web.urlparse(item.link.text).path
    d["date"] = web.date_iso(web.parsedate(item.pubDate.text))
    d["resume"] = web.BeautifulSoup(item.description.text, "html.parser"):get_text()
    inserer(sortie, d)
  suivant
  print(web.dumps(web.list(sortie), {indent = 2, ensure_ascii = faux}))
retourner

procedure EX_API_ET_HTML
  && Enrichir les données de l'API JSON avec la page HTML de chaque livre (épuisés uniquement)
  locale s = web.Session_()
  locale page = s:get(SERVEUR + "/api/livres", {params = {per_page = 12}}):json()
  pour chaque l dans page.livres
    si l.stock = 0
      locale soupe = web.BeautifulSoup(s:get(SERVEUR + "/librairie/livre/" + l.id).text, "html.parser")
      locale moyenne = 0
      locale avis = soupe:select("#avis .avis")
      pour chaque a dans avis
        moyenne += web.int(a["data-note"])
      suivant
      print(l.titre, "| épuisé | genre :", soupe:select_one("table.caracteristiques tr:nth-child(3) td").text, "| note des lecteurs :", moyenne / #avis)
    finsi
  suivant
retourner
