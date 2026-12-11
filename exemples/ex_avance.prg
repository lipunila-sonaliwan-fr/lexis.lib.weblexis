&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : Requests avancé (sessions, authentification, fichiers, flux, nouvelles tentatives, tests)

procedure EX_SESSION
  && Session : en-têtes, paramètres et cookies conservés d'une requête à l'autre
  locale s = web.Session_()
  s.headers:update({["User-Agent"] = "galerie/1.0", ["X-Equipe"] = "tilleuls"})
  s.params = {langue = "fr"}
  s:get(SERVEUR + "/cookies/set/visiteur/v42")
  locale r = s:get(SERVEUR + "/anything", {params = {page = 1}})
  print("url :", r:json().url)
  print("User-Agent :", r:json().headers["User-Agent"], "| X-Equipe :", r:json().headers["X-Equipe"])
  print("cookie renvoyé :", r:json().headers["Cookie"])
  print("cookies de la session :", s.cookies:get_dict())
  && les options de la requête l'emportent ; None retire un en-tête de la session
  r = s:get(SERVEUR + "/headers", {headers = {["X-Equipe"] = NONE, ["X-Requete"] = "1"}})
  print("X-Equipe présent :", r:json().headers["X-Equipe"] <> nul, "| X-Requete :", r:json().headers["X-Requete"])
  s:close()
retourner

procedure EX_AUTH_BASIC
  && Authentification HTTP Basic : tuple, HTTPBasicAuth, utilisateur dans l'URL, échec 401
  locale url_auth = SERVEUR + "/basic-auth/lecteur/tilleul"
  locale r = web.get(url_auth, {auth = web.tuple("lecteur", "tilleul")})
  print("tuple         :", r.status_code, r:json())
  print("en-tête       :", r.request.headers["Authorization"])
  r = web.get(url_auth, {auth = web.HTTPBasicAuth("lecteur", "tilleul")})
  print("HTTPBasicAuth :", r.status_code)
  r = web.get(remplacertexte(url_auth, "http://", "http://lecteur:tilleul@"))
  print("dans l'URL    :", r.status_code)
  r = web.get(url_auth, {auth = web.tuple("lecteur", "erreur")})
  print("mauvais mot de passe :", r.status_code, r.reason, "|", r.headers["WWW-Authenticate"])
retourner

procedure EX_AUTH_DIGEST
  && Authentification Digest (défi 401, puis réponse MD5 calculée)
  locale r = web.get(SERVEUR + "/digest-auth/auth/lecteur/tilleul", {auth = web.HTTPDigestAuth("lecteur", "tilleul")})
  print(r.status_code, r:json())
  print("historique :", r.history, "| défi reçu :", gauche(r.history[1].headers["WWW-Authenticate"], 40) + "…")
  print("réponse envoyée :", gauche(r.request.headers["Authorization"], 52) + "…")
  r = web.get(SERVEUR + "/digest-auth/auth/lecteur/tilleul/SHA-256", {auth = web.HTTPDigestAuth("lecteur", "tilleul")})
  print("SHA-256 :", r.status_code, r:json().authenticated)
retourner

procedure EX_AUTH_JETON
  && OAuth2 « client credentials » puis jeton Bearer via une authentification personnalisée
  locale r = web.post(SERVEUR + "/api/jeton", {data = {grant_type = "client_credentials"}, auth = web.tuple("galerie", "s3cr3t")})
  locale jeton = r:json().access_token
  print("jeton :", jeton, "| expire dans", r:json().expires_in, "s")
  JETON_COURANT = jeton
  && une procédure qui reçoit la requête préparée et la complète
  r = web.get(SERVEUR + "/bearer", {auth = @AUTH_BEARER})
  print("/bearer :", r:json())
  r = web.patch(SERVEUR + "/api/livres/3", {json = {stock = 8}, auth = @AUTH_BEARER})
  print("PATCH :", r.status_code, r:json().titre, "stock =", r:json().stock)
  r = web.delete(SERVEUR + "/api/livres/3")
  print("sans jeton :", r.status_code, r:json(), r.headers["WWW-Authenticate"])
retourner

fonction AUTH_BEARER(p)
  && authentification personnalisée : ajoute l'en-tête Authorization
  p.headers["Authorization"] = "Bearer " + JETON_COURANT
retourner p

