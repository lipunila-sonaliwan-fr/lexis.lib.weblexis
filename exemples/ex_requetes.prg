&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : Requests, les bases (GET, POST, paramètres, en-têtes, réponses, erreurs)

procedure EX_GET
  && Première requête GET : statut, en-têtes, texte et JSON de la réponse
  locale r = web.get(SERVEUR + "/get")
  print(r)
  print("status_code :", r.status_code, "| ok :", r.ok, "| reason :", r.reason)
  print("Content-Type :", r.headers["content-type"])
  print("url :", r.url)
  locale donnees = r:json()
  print("clés du JSON :", web.list(web.dict_keys(donnees)))
  print("origin :", donnees["origin"], "| User-Agent :", donnees.headers["User-Agent"])
retourner

procedure EX_PARAMS
  && Paramètres d'URL : dictionnaire, valeurs multiples, liste de paires, encodage automatique
  locale r = web.get(SERVEUR + "/get", {params = {q = "café crème", page = 2}})
  print(r.url)
  print(r:json().args)
  && une liste de valeurs produit un paramètre répété
  r = web.get(SERVEUR + "/get", {params = {tag = {"roman", "policier"}, tri = "prix"}})
  print(r.url)
  && une liste de paires garde l'ordre et la casse des clés ; None (NONE) est ignoré
  r = web.get(SERVEUR + "/get?source=galerie", {params = {{"Mot", "été"}, {"vide", NONE}, {"n", 3}}})
  print(r.url)
  print(r:json()["args"])
retourner

procedure EX_POST_FORM
  && POST d'un formulaire (data = dictionnaire → application/x-www-form-urlencoded)
  locale r = web.post(SERVEUR + "/post", {data = {nom = "Zoé Martin", ville = "Villefleurie", options = {"lettre", "ateliers"}}})
  print("Content-Type envoyé :", r.request.headers["Content-Type"])
  print("corps envoyé :", r.request.body)
  pprint(r:json().form)
  && data peut aussi être un texte brut
  r = web.post(SERVEUR + "/post", {data = "ligne 1" + car(10) + "ligne 2", headers = {["Content-Type"] = "text/plain"}})
  print(web.repr(r:json().data))
retourner

procedure EX_POST_JSON
  && POST JSON (json = …) : sérialisation, Content-Type, lecture de la réponse
  locale commande = {client = "C-042", lignes = {{livre = 2, quantite = 1}, {livre = 6, quantite = 2}}, cadeau = vrai, note = NONE}
  locale r = web.post(SERVEUR + "/post", {json = commande})
  print("Content-Type :", r.request.headers["Content-Type"])
  print("corps :", r.request.body)
  locale recu = r:json()["json"]
  print("le serveur a reçu :", recu)
  print("deuxième ligne :", recu.lignes[2], "| note :", recu.note, web.isnone(recu.note))
retourner

procedure EX_METHODES
  && PUT, PATCH, DELETE, HEAD et OPTIONS
  print("PUT    :", web.put(SERVEUR + "/put", {data = {statut = "lu"}}):json().form)
  print("PATCH  :", web.patch(SERVEUR + "/patch", {json = {note = 5}}):json().json)
  print("DELETE :", web.delete(SERVEUR + "/delete", {params = {id = 7}}):json().args)
  locale r = web.head(SERVEUR + "/get")
  print("HEAD   :", r.status_code, "| corps :", web.repr(r.text), "| Content-Length :", r.headers["Content-Length"])
  print("OPTIONS:", web.options(SERVEUR + "/anything"):json().method)
  && request(méthode, url) : la forme générale
  print("request:", web.request("GET", SERVEUR + "/anything/x", {params = {a = 1}}):json().url)
retourner

