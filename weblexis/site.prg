&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : contenu du serveur de test — site et API fictifs « Librairie des Tilleuls »
&&   (livres, auteurs et prix inventés), pages d'exemple /html, /xml et /json

fonction SRV_LIVRES()
  locale l = {}
  inserer(l, SRV_LIVRE(1, "Les Jardins de Valmorée", "Hélène Castagnier", 2019, "Roman", 18.5, 12, 4, 312, "Une maison de famille, trois générations et un jardin qui garde leurs secrets.", {"famille", "jardin", "mémoire"}))
  inserer(l, SRV_LIVRE(2, "Le Phare des Brumes", "Armand Lescure", 2021, "Policier", 21.9, 3, 5, 384, "Sur une île bretonne coupée du monde, le gardien du phare a disparu.", {"enquête", "île", "suspense"}))
  inserer(l, SRV_LIVRE(3, "Cuisine des quatre saisons", "Margot Delaunay", 2018, "Cuisine", 29, 0, 4, 256, "Cent recettes simples qui suivent le marché, du printemps à l'hiver.", {"recettes", "saisons"}))
  inserer(l, SRV_LIVRE(4, "L'Atlas des vents oubliés", "Théo Valrose", 2022, "Voyage", 34, 7, 3, 198, "Une carte imaginaire des vents, de la tramontane au zéphyr des steppes.", {"cartes", "vents", "atlas"}))
  inserer(l, SRV_LIVRE(5, "Mémoires d'un horloger", "Bastien Morel", 2015, "Roman", 16, 21, 4, 276, "Dans son atelier jurassien, un horloger répare les montres et les vies.", {"artisanat", "Jura"}))
  inserer(l, SRV_LIVRE(6, "La Géométrie des nuages", "Inès Ferrand", 2023, "Sciences", 24.5, 5, 5, 224, "Pourquoi les nuages ont-ils ces formes ? Une promenade entre physique et poésie.", {"météo", "physique", "vulgarisation"}))
  inserer(l, SRV_LIVRE(7, "Petit traité du jardin sec", "Hélène Castagnier", 2020, "Nature", 19.9, 9, 3, 160, "Jardiner sans arrosage : plantes, sols et paillages pour climats chauds.", {"jardin", "écologie"}))
  inserer(l, SRV_LIVRE(8, "Nuit blanche à Saint-Aubert", "Armand Lescure", 2017, "Policier", 9.9, 30, 4, 302, "Une nuit, une fête de village, et un commissaire qui n'aurait pas dû venir.", {"enquête", "village"}))
  inserer(l, SRV_LIVRE(9, "Le Goût du sel", "Margot Delaunay", 2021, "Cuisine", 27, 2, 5, 240, "Du gros sel aux fleurs de sel : histoire et recettes d'un trésor de cuisine.", {"recettes", "sel", "histoire"}))
  inserer(l, SRV_LIVRE(10, "Carnets de l'Altiplano", "Théo Valrose", 2016, "Voyage", 22, 0, 4, 210, "Six mois à pied sur les hauts plateaux, carnet de croquis à la main.", {"marche", "carnets"}))
  inserer(l, SRV_LIVRE(11, "Les Algorithmes de Mme Pli", "Inès Ferrand", 2024, "Sciences", 26, 14, 4, 288, "Une mathématicienne explique les algorithmes avec des pliages de papier.", {"informatique", "mathématiques", "vulgarisation"}))
  inserer(l, SRV_LIVRE(12, "Le Dernier Tramway", "Bastien Morel", 2022, "Roman", 20, 6, 2, 190, "Le soir où la ville ferme sa dernière ligne de tramway, cinq passagers se racontent.", {"ville", "nostalgie"}))
retourner l

fonction SRV_LIVRE(id, titre, auteur, annee, genre, prix, stock, note, pages, resume, tags)
  locale d = WLX_DICT({})
  d["id"] = id
  d["titre"] = titre
  d["auteur"] = auteur
  d["annee"] = annee
  d["genre"] = genre
  d["prix"] = prix
  d["stock"] = stock
  d["note"] = note
  d["pages"] = pages
  d["isbn"] = "978-2-9000-" + droite("000" + id, 4) + "-" + (id % 10)
  d["resume"] = resume
  d["tags"] = WLX_LISTE(tags)
retourner d

fonction SRV_SLUG(s)
  locale r = minuscule(s)
  r = WLX_REMPLACER_TOUT(r, {{"é", "e"}, {"è", "e"}, {"ê", "e"}, {"à", "a"}, {"ç", "c"}, {"ô", "o"}, {"î", "i"}, {"'", "-"}, {" ", "-"}})