procedure EX_FICHIERS
  && Envoi de fichiers (multipart/form-data) : contenu, nom, type, champs de formulaire
  locale contenu_csv = "titre;prix" + car(10) + "Le Goût du sel;27,00" + car(10)
  locale r = web.post(SERVEUR + "/post", {files = {inventaire = {"inventaire.csv", contenu_csv, "text/csv"}, note = "texte libre"}, data = {magasin = "Villefleurie"}})
  locale j = r:json()
  print("Content-Type :", gauche(r.request.headers["Content-Type"], 30) + "…")
  print("fichiers reçus :", j.files)
  print("champs reçus   :", j.form)
  && un fichier du disque : open(chemin)
  locale chemin = fichier.joindre(fichier.dossiertemp(), "galerie_note.txt")
  fichier.ecrire(chemin, "Bonjour depuis un fichier")
  r = web.post(SERVEUR + "/post", {files = {piece = web.open(chemin, "rb")}})
  print("depuis le disque :", r:json().files)
retourner

procedure EX_TELECHARGEMENT
  && Télécharger en flux : stream = vrai, iter_content, écriture d'un fichier binaire
  locale r = web.get(SERVEUR + "/image/png", {stream = vrai})
  print(r.status_code, r.headers["Content-Type"], "| flux terminé :", r.raw.closed)
  locale chemin = fichier.joindre(fichier.dossiertemp(), "galerie_image.png")
  locale morceaux = r:iter_content(32)
  fichier.ecrireoctets(chemin, joindre(morceaux, ""))
  print(#morceaux, "morceaux, taille du fichier :", fichier.taille(chemin), "octets")
  print("signature PNG :", web.repr(binaire.extraire(fichier.lireoctets(chemin), 1, 8)))
  && lecture brute par blocs (r.raw:read)
  r = web.get(SERVEUR + "/bytes/10", {params = {seed = 7}, stream = vrai})
  print("raw.read(4) :", web.repr(r.raw:read(4)), "| reste :", web.repr(r.raw:read()))
retourner

procedure EX_FLUX_LIGNES
  && Réponse en flux (Transfer-Encoding: chunked) lue ligne à ligne : iter_lines
  locale r = web.get(SERVEUR + "/stream/4", {stream = vrai, params = {source = "galerie"}})
  print("Transfer-Encoding :", r.headers["Transfer-Encoding"])
  pour chaque ligne dans r:iter_lines()
    locale d = web.loads(ligne)
    print("ligne", d.id, "→", d.args)
  suivant
  && iter_content avec decode_unicode : des textes plutôt que des octets
  r = web.get(SERVEUR + "/encoding/utf8", {stream = vrai})
  locale morceaux = r:iter_content(40, vrai)
  print(#morceaux, "morceaux de 40 caractères ; le 3e :", web.repr(morceaux[3]))
retourner

procedure EX_COMPRESSION
  && Compression gzip / deflate : r.content est décompressé, r.raw garde les octets reçus
  pour chaque chemin dans {"/gzip", "/deflate"}
    locale r = web.get(SERVEUR + chemin)
    print(chemin, "| Content-Encoding :", r.headers["Content-Encoding"], "| Content-Length :", r.headers["Content-Length"], "| décompressé :", #r.content, "octets")
    print("   ", web.dict_keys(r:json()))
  suivant
  locale r = web.get(SERVEUR + "/gzip", {stream = vrai})
  locale brut = r.raw:read()
  print("octets bruts gzip :", web.repr(binaire.extraire(brut, 1, 3)), "→", #web.gunzip(brut), "octets une fois décompressés")
retourner

procedure EX_ENCODAGE
  && Encodages : encoding (en-têtes), apparent_encoding (détection), correction manuelle
  locale r = web.get(SERVEUR + "/encoding/latin1")
  print("Content-Type :", r.headers["Content-Type"], "→ encoding :", r.encoding, "| détecté :", r.apparent_encoding)
  print("texte :", web.BeautifulSoup(r.text, "html.parser").p.text)
  r.encoding = "utf-8"
  print("forcé en utf-8 :", web.BeautifulSoup(r.text, "html.parser").p.text)
  && BeautifulSoup lit la balise <meta charset> quand on lui donne les octets
  locale s = web.BeautifulSoup(r.content, "html.parser")
  print("depuis les octets :", s.p.text, "| original_encoding :", s.original_encoding)
  r = web.get(SERVEUR + "/encoding/utf8")
  print("utf-8 :", r.encoding, "|", web.BeautifulSoup(r.text, "html.parser").p.text)
retourner

procedure EX_PAGINATION
  && Pagination d'une API par l'en-tête Link (r.links) jusqu'à la dernière page
  locale url_page = SERVEUR + "/api/livres?per_page=5"
  locale tous = {}
  tantque url_page <> nul
    locale r = web.get(url_page)
    locale page = r:json()
    print("page", page.page, "/", page.pages, ":", #page.livres, "livres | Link next :", r.links["next"] <> nul)
    pour chaque l dans page.livres
      inserer(tous, l.titre)
    suivant
    url_page = nul
    si r.links["next"] <> nul
      url_page = r.links["next"]["url"]
    finsi
  fintantque
  print(#tous, "titres :", web.list(tous))
  print("X-Total-Count :", web.get(SERVEUR + "/api/livres").headers["X-Total-Count"])
retourner

procedure EX_API_CRUD
  && API REST : créer (201 + Location), lire, modifier, supprimer ; erreurs 404 et 422
  locale s = web.Session_()
  locale jeton = s:post(SERVEUR + "/api/jeton", {json = {client_id = "galerie", client_secret = "s3cr3t"}}):json().access_token
  s.headers["Authorization"] = "Bearer " + jeton
  locale r = s:post(SERVEUR + "/api/livres", {json = {titre = "Le Jardin d'hiver", auteur = "Rose Jardinier", prix = 15.5}})
  print("créer     :", r.status_code, r.reason, "| Location :", r.headers["Location"], "| id :", r:json().id)
  r = s:get(SERVEUR + "/api/livres/9")
  print("lire      :", r.status_code, r:json().titre, "—", r:json().auteur, "| ETag :", r.headers["ETag"])
  r = s:put(SERVEUR + "/api/livres/9", {json = {prix = 25}})
  print("modifier  :", r.status_code, "prix =", r:json().prix)
  r = s:delete(SERVEUR + "/api/livres/9")
  print("supprimer :", r.status_code, r.reason, web.repr(r.text))
  r = s:get(SERVEUR + "/api/livres/99")
  print("introuvable :", r.status_code, r:json())
  r = s:post(SERVEUR + "/api/livres", {json = {prix = 3}})
  print("invalide  :", r.status_code, r:json().erreurs)
retourner

procedure EX_RETRY
  && Nouvelles tentatives automatiques : HTTPAdapter + Retry (503 deux fois, puis 200)
  locale s = web.Session_()
  locale strategie = web.Retry(3, {backoff_factor = 0.1, status_forcelist = {500, 502, 503, 504}})
  s:mount("http://", web.HTTPAdapter({max_retries = strategie}))
  print(strategie)
  locale r = s:get(SERVEUR + "/instable/" + CLE_UNIQUE("retry"))
  print("après nouvelles tentatives :", r.status_code, r:json())
  && sans stratégie : la première réponse 503 est rendue telle quelle
  r = web.get(SERVEUR + "/instable/" + CLE_UNIQUE("sans"))
  print("sans Retry :", r.status_code, r:json().erreur)
  && trop peu de tentatives : RetryError
  s:mount("http://", web.HTTPAdapter({max_retries = web.Retry(1, {status_forcelist = {503}})}))
  essayer
    s:get(SERVEUR + "/instable/" + CLE_UNIQUE("court"))
  capturer e
    print(e.type, ":", web.re_sub("court-[0-9-]+", "…", e.message))
  finessayer
retourner

procedure EX_LIMITE_DEBIT
  && Limitation de débit : 429 Too Many Requests, attente de Retry-After puis nouvel essai
  locale cle = CLE_UNIQUE("debit")
  pour i = 1 a 4
    locale r = web.get(SERVEUR + "/limite/" + cle)
    si r.status_code = 429
      locale attente = web.int(r.headers["Retry-After"])
      print("requête", i, ": 429, attendre", attente, "s")
      systeme.attendre(attente)
      r = web.get(SERVEUR + "/limite/" + cle)
    finsi
    print("requête", i, ":", r.status_code, r:json(), "| restantes :", r.headers["X-RateLimit-Remaining"])
  suivant
retourner

procedure EX_HOOKS
  && Crochets (hooks) : journaliser chaque réponse, lever les erreurs automatiquement
  JOURNAL_HTTP = {}
  locale s = web.Session_()
  s.hooks = {response = {@JOURNALISER, @VERIFIER_STATUT}}
  s:get(SERVEUR + "/redirect/2")
  essayer
    s:get(SERVEUR + "/status/503")
  capturer e
    print("crochet → ", e.type, e.message)
  finessayer
  pour chaque ligne dans JOURNAL_HTTP
    print(ligne)
  suivant
retourner

procedure JOURNALISER(r)
  inserer(JOURNAL_HTTP, r.request.method + " " + r.request.path_url + " → " + r.status_code)
retourner

procedure VERIFIER_STATUT(r)
  r:raise_for_status()
retourner

procedure EX_MOCK
  && Tester sans réseau : MockAdapter monté sur un préfixe (à la manière de requests-mock)
  locale m = web.MockAdapter()
  m:get("mock://api.exemple/utilisateurs/1", {json = {id = 1, nom = "Ada"}})
  m:post("mock://api.exemple/utilisateurs", {status_code = 201, json = {id = 2}, headers = {location = "mock://api.exemple/utilisateurs/2"}})
  m:get("mock://api.exemple/meteo", {{status_code = 503}, {text = "ensoleillé"}})
  m:get("mock://api.exemple/panne", {exc = "ConnectTimeout"})
  m:get("mock://api.exemple/echo", @MOCK_ECHO)
  locale s = web.Session_()
  s:mount("mock://", m)
  print(s:get("mock://api.exemple/utilisateurs/1"):json())
  locale r = s:post("mock://api.exemple/utilisateurs", {json = {nom = "Bob"}})
  print(r.status_code, r.headers["Location"], "| corps envoyé :", m.last_request.body)
  print("réponses successives :", s:get("mock://api.exemple/meteo").status_code, s:get("mock://api.exemple/meteo").text)
  print("dynamique :", s:get("mock://api.exemple/echo?x=42").text)
  essayer
    s:get("mock://api.exemple/panne")
  capturer e
    print("exception simulée :", e.type)
  finessayer
  essayer
    s:get("mock://api.exemple/inconnu")
  capturer e
    print(e.type, ":", e.message)
  finessayer
  print("appels :", m.call_count)
retourner

fonction MOCK_ECHO(requete_)
  && réponse calculée à partir de la requête reçue
retourner {text = "vous avez demandé " + requete_.url, headers = {["X-Mock"] = "oui"}}

procedure EX_CACHE_CONDITIONNEL
  && Requêtes conditionnelles : ETag / If-None-Match et Last-Modified → 304 Not Modified
  locale r = web.get(SERVEUR + "/api/livres/2")
  locale etag = r.headers["ETag"]
  print("1re requête :", r.status_code, "| ETag :", etag, "| Last-Modified :", r.headers["Last-Modified"])
  r = web.get(SERVEUR + "/etag/livre-2-v1", {headers = {["If-None-Match"] = "livre-2-v1"}})
  print("If-None-Match :", r.status_code, r.reason, "| corps :", web.repr(r.text))
  r = web.get(SERVEUR + "/cache", {headers = {["If-Modified-Since"] = "Mon, 02 Mar 2026 10:00:00 GMT"}})
  print("If-Modified-Since :", r.status_code)
  print("date HTTP :", web.formatdate(0), "→", web.parsedate("Thu, 01 Jan 1970 00:00:00 GMT"))
retourner

procedure EX_PROXY
  && Passer par un proxy HTTP : proxies = {http = …} (le serveur de test joue ici le rôle du proxy)
  locale r = web.get("http://site-fictif.exemple/get", {params = {page = 1}, proxies = {http = SERVEUR}})
  print("réponse :", r.status_code, "| URL demandée au proxy :", r:json().url, "| Host :", r:json().headers["Host"])
  && identifiants du proxy dans son URL → en-tête Proxy-Authorization
  locale p = web.urlparse(SERVEUR)
  r = web.get("http://site-fictif.exemple/headers", {proxies = {http = "http://agent:secret@" + p.netloc}})
  print("Proxy-Authorization :", r:json().headers["Proxy-Authorization"])
  && une session peut avoir ses proxies par défaut ; HTTPS par proxy (CONNECT) n'est pas pris en charge
  locale s = web.Session_()
  s.proxies = {http = SERVEUR, https = SERVEUR}
  print("session :", s:get("http://autre.exemple/ip"):json())
  essayer
    s:get("https://autre.exemple/ip")
  capturer e
    print(e.type)
  finessayer
retourner

procedure EX_INTERNET
  && Une vraie requête sur Internet (https://httpbin.org) : identique au serveur local, si le réseau le permet
  essayer
    locale r = web.get("https://httpbin.org/get", {params = {source = "weblexis"}, timeout = 5})
    print(r.status_code, r:json().args, "| TLS :", commencepar(r.url, "https"))
  capturer e
    print("pas d'accès à Internet ici :", e.type)
    print("(même code, même résultat qu'avec SERVEUR + " + web.repr("/get") + ")")
  finessayer
retourner