procedure EX_ENTETES
  && En-têtes personnalisés et dictionnaire insensible à la casse (CaseInsensitiveDict)
  locale ent = {["User-Agent"] = "galerie-weblexis/1.0", accept_language = "fr-FR", ["X-Trace"] = "abc123"}
  locale r = web.get(SERVEUR + "/headers", {headers = ent})
  pprint(r:json().headers)
  && les en-têtes de la réponse se lisent sans souci de casse
  print(r.headers["CONTENT-TYPE"], "=", r.headers["content-type"])
  print("Server" $ web.str(r.headers:keys()), r.headers:get("X-Absent", "(absent)"))
  locale h = web.CaseInsensitiveDict({accept = "text/html"})
  h["Cache-Control"] = "no-cache"
  print(h, h["cache-control"], #h)
retourner

procedure EX_REPONSE
  && L'objet Response : propriétés utiles et requête d'origine
  locale r = web.get(SERVEUR + "/json")
  print("statut      :", r.status_code, r.reason)
  print("encoding    :", r.encoding, "| apparent :", r.apparent_encoding)
  print("octets      :", #r.content, "| caractères :", #r.text)
  print("requête     :", r.request, r.request.method, r.request.url)
  print("elapsed < 5 s :", r.elapsed:total_seconds() < 5)
  print("history     :", r.history, "| is_redirect :", r.is_redirect)
  locale d = r:json()
  print("diaporama   :", d.diaporama.titre, "—", #d.diaporama.diapositives, "diapositives")
  print("2e diapositive :", d.diaporama.diapositives[2])
retourner

procedure EX_CODES
  && Codes de statut : requests.codes, ok, raise_for_status
  locale codes = web.codes()
  print("codes.ok =", codes.ok, "| codes.not_found =", codes.not_found, "| codes.teapot =", codes.teapot)
  pour chaque st dans {200, 201, 404, 418, 500}
    locale r = web.get(SERVEUR + "/status/" + st)
    print(st, r.reason, "→ ok :", r.ok)
  suivant
  locale r = web.get(SERVEUR + "/status/404")
  essayer
    r:raise_for_status()
  capturer e
    print(e.type + " :", e.message)
    print("réponse attachée :", e.response, e.response.status_code)
  finessayer
retourner

procedure EX_ERREURS
  && Exceptions : hiérarchie et capture (essayer … capturer e)
  locale essais = {{"http://127.0.0.1:1/", "serveur absent"}, {"exemple.org/page", "schéma manquant"}, {"ftp://exemple.org/", "schéma non pris en charge"}, {"http://", "hôte manquant"}}
  pour chaque t dans essais
    essayer
      web.get(t[1], {timeout = 2})
    capturer e
      print(t[2], "→", e.type, "| RequestException :", e:est("RequestException"), "| ValueError :", e:est("ValueError"))
    finessayer
  suivant
  essayer
    web.get(SERVEUR + "/json"):json()
    web.get(SERVEUR + "/html"):json()
  capturer e
    print("JSON invalide →", web.repr(e))
    print("mro :", e:mro())
  finessayer
retourner

procedure EX_TIMEOUT
  && Délais : timeout = secondes, ou (connexion, lecture)
  locale r = web.get(SERVEUR + "/delay/1", {timeout = 5})
  print("réponse en moins de 5 s :", r.status_code)
  essayer
    web.get(SERVEUR + "/delay/2", {timeout = 0.5})
  capturer e
    print(e.type, ":", e.message)
    print("est un Timeout :", e:est("Timeout"), "| est un ConnectionError :", e:est("ConnectionError"))
  finessayer
  essayer
    web.get(SERVEUR + "/delay/2", {timeout = web.tuple(3, 0.5)})
  capturer e
    print("tuple (3, 0.5) →", e.type)
  finessayer
retourner

procedure EX_REDIRECTIONS
  && Redirections : history, allow_redirects = faux, POST → GET (303), limite
  locale r = web.get(SERVEUR + "/redirect/3")
  print("url finale :", r.url)
  pour chaque h dans r.history
    print("  ", h.status_code, h.url, "→", h.headers["Location"])
  suivant
  r = web.get(SERVEUR + "/redirect/3", {allow_redirects = faux})
  print("sans suivre :", r.status_code, r.is_redirect, r.headers["Location"], "| suivante :", r.next.url)
  r = web.post(SERVEUR + "/redirect-to", {params = {url = "/get", status_code = 303}, data = {a = 1}})
  print("POST puis 303 →", r.request.method, r.url)
  locale s = web.Session_()
  s.max_redirects = 2
  essayer
    s:get(SERVEUR + "/redirect/5")
  capturer e
    print(e.type, ":", e.message)
  finessayer
retourner

procedure EX_COOKIES
  && Cookies : envoyer, recevoir, RequestsCookieJar
  locale r = web.get(SERVEUR + "/cookies", {cookies = {theme = "sombre", langue = "fr"}})
  print("envoyés :", r:json().cookies)
  r = web.get(SERVEUR + "/cookies/set?panier=3&visite=1", {allow_redirects = faux})
  print("Set-Cookie :", r.headers["Set-Cookie"])
  print("r.cookies :", r.cookies)
  print("dictionnaire :", r.cookies:get_dict(), "| panier =", r.cookies["panier"])
  locale jar = web.RequestsCookieJar()
  jar:set("jeton", "x1", {domain = "127.0.0.1", path = "/cookies"})
  jar:set("autre", "y2", {domain = "127.0.0.1", path = "/ailleurs"})
  print(jar)
  print("selon le chemin :", web.get(SERVEUR + "/cookies", {cookies = jar}):json().cookies)
retourner

procedure EX_REQUETE_PREPAREE
  && Request et PreparedRequest : préparer, inspecter, modifier puis envoyer
  locale req = web.Request_("POST", SERVEUR + "/anything", {params = {v = 2}, json = {titre = "Brouillon"}, headers = {x_client = "galerie"}})
  locale p = req:prepare()
  print(p, p.method, p.url)
  print("en-têtes :", p.headers)
  print("corps    :", p.body, "| path_url :", p.path_url)
  p.body = web.dumps({titre = "Version finale"})
  locale s = web.Session_()
  locale r = s:send(p, {timeout = 5})
  print("reçu     :", r:json().json, r:json().headers["Content-Length"])
  && prepare_request fusionne les réglages de la session
  s.headers:update({["X-Session"] = "s1"})
  locale p2 = s:prepare_request(web.Request_("GET", SERVEUR + "/headers"))
  print("avec la session :", p2.headers["X-Session"], p2.headers["User-Agent"])
retourner