retourner r

fonction SRV_PRIX(p)
  && 18,50 €
retourner remplacertexte(chaine(p, 1, 2), ".", ",") + "&nbsp;€"

fonction SRV_ETOILES(n)
retourner repliquer("★", n) + repliquer("☆", 5 - n)

fonction SRV_GABARIT(titre, corps, actif)
  locale nav = {{"/librairie/", "Accueil"}, {"/librairie/catalogue", "Catalogue"}, {"/librairie/recherche", "Recherche"}, {"/librairie/connexion", "Mon compte"}}
  locale l = {}
  inserer(l, "<!DOCTYPE html>")
  inserer(l, "<html lang=" + '"' + "fr" + '"' + ">")
  inserer(l, "<head>")
  inserer(l, "  <meta charset=" + '"' + "utf-8" + '"' + ">")
  inserer(l, "  <title>" + titre + " — Librairie des Tilleuls</title>")
  inserer(l, "  <meta name=" + '"' + "description" + '"' + " content=" + '"' + "Librairie indépendante (fictive) : romans, voyages, cuisine et sciences." + '"' + ">")
  inserer(l, "  <link rel=" + '"' + "stylesheet" + '"' + " href=" + '"' + "/librairie/style.css" + '"' + ">")
  inserer(l, "  <link rel=" + '"' + "alternate" + '"' + " type=" + '"' + "application/rss+xml" + '"' + " href=" + '"' + "/librairie/flux.rss" + '"' + ">")
  inserer(l, "</head>")
  inserer(l, "<body>")
  inserer(l, "  <header id=" + '"' + "entete" + '"' + ">")
  inserer(l, "    <a class=" + '"' + "logo" + '"' + " href=" + '"' + "/librairie/" + '"' + ">Librairie des Tilleuls</a>")
  inserer(l, "    <nav id=" + '"' + "menu" + '"' + ">")
  inserer(l, "      <ul>")
  pour chaque n dans nav
    si n[2] = actif
      inserer(l, "        <li class=" + '"' + "actif" + '"' + "><a href=" + '"' + n[1] + '"' + ">" + n[2] + "</a></li>")
    sinon
      inserer(l, "        <li><a href=" + '"' + n[1] + '"' + ">" + n[2] + "</a></li>")
    finsi
  suivant
  inserer(l, "      </ul>")
  inserer(l, "    </nav>")
  inserer(l, "  </header>")
  inserer(l, "  <main>")
  inserer(l, corps)
  inserer(l, "  </main>")
  inserer(l, "  <footer>")
  inserer(l, "    <p>&copy; 2026 Librairie des Tilleuls &mdash; 12 rue des Tilleuls, Villefleurie (adresse fictive)</p>")
  inserer(l, "    <!-- pied de page : données de démonstration -->")
  inserer(l, "  </footer>")
  inserer(l, "</body>")
  inserer(l, "</html>")
retourner joindre(l, car(10)) + car(10)

fonction SRV_CARTE(b)
  locale q = '"'
  locale l = {}
  inserer(l, "    <article class=" + q + "livre" + q + " data-id=" + q + b["id"] + q + " data-genre=" + q + minuscule(b["genre"]) + q + ">")
  inserer(l, "      <h2 class=" + q + "titre" + q + "><a href=" + q + "/librairie/livre/" + b["id"] + q + ">" + html(b["titre"]) + "</a></h2>")
  inserer(l, "      <p class=" + q + "auteur" + q + ">par <a href=" + q + "/librairie/auteur/" + SRV_SLUG(b["auteur"]) + q + ">" + b["auteur"] + "</a></p>")
  inserer(l, "      <p class=" + q + "prix" + q + ">" + SRV_PRIX(b["prix"]) + "</p>")
  si b["stock"] > 0
    inserer(l, "      <p class=" + q + "stock en-stock" + q + ">En stock (" + b["stock"] + ")</p>")
  sinon
    inserer(l, "      <p class=" + q + "stock epuise" + q + ">Épuisé</p>")
  finsi
  inserer(l, "      <span class=" + q + "note note-" + b["note"] + q + " title=" + q + b["note"] + " sur 5" + q + ">" + SRV_ETOILES(b["note"]) + "</span>")
  locale t = {}
  pour chaque x dans b["tags"]
    inserer(t, "<li>" + x + "</li>")
  suivant
  inserer(l, "      <ul class=" + q + "tags" + q + ">" + joindre(t, "") + "</ul>")
  inserer(l, "    </article>")
retourner joindre(l, car(10))

fonction SRV_PAGE_ACCUEIL()
  locale q = '"'
  locale l = {"<!DOCTYPE html>", "<html><head><meta charset=" + q + "utf-8" + q + "><title>Serveur de test weblexis</title></head><body>", "<h1>Serveur de test weblexis</h1>", "<p>Points d'accès à la manière de httpbin.org :</p>", "<ul>"}
  pour chaque p dans {"/get", "/post", "/anything", "/headers", "/ip", "/user-agent", "/status/418", "/redirect/3", "/cookies", "/cookies/set?nom=valeur", "/basic-auth/utilisateur/secret", "/bearer", "/digest-auth/auth/utilisateur/secret", "/gzip", "/deflate", "/stream/5", "/bytes/16", "/delay/1", "/json", "/html", "/xml", "/response-headers?X-Test=1", "/etag/abc", "/links/5/0", "/image/png", "/encoding/utf8", "/encoding/latin1", "/instable/a", "/limite"}
    inserer(l, "  <li><a href=" + q + p + q + ">" + html(p) + "</a></li>")
  suivant
  inserer(l, "</ul>")
  inserer(l, "<p>Site fictif : <a href=" + q + "/librairie/" + q + ">Librairie des Tilleuls</a> et son <a href=" + q + "/api/livres" + q + ">API</a>.</p>")
  inserer(l, "</body></html>")
retourner joindre(l, car(10)) + car(10)

fonction SRV_LIBRAIRIE(c, req, seg)
  locale q = '"'
  locale s2 = seg[2] ou ""
  locale livres = WLX.srv.livres
  si s2 = ""
    locale corps = {"    <section id=" + q + "bienvenue" + q + ">", "      <h1>Bienvenue à la Librairie des Tilleuls</h1>", "      <p class=" + q + "intro" + q + ">Une librairie <em>indépendante</em> &amp; <strong>fictive</strong>, ouverte du mardi au samedi.</p>", "    </section>", "    <section id=" + q + "nouveautes" + q + ">", "      <h2>Nouveautés</h2>", "      <ol>"}
    pour chaque id dans {11, 6, 4}
      locale b = livres[id]
      inserer(corps, "        <li><a href=" + q + "/librairie/livre/" + id + q + ">" + html(b["titre"]) + "</a> <small>(" + b["annee"] + ")</small></li>")
    suivant
    inserer(corps, "      </ol>")
    inserer(corps, "    </section>")
    inserer(corps, "    <section id=" + q + "lettre" + q + ">")
    inserer(corps, "      <h2>Lettre d'information</h2>")
    inserer(corps, "      <form action=" + q + "/librairie/lettre" + q + " method=" + q + "post" + q + ">")
    inserer(corps, "        <label for=" + q + "courriel" + q + ">Courriel</label>")
    inserer(corps, "        <input type=" + q + "email" + q + " id=" + q + "courriel" + q + " name=" + q + "courriel" + q + " required placeholder=" + q + "vous@exemple.org" + q + ">")
    inserer(corps, "        <label><input type=" + q + "checkbox" + q + " name=" + q + "rythme" + q + " value=" + q + "mensuel" + q + " checked> Mensuelle</label>")
    inserer(corps, "        <select name=" + q + "theme" + q + "><option value=" + q + "tous" + q + " selected>Tous les thèmes</option><option value=" + q + "romans" + q + ">Romans</option><option value=" + q + "sciences" + q + ">Sciences</option></select>")
    inserer(corps, "        <button type=" + q + "submit" + q + ">S'abonner</button>")
    inserer(corps, "      </form>")
    inserer(corps, "    </section>")
    SRV_HTML(c, 200, SRV_GABARIT("Accueil", joindre(corps, car(10)), "Accueil"))
    retourner vrai
  finsi
  si s2 = "catalogue" ou s2 = "recherche"
    locale a = SRV_ARGS_DICT(req)
    locale choix = {}
    locale qq = minuscule(a["q"] ou "")
    pour chaque b dans livres
      locale ok = a["genre"] = nul ou minuscule(b["genre"]) = minuscule(a["genre"])
      si qq <> "" et non contient(minuscule(b["titre"] + " " + b["auteur"] + " " + b["resume"]), qq)
        ok = faux
      finsi
      si ok
        inserer(choix, b)
      finsi
    suivant
    locale par_page = 5
    locale page = nombre(a["page"] ou "1") ou 1
    locale nb_pages = max(1, plafond(#choix / par_page))
    locale corps = {}
    si s2 = "recherche"
      inserer(corps, "    <h1>Recherche</h1>")
      inserer(corps, "    <form id=" + q + "recherche" + q + " action=" + q + "/librairie/recherche" + q + " method=" + q + "get" + q + "><input type=" + q + "search" + q + " name=" + q + "q" + q + " value=" + q + html(a["q"] ou "") + q + "><button>Chercher</button></form>")
      inserer(corps, "    <p class=" + q + "resultats" + q + ">" + #choix + " résultat(s) pour « " + html(a["q"] ou "") + " »</p>")
    sinon
      inserer(corps, "    <h1>Catalogue <small>page " + page + " sur " + nb_pages + "</small></h1>")
    finsi
    inserer(corps, "    <div id=" + q + "liste" + q + ">")
    pour i = (page - 1) * par_page + 1 a min(page * par_page, #choix)
      inserer(corps, SRV_CARTE(choix[i]))
    suivant
    inserer(corps, "    </div>")
    si s2 = "catalogue"
      locale nav = "    <nav class=" + q + "pagination" + q + ">"
      locale base_ = "/librairie/catalogue?"
      si a["genre"] <> nul
        base_ = base_ + "genre=" + QUOTE(a["genre"]) + "&amp;"
      finsi
      si page > 1
        nav = nav + "<a rel=" + q + "prev" + q + " href=" + q + base_ + "page=" + (page - 1) + q + ">&laquo; Précédente</a> "
      finsi
      nav = nav + "<span class=" + q + "page-courante" + q + ">" + page + "</span>"
      si page < nb_pages
        nav = nav + " <a rel=" + q + "next" + q + " href=" + q + base_ + "page=" + (page + 1) + q + ">Suivante &raquo;</a>"
      finsi
      inserer(corps, nav + "</nav>")
    finsi
    SRV_HTML(c, 200, SRV_GABARIT(sisinon(s2 = "recherche", "Recherche", "Catalogue"), joindre(corps, car(10)), sisinon(s2 = "recherche", "Recherche", "Catalogue")))
    retourner vrai
  finsi
  si s2 = "livre"
    locale id = nombre(seg[3] ou "") ou 0
    locale b = livres[id]
    si b = nul
      SRV_HTML(c, 404, SRV_GABARIT("Introuvable", "    <h1>Livre introuvable</h1>", ""))
      retourner vrai
    finsi
    locale corps = {}
    inserer(corps, "    <article class=" + q + "fiche" + q + " itemscope itemtype=" + q + "https://schema.org/Book" + q + ">")
    inserer(corps, "      <h1 itemprop=" + q + "name" + q + ">" + html(b["titre"]) + "</h1>")
    inserer(corps, "      <p class=" + q + "auteur" + q + ">de <a itemprop=" + q + "author" + q + " href=" + q + "/librairie/auteur/" + SRV_SLUG(b["auteur"]) + q + ">" + b["auteur"] + "</a></p>")
    inserer(corps, "      <p class=" + q + "resume" + q + ">" + html(b["resume"]) + "</p>")
    inserer(corps, "      <table class=" + q + "caracteristiques" + q + ">")
    inserer(corps, "        <tr><th>ISBN</th><td>" + b["isbn"] + "</td></tr>")
    inserer(corps, "        <tr><th>Année</th><td>" + b["annee"] + "</td></tr>")
    inserer(corps, "        <tr><th>Genre</th><td>" + b["genre"] + "</td></tr>")
    inserer(corps, "        <tr><th>Pages</th><td>" + b["pages"] + "</td></tr>")
    inserer(corps, "        <tr><th>Prix</th><td class=" + q + "prix" + q + ">" + SRV_PRIX(b["prix"]) + "</td></tr>")
    inserer(corps, "      </table>")
    inserer(corps, "      <div id=" + q + "avis" + q + ">")
    inserer(corps, "        <h2>Avis des lecteurs</h2>")
    locale avis = {{"Camille", 5, "Impossible à lâcher !"}, {"Yanis", 3, "Bien, mais un peu long au milieu."}}
    pour chaque v dans avis
      inserer(corps, "        <div class=" + q + "avis" + q + " data-note=" + q + v[2] + q + "><span class=" + q + "lecteur" + q + ">" + v[1] + "</span> <span class=" + q + "note note-" + v[2] + q + ">" + SRV_ETOILES(v[2]) + "</span><p>" + html(v[3]) + "</p></div>")
    suivant
    inserer(corps, "        <!-- les avis sont modérés -->")
    inserer(corps, "      </div>")
    inserer(corps, "      <form action=" + q + "/librairie/panier" + q + " method=" + q + "post" + q + "><input type=" + q + "hidden" + q + " name=" + q + "livre" + q + " value=" + q + id + q + "><input type=" + q + "number" + q + " name=" + q + "quantite" + q + " value=" + q + "1" + q + " min=" + q + "1" + q + "><button" + sisinon(b["stock"] = 0, " disabled", "") + ">Ajouter au panier</button></form>")
    inserer(corps, "    </article>")
    locale ld = WLX_DICT({})
    ld["@context"] = "https://schema.org"
    ld["@type"] = "Book"
    ld["name"] = b["titre"]
    ld["author"] = WLX_DICT({["@type"] = "Person", ["name"] = b["auteur"]})
    ld["isbn"] = b["isbn"]
    ld["datePublished"] = "" + b["annee"]
    ld["offers"] = WLX_DICT({["@type"] = "Offer", ["price"] = chaine(b["prix"], 1, 2), ["priceCurrency"] = "EUR", ["availability"] = sisinon(b["stock"] > 0, "InStock", "OutOfStock")})
    inserer(corps, "    <script type=" + q + "application/ld+json" + q + ">" + DUMPS(ld, {ensure_ascii = faux}) + "</script>")
    SRV_HTML(c, 200, SRV_GABARIT(html(b["titre"]), joindre(corps, car(10)), "Catalogue"))
    retourner vrai
  finsi
  si s2 = "auteur"
    locale slug = seg[3] ou ""
    locale corps = {}
    locale nom = nul
    pour chaque b dans livres
      si SRV_SLUG(b["auteur"]) = slug
        nom = b["auteur"]
        inserer(corps, SRV_CARTE(b))
      finsi
    suivant
    si nom = nul
      SRV_HTML(c, 404, SRV_GABARIT("Introuvable", "    <h1>Auteur introuvable</h1>", ""))
      retourner vrai
    finsi
    inserer(corps, 1, "    <h1>" + nom + "</h1>")
    SRV_HTML(c, 200, SRV_GABARIT(nom, joindre(corps, car(10)), "Catalogue"))
    retourner vrai
  finsi
  si s2 = "connexion"
    locale jeton = "csrf-" + gauche(MD5("tilleuls" + (SRV_COOKIES(req)["visite"] ou "")), 12)
    si req.methode = "POST"
      locale f = SRV_ARGS_DICT({args = PARSE_QSL(req.corps, {keep_blank_values = vrai})})
      locale csrf_ok = f["csrf_token"] = "csrf-" + gauche(MD5("tilleuls" + (SRV_COOKIES(req)["visite"] ou "")), 12)
      si csrf_ok et f["identifiant"] = "lecteur" et f["motdepasse"] = "tilleul"
        SRV_REDIRIGER(c, 303, "/librairie/compte", {{"Set-Cookie", "session=sess-" + gauche(MD5("lecteur"), 12) + "; Path=/librairie; HttpOnly"}})
        retourner vrai
      finsi
      SRV_HTML(c, 200, SRV_GABARIT("Connexion", SRV_FORM_CONNEXION(jeton, sisinon(csrf_ok, "Identifiant ou mot de passe incorrect.", "Jeton CSRF invalide.")), "Mon compte"))
      retourner vrai
    finsi
    locale e = {}
    si SRV_COOKIES(req)["visite"] = nul
      inserer(e, {"Set-Cookie", "visite=v1; Path=/librairie"})
      jeton = "csrf-" + gauche(MD5("tilleulsv1"), 12)
    finsi
    SRV_HTML(c, 200, SRV_GABARIT("Connexion", SRV_FORM_CONNEXION(jeton, nul), "Mon compte"), e)
    retourner vrai
  finsi
  si s2 = "compte"
    si SRV_COOKIES(req)["session"] <> "sess-" + gauche(MD5("lecteur"), 12)
      SRV_REDIRIGER(c, 302, "/librairie/connexion")
      retourner vrai
    finsi
    locale corps = {"    <h1>Bonjour, lecteur</h1>", "    <table id=" + q + "commandes" + q + ">", "      <thead><tr><th>N°</th><th>Date</th><th>Livre</th><th>Montant</th><th>État</th></tr></thead>", "      <tbody>"}
    pour chaque cm dans {{"C-1042", "2026-01-14", 2, "Livrée"}, {"C-1077", "2026-02-03", 6, "Livrée"}, {"C-1105", "2026-03-21", 11, "En préparation"}}
      locale b = livres[cm[3]]
      inserer(corps, "        <tr><td>" + cm[1] + "</td><td>" + cm[2] + "</td><td>" + html(b["titre"]) + "</td><td class=" + q + "montant" + q + ">" + SRV_PRIX(b["prix"]) + "</td><td>" + cm[4] + "</td></tr>")
    suivant
    inserer(corps, "      </tbody>")
    inserer(corps, "    </table>")
    inserer(corps, "    <p><a href=" + q + "/librairie/deconnexion" + q + ">Se déconnecter</a></p>")
    SRV_HTML(c, 200, SRV_GABARIT("Mon compte", joindre(corps, car(10)), "Mon compte"))
    retourner vrai
  finsi
  si s2 = "deconnexion"
    SRV_REDIRIGER(c, 302, "/librairie/", {{"Set-Cookie", "session=; Max-Age=0; Path=/librairie"}})
    retourner vrai
  finsi
  si s2 = "flux.rss"
    SRV_ENVOYER(c, 200, {{"Content-Type", "application/rss+xml; charset=utf-8"}}, SRV_RSS(livres))
    retourner vrai
  finsi
  si s2 = "plan.xml"
    locale l = {"<?xml version=" + q + "1.0" + q + " encoding=" + q + "UTF-8" + q + "?>", "<urlset xmlns=" + q + "http://www.sitemaps.org/schemas/sitemap/0.9" + q + " xmlns:image=" + q + "http://www.google.com/schemas/sitemap-image/1.1" + q + ">"}
    pour chaque b dans livres
      inserer(l, "  <url><loc>http://127.0.0.1/librairie/livre/" + b["id"] + "</loc><lastmod>" + b["annee"] + "-01-01</lastmod><image:image><image:loc>http://127.0.0.1/couvertures/" + b["id"] + ".jpg</image:loc></image:image></url>")
    suivant
    inserer(l, "</urlset>")
    SRV_ENVOYER(c, 200, {{"Content-Type", "application/xml"}}, joindre(l, car(10)) + car(10))
    retourner vrai
  finsi
  si s2 = "contact" ou s2 = "lettre" ou s2 = "panier"
    SRV_HTML(c, 200, SRV_GABARIT("Merci", "    <h1>Merci !</h1>" + car(10) + "    <p class=" + q + "confirmation" + q + ">Votre demande a bien été reçue (" + html(WLX_DECODER(req.corps, "utf-8")) + ").</p>", ""))
    retourner vrai
  finsi
  SRV_HTML(c, 404, SRV_GABARIT("Introuvable", "    <h1>Page introuvable</h1>", ""))
retourner vrai

fonction SRV_FORM_CONNEXION(jeton, message)
  locale q = '"'
  locale l = {"    <h1>Connexion</h1>"}
  si message <> nul
    inserer(l, "    <p class=" + q + "erreur" + q + ">" + message + "</p>")
  finsi
  inserer(l, "    <form id=" + q + "connexion" + q + " action=" + q + "/librairie/connexion" + q + " method=" + q + "post" + q + ">")
  inserer(l, "      <input type=" + q + "hidden" + q + " name=" + q + "csrf_token" + q + " value=" + q + jeton + q + ">")
  inserer(l, "      <label>Identifiant <input type=" + q + "text" + q + " name=" + q + "identifiant" + q + " autocomplete=" + q + "username" + q + "></label>")
  inserer(l, "      <label>Mot de passe <input type=" + q + "password" + q + " name=" + q + "motdepasse" + q + "></label>")
  inserer(l, "      <input type=" + q + "hidden" + q + " name=" + q + "retour" + q + " value=" + q + "/librairie/compte" + q + ">")
  inserer(l, "      <button type=" + q + "submit" + q + ">Se connecter</button>")
  inserer(l, "    </form>")
  inserer(l, "    <p class=" + q + "aide" + q + ">Compte de démonstration : lecteur / tilleul</p>")
retourner joindre(l, car(10))

fonction SRV_RSS(livres)
  locale q = '"'
  locale l = {"<?xml version=" + q + "1.0" + q + " encoding=" + q + "UTF-8" + q + "?>", "<rss version=" + q + "2.0" + q + " xmlns:dc=" + q + "http://purl.org/dc/elements/1.1/" + q + ">", "<channel>", "  <title>Librairie des Tilleuls — nouveautés</title>", "  <link>http://127.0.0.1/librairie/</link>", "  <description>Les derniers livres arrivés (données fictives)</description>"}
  pour chaque id dans {11, 6, 4, 12, 2}
    locale b = livres[id]
    inserer(l, "  <item>")
    inserer(l, "    <title>" + html(b["titre"]) + "</title>")
    inserer(l, "    <link>http://127.0.0.1/librairie/livre/" + id + "</link>")
    inserer(l, "    <dc:creator>" + b["auteur"] + "</dc:creator>")
    inserer(l, "    <category>" + b["genre"] + "</category>")
    inserer(l, "    <pubDate>" + FORMATDATE(WLX_JOURS_CIVILS(b["annee"], 3, id) * 86400 + 36000) + "</pubDate>")
    inserer(l, "    <description><![CDATA[<p>" + b["resume"] + "</p>]]></description>")
    inserer(l, "  </item>")
  suivant
  inserer(l, "</channel>")
  inserer(l, "</rss>")
retourner joindre(l, car(10)) + car(10)

fonction SRV_API(c, req, seg)
  locale livres = WLX.srv.livres
  locale s2 = seg[2] ou ""
  locale m = req.methode
  locale base_ = "http://" + (WLX_ENTETE(req.entetes, "host") ou "127.0.0.1")
  si s2 = "jeton"
    locale f = nul
    locale ct = minuscule(WLX_ENTETE(req.entetes, "content-type") ou "")
    si contient(ct, "json")
      f = LOADS(req.corps)
    sinon
      f = SRV_ARGS_DICT({args = PARSE_QSL(req.corps, {keep_blank_values = vrai})})
    finsi
    locale a = SRV_AUTH_BASIC(req)
    si a <> nul
      f["client_id"] = a[1]
      f["client_secret"] = a[2]
    finsi
    si f["client_id"] = "galerie" et f["client_secret"] = "s3cr3t"
      SRV_JSON(c, 200, WLX_DICT({["access_token"] = "jeton-" + gauche(MD5("galerie:s3cr3t"), 16), ["token_type"] = "Bearer", ["expires_in"] = 3600}))
    sinon
      SRV_JSON(c, 401, WLX_DICT({["error"] = "invalid_client"}))
    finsi
    retourner vrai
  finsi
  si s2 = "auteurs"
    locale d = WLX_DICT({})
    pour chaque b dans livres
      si d[b["auteur"]] = nul
        d[b["auteur"]] = 0
      finsi
      d[b["auteur"]] = d[b["auteur"]] + 1
    suivant
    locale l = WLX_LISTE({})
    pour chaque k, v dans d
      inserer(l, WLX_DICT({["nom"] = k, ["livres"] = v}))
    suivant
    SRV_JSON(c, 200, l)
    retourner vrai
  finsi
  si s2 = "livres" et seg[3] = nul
    si m = "POST"
      locale d = nul
      essayer
        d = LOADS(WLX_DECODER(req.corps, "utf-8"))
      capturer e
        SRV_JSON(c, 400, WLX_DICT({["erreur"] = "JSON invalide"}))
        retourner vrai
      finessayer
      locale erreurs = WLX_LISTE({})
      pour chaque nomchamp dans {"titre", "auteur"}
        si d[nomchamp] = nul ou d[nomchamp] = ""
          inserer(erreurs, "le champ « " + nomchamp + " » est obligatoire")
        finsi
      suivant
      si #erreurs > 0
        SRV_JSON(c, 422, WLX_DICT({["erreurs"] = erreurs}))
        retourner vrai
      finsi
      locale nouveau = WLX_DICT({["id"] = 13})
      pour chaque k, v dans d
        nouveau[k] = v
      suivant
      SRV_JSON(c, 201, nouveau, {{"Location", base_ + "/api/livres/13"}})
      retourner vrai
    finsi
    locale a = SRV_ARGS_DICT(req)
    locale choix = {}
    pour chaque b dans livres
      locale ok = vrai
      si a["genre"] <> nul et minuscule(b["genre"]) <> minuscule(a["genre"])
        ok = faux
      finsi
      si a["auteur"] <> nul et non contient(minuscule(b["auteur"]), minuscule(a["auteur"]))
        ok = faux
      finsi
      si a["en_stock"] = "1" et b["stock"] = 0
        ok = faux
      finsi
      si ok
        inserer(choix, b)
      finsi
    suivant
    locale par_page = nombre(a["per_page"] ou "5") ou 5
    locale page = nombre(a["page"] ou "1") ou 1
    locale nb = max(1, plafond(#choix / par_page))
    locale l = WLX_LISTE({})
    pour i = (page - 1) * par_page + 1 a min(page * par_page, #choix)
      locale b = choix[i]
      inserer(l, WLX_DICT({["id"] = b["id"], ["titre"] = b["titre"], ["auteur"] = b["auteur"], ["prix"] = b["prix"], ["stock"] = b["stock"]}))
    suivant
    locale liens = {}
    locale ub = base_ + "/api/livres?per_page=" + par_page
    si a["genre"] <> nul
      ub = ub + "&genre=" + QUOTE(a["genre"])
    finsi
    si page < nb
      inserer(liens, "<" + ub + "&page=" + (page + 1) + ">; rel=" + '"' + "next" + '"')
    finsi
    si page > 1
      inserer(liens, "<" + ub + "&page=" + (page - 1) + ">; rel=" + '"' + "prev" + '"')
    finsi
    inserer(liens, "<" + ub + "&page=1>; rel=" + '"' + "first" + '"')
    inserer(liens, "<" + ub + "&page=" + nb + ">; rel=" + '"' + "last" + '"')
    locale rep = WLX_DICT({["page"] = page, ["per_page"] = par_page, ["total"] = #choix, ["pages"] = nb, ["livres"] = l})
    SRV_JSON(c, 200, rep, {{"Link", joindre(liens, ", ")}, {"X-Total-Count", "" + #choix}})
    retourner vrai
  finsi
  si s2 = "livres"
    locale id = nombre(seg[3]) ou 0
    locale b = livres[id]
    si b = nul
      SRV_JSON(c, 404, WLX_DICT({["erreur"] = "livre introuvable", ["id"] = id}))
      retourner vrai
    finsi
    si m = "GET" ou m = "HEAD"
      SRV_JSON(c, 200, b, {{"ETag", '"' + "livre-" + id + "-v1" + '"'}, {"Last-Modified", "Mon, 02 Mar 2026 10:00:00 GMT"}})
      retourner vrai
    finsi
    && écritures : jeton Bearer obligatoire (modifications non conservées)
    locale a = WLX_ENTETE(req.entetes, "authorization") ou ""
    si a <> "Bearer jeton-" + gauche(MD5("galerie:s3cr3t"), 16)
      SRV_JSON(c, 401, WLX_DICT({["erreur"] = "jeton manquant ou invalide"}), {{"WWW-Authenticate", 'Bearer realm="api"'}})
      retourner vrai
    finsi
    si m = "DELETE"
      SRV_ENVOYER(c, 204, {}, "")
      retourner vrai
    finsi
    si m = "PUT" ou m = "PATCH"
      locale d = LOADS(WLX_DECODER(req.corps, "utf-8"))
      locale maj = WLX_DICT({})
      pour chaque k, v dans b
        maj[k] = v
      suivant
      pour chaque k, v dans d
        maj[k] = v
      suivant
      SRV_JSON(c, 200, maj)
      retourner vrai
    finsi
    SRV_JSON(c, 405, WLX_DICT({["erreur"] = "méthode non permise"}))
    retourner vrai
  finsi
  SRV_JSON(c, 404, WLX_DICT({["erreur"] = "point d'accès inconnu"}))
retourner vrai

fonction SRV_DIAPORAMA()
  locale d = LOADS('{"diaporama": {"auteur": "Équipe des Tilleuls", "date": "2026-03-02", "titre": "Rencontre avec les auteurs", "diapositives": [{"titre": "Bienvenue", "type": "titre"}, {"titre": "Programme", "type": "liste", "points": ["Lectures à voix haute", "Dédicaces"]}, {"titre": "Merci", "type": "titre"}]}}')
retourner d

fonction SRV_PAGE_HTML()
  locale q = '"'
  locale l = {"<!DOCTYPE html>", "<html>", "  <head>", "  </head>", "  <body>", "      <h1>Le Grimoire du jardinier</h1>", "", "      <div>", "        <p>", "          Au fond du jardin, sous le vieux tilleul, le jardinier tenait un grimoire.", "          Chaque page portait le nom d'une plante, sa saison et une recette de bouture.", "        </p>", "      </div>", "  </body>", "</html>"}
retourner joindre(l, car(10))

fonction SRV_PAGE_XML()
  locale q = '"'
  locale l = {"<?xml version='1.0' encoding='us-ascii'?>", "", "<!--  Un diaporama d'exemple  -->", "", "<slideshow", "    title=" + q + "Diaporama d'exemple" + q, "    date=" + q + "2026-03-02" + q, "    author=" + q + "Equipe des Tilleuls" + q, "    >", "", "    <!-- TITLE SLIDE -->", "    <slide type=" + q + "all" + q + ">", "      <title>Bienvenue aux rencontres</title>", "    </slide>", "", "    <!-- OVERVIEW -->", "    <slide type=" + q + "all" + q + ">", "        <title>Programme</title>", "        <item>Lectures <em>a voix haute</em></item>", "        <item/>", "        <item>Dedicaces des <em>auteurs</em></item>", "    </slide>", "", "</slideshow>"}
retourner joindre(l, car(10)) + car(10)
