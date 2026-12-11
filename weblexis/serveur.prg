&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : serveur HTTP de test local, à la manière de httpbin.org, plus un site fictif
&&   (« Librairie des Tilleuls » : pages HTML, API JSON, formulaire de connexion, flux RSS)
&&   srv = web.serveur_test()   → "http://127.0.0.1:8765"   …   web.arreter_serveur_test()
&&   Le serveur tourne dans un fil d'exécution : une connexion à la fois, « Connection: close ».

fonction SERVEUR_TEST(port)
  && lance le serveur de test (s'il ne tourne pas déjà) et renvoie son adresse ;
  && si le port est pris, les 20 ports suivants sont essayés
  port = port ou 8765
  pour chaque k, s dans WLX.serveurs
    retourner s.url
  suivant
  && le fil exécute un petit programme qui charge cette bibliothèque : on le place dans un
  && dossier temporaire avec une copie du fichier .lxb
  locale lxb = nul
  pour chaque b dans bibliotheques()
    si minuscule(b.nom) = "weblexis"
      lxb = b.chemin
    finsi
  suivant
  si lxb = nul
    erreur WLX_EXCEPTION("RuntimeError", "weblexis.lxb introuvable")
  finsi
  locale dernier_msg = ""
  pour p = port a port + 20
    locale dossier = fichier.joindre(fichier.dossiertemp(), "weblexis_serveur_" + p)
    fichier.creerdossier(fichier.joindre(dossier, "lib"))
    fichier.copier(lxb, fichier.joindre(dossier, "lib", "weblexis.lxb"))
    locale prg = fichier.joindre(dossier, "serveur.prg")
    fichier.ecrire(prg, "locale w = paquet(" + '"' + "weblexis" + '"' + ")" + car(10) + "w.serveur_executer(" + p + ")" + car(10))
    locale f = fil.demarrer(prg)
    locale pret = f:recevoir(10)
    si pret = "pret"
      locale u = "http://127.0.0.1:" + p
      WLX.serveurs["p" + p] = {fil = f, url = u, port = p}
      retourner u
    finsi
    dernier_msg = sisinon(type(pret) = "chaine", pret, "pas de réponse")
    essayer
      f:joindre()
    capturer e
    finessayer
  suivant
  erreur WLX_EXCEPTION("RuntimeError", "le serveur de test n'a pas démarré : " + dernier_msg)
retourner nul

procedure ARRETER_SERVEUR_TEST(port)
  && arrête le serveur de test (indispensable avant la fin du programme)
  pour chaque k, s dans WLX.serveurs
    si port = nul ou s.port = port
      essayer
        locale c = reseau.connecter("127.0.0.1", s.port, {delai = 2})
        c:envoyer("GET /__arret HTTP/1.1" + car(13) + car(10) + "Host: x" + car(13) + car(10) + car(13) + car(10))
        c:recevoir("t")
        c:fermer()
        s.fil:joindre()
      capturer e
      finessayer
      WLX.serveurs[k] = nul
    finsi
  suivant
retourner

&& ------------------------------------------------------------------ boucle du serveur (dans le fil)

procedure SERVEUR_EXECUTER(port)
  locale ecoute = nul
  essayer
    ecoute = reseau.ecouter(port, "127.0.0.1")
  capturer e
    fil.envoyer("port " + port + " indisponible (" + chaine(e) + ")")
    retourner
  finessayer
  WLX.srv = {etat = {}, compteurs = {}, sessions = {}, livres = SRV_LIVRES(), suivant_id = 13}
  si fil.estenfant()
    fil.envoyer("pret")
  finsi
  tantque vrai
    locale c = nul
    essayer
      c = ecoute:accepter()
    capturer e
      boucler
    finessayer
    locale continuer = vrai
    essayer
      c:delai(10)
      continuer = SRV_TRAITER(c)
    capturer e
      essayer
        SRV_ENVOYER(c, 500, {{"Content-Type", "text/plain; charset=utf-8"}}, "Erreur du serveur de test : " + EXCEPTION_TEXTE(e))
      capturer e2
      finessayer
    finessayer
    essayer
      c:fermer()
    capturer e
    finessayer
    si continuer = faux
      sortir
    finsi
  fintantque
  ecoute:fermer()
retourner

fonction SRV_LIRE_REQUETE(c)
  locale ligne = c:recevoir()
  si ligne = nul
    retourner nul
  finsi
  locale parts = decouper(ligne, " ")
  locale req = {methode = parts[1], cible = parts[2] ou "/", entetes = {}, corps = ""}
  locale l = c:recevoir()
  tantque l <> nul et l <> ""
    locale p = position(":", l)
    si p > 0
      inserer(req.entetes, {rogner(gauche(l, p - 1)), rogner(souschaine(l, p + 1))})
    finsi
    l = c:recevoir()
  fintantque
  locale cl = WLX_ENTETE(req.entetes, "content-length")
  locale te = minuscule(WLX_ENTETE(req.entetes, "transfer-encoding") ou "")
  si cl <> nul et nombre(cl) > 0
    locale n = nombre(cl)
    locale morceaux = {}
    tantque n > 0
      locale m = c:recevoir(n)
      si m = nul
        sortir
      finsi
      inserer(morceaux, m)
      n -= binaire.longueur(m)
    fintantque
    req.corps = joindre(morceaux, "")
  sinonsi contient(te, "chunked")
    locale fl = {mode = "chunked", reste = 0, fini = faux, sock = c, tampon = ""}
    req.corps = WLX_FLUX_TOUT(fl)
  finsi
  && forme absolue (requête reçue en tant que proxy) : « GET http://hote/chemin HTTP/1.1 »
  si commencepar(minuscule(req.cible), "http://") ou commencepar(minuscule(req.cible), "https://")
    locale u = URL_DECOMPOSER(req.cible)
    req.proxy = vrai
    req.cible = sisinon(u.path = "", "/", u.path) + sisinon(u.query <> "", "?" + u.query, "")
  finsi
  locale q = position("?", req.cible)
  req.chemin = req.cible
  req.query = ""
  si q > 0
    req.chemin = gauche(req.cible, q - 1)
    req.query = souschaine(req.cible, q + 1)
  finsi
  req.args = PARSE_QSL(req.query, {keep_blank_values = vrai})
  req.origine = "127.0.0.1"
retourner req

procedure SRV_ENVOYER(c, statut, entetes, corps)
  locale l = {"HTTP/1.1 " + statut + " " + (RAISONS()[statut] ou "Unknown")}
  locale a_type = faux
  pour chaque e dans entetes
    inserer(l, e[1] + ": " + e[2])
    si minuscule(e[1]) = "content-type"
      a_type = vrai
    finsi
  suivant
  inserer(l, "Server: weblexis-test/" + WEBLEXIS_VERSION)
  inserer(l, "Connection: close")
  si WLX_ENTETE(entetes, "transfer-encoding") = nul
    inserer(l, "Content-Length: " + binaire.longueur(corps ou ""))
  finsi
  si WLX.srv <> nul et WLX.srv.head
    corps = ""
  finsi
  c:envoyer(joindre(l, car(13) + car(10)) + car(13) + car(10) + car(13) + car(10) + (corps ou ""))
retourner

procedure SRV_JSON(c, statut, v, entetes)
  locale e = {{"Content-Type", "application/json"}}
  pour chaque x dans entetes ou {}
    inserer(e, x)
  suivant
  SRV_ENVOYER(c, statut, e, DUMPS(v, {indent = 2, ensure_ascii = faux, sort_keys = vrai}) + car(10))
retourner

procedure SRV_HTML(c, statut, html_, entetes)
  locale e = {{"Content-Type", "text/html; charset=utf-8"}}
  pour chaque x dans entetes ou {}
    inserer(e, x)
  suivant
  SRV_ENVOYER(c, statut, e, html_)
retourner

procedure SRV_REDIRIGER(c, statut, loc, entetes)
  locale e = {{"Location", loc}, {"Content-Type", "text/html; charset=utf-8"}}
  pour chaque x dans entetes ou {}
    inserer(e, x)
  suivant
  SRV_ENVOYER(c, statut, e, "<!doctype html><title>Redirection</title><p>Redirection vers <a href=" + '"' + loc + '"' + ">" + loc + "</a>.</p>")
retourner

fonction SRV_SEGMENTS(chemin)
  locale r = {}
  pour chaque s dans decouper(chemin, "/")
    si s <> ""
      inserer(r, UNQUOTE(s))
    finsi
  suivant
retourner r

fonction SRV_ENTETES_DICT(req)
  locale d = WLX_DICT({})
  pour chaque e dans req.entetes
    locale k = WLX_TITRE_ENTETE(e[1])
    si d[k] <> nul
      d[k] = d[k] + "," + e[2]
    sinon
      d[k] = e[2]
    finsi
  suivant
retourner d

fonction SRV_ARGS_DICT(req)
  locale d = WLX_DICT({})
  pour chaque p dans req.args
    si d[p[1]] = nul
      d[p[1]] = p[2]
    sinonsi type(d[p[1]]) = "table"
      inserer(d[p[1]], p[2])
    sinon
      d[p[1]] = WLX_LISTE({d[p[1]], p[2]})
    finsi
  suivant
retourner d

fonction SRV_COOKIES(req)
  locale d = WLX_DICT({})
  locale h = WLX_ENTETE(req.entetes, "cookie")
  si h <> nul
    pour chaque m dans decouper(h, ";")
      locale p = position("=", m)
      si p > 0
        d[rogner(gauche(m, p - 1))] = rogner(souschaine(m, p + 1))
      finsi
    suivant
  finsi
retourner d

fonction SRV_URL(req)
  locale h = WLX_ENTETE(req.entetes, "host") ou "127.0.0.1"
retourner "http://" + h + req.cible

fonction SRV_ECHO(req, avec_corps, avec_methode)
  && corps JSON de httpbin : args, data, files, form, headers, json, method, origin, url
  locale d = WLX_DICT({})
  d["args"] = SRV_ARGS_DICT(req)
  si avec_corps
    locale ct = minuscule(WLX_ENTETE(req.entetes, "content-type") ou "")
    locale form = WLX_DICT({})
    locale files = WLX_DICT({})
    locale data = ""
    locale js = WLX.none
    si contient(ct, "application/x-www-form-urlencoded")
      pour chaque p dans PARSE_QSL(req.corps, {keep_blank_values = vrai})
        SRV_AJOUTER(form, p[1], p[2])
      suivant
    sinonsi contient(ct, "multipart/form-data")
      locale prm = WLX_PARAMETRES_ENTETE(WLX_ENTETE(req.entetes, "content-type"))
      pour chaque partie dans SRV_MULTIPART(req.corps, prm.params["boundary"])
        si partie.fichier <> nul
          SRV_AJOUTER(files, partie.nom, WLX_DECODER(partie.contenu, "utf-8"))
        sinon
          SRV_AJOUTER(form, partie.nom, WLX_DECODER(partie.contenu, "utf-8"))
        finsi
      suivant
    sinon
      data = WLX_DECODER(req.corps, "utf-8")
      essayer
        si data <> ""
          js = LOADS(data)
        finsi
      capturer e
        js = WLX.none
      finessayer
    finsi
    d["data"] = data
    d["files"] = files
    d["form"] = form
  finsi
  d["headers"] = SRV_ENTETES_DICT(req)
  si avec_corps
    d["json"] = js
  finsi
  si avec_methode
    d["method"] = req.methode
  finsi
  d["origin"] = req.origine
  d["url"] = SRV_URL(req)
retourner d

procedure SRV_AJOUTER(d, k, v)
  si d[k] = nul
    d[k] = v
  sinonsi type(d[k]) = "table"
    inserer(d[k], v)
  sinon
    d[k] = WLX_LISTE({d[k], v})
  finsi
retourner

fonction SRV_MULTIPART(corps, borne)
  && parties d'un corps multipart/form-data : {nom, fichier, type, contenu}
  locale r = {}
  si borne = nul
    retourner r
  finsi
  locale sep = "--" + borne
  locale crlf = car(13) + car(10)
  locale morceaux = decouper(corps, sep)
  pour chaque m dans morceaux
    si commencepar(m, crlf)
      m = binaire.extraire(m, 3)
    finsi
    locale fin_ = position(crlf + crlf, m)
    si fin_ > 0
      locale tete = gauche(m, fin_ - 1)
      locale contenu = souschaine(m, fin_ + 4)
      si finitpar(contenu, crlf)
        contenu = gauche(contenu, #contenu - 2)
      finsi
      locale partie = {nom = "", fichier = nul, type = nul, contenu = contenu}
      pour chaque ligne dans decouper(tete, crlf)
        locale p = position(":", ligne)
        si p > 0
          locale nom = minuscule(rogner(gauche(ligne, p - 1)))
          locale v = rogner(souschaine(ligne, p + 1))
          si nom = "content-disposition"
            locale prm = WLX_PARAMETRES_ENTETE(v)
            partie.nom = prm.params["name"] ou ""
            partie.fichier = prm.params["filename"]
          sinonsi nom = "content-type"
            partie.type = v
          finsi
        finsi
      suivant
      inserer(r, partie)
    finsi
  suivant
retourner r

fonction SRV_AUTH_BASIC(req)
  && {utilisateur, motdepasse} ou nul
  locale a = WLX_ENTETE(req.entetes, "authorization")
  si a = nul ou non commencepar(minuscule(a), "basic ")
    retourner nul
  finsi
  locale t = B64DECODE(rogner(souschaine(a, 7)))
  locale p = position(":", t)
  si p = 0
    retourner nul
  finsi
retourner {gauche(t, p - 1), souschaine(t, p + 1)}

&& ------------------------------------------------------------------ routes

fonction SRV_TRAITER(c)
  locale req = SRV_LIRE_REQUETE(c)
  si req = nul
    retourner vrai
  finsi
  locale ch = req.chemin
  locale seg = SRV_SEGMENTS(ch)
  locale m = req.methode
  WLX.srv.head = m = "HEAD"
  si m = "HEAD"
    m = "GET"
    req.methode = "GET"
  finsi
  locale s1 = seg[1] ou ""
  si ch = "/__arret"
    SRV_ENVOYER(c, 200, {{"Content-Type", "text/plain"}}, "arrêt")
    retourner faux
  finsi
  si ch = "/"
    SRV_HTML(c, 200, SRV_PAGE_ACCUEIL())
    retourner vrai
  finsi
  si ch = "/get" ou ch = "/delete" ou ch = "/post" ou ch = "/put" ou ch = "/patch"
    locale attendu = majuscule(s1)
    si m <> attendu
      SRV_HTML(c, 405, "<!doctype html><title>405 Method Not Allowed</title><h1>Method Not Allowed</h1>", {{"Allow", attendu + ", OPTIONS"}})
      retourner vrai
    finsi
    SRV_JSON(c, 200, SRV_ECHO(req, m <> "GET", faux))
    retourner vrai
  finsi
  si s1 = "anything"
    SRV_JSON(c, 200, SRV_ECHO(req, vrai, vrai))
    retourner vrai
  finsi
  si ch = "/headers"
    locale d = WLX_DICT({})
    d["headers"] = SRV_ENTETES_DICT(req)
    SRV_JSON(c, 200, d)
    retourner vrai
  finsi
  si ch = "/ip"
    SRV_JSON(c, 200, WLX_DICT({["origin"] = req.origine}))
    retourner vrai
  finsi
  si ch = "/user-agent"
    SRV_JSON(c, 200, WLX_DICT({["user-agent"] = WLX_ENTETE(req.entetes, "user-agent")}))
    retourner vrai
  finsi
  si s1 = "status"
    locale codes_ = decouper(seg[2] ou "200", ",")
    locale st = nombre(codes_[1]) ou 200
    si st >= 300 et st < 400
      SRV_REDIRIGER(c, st, "/redirect/1")
    sinonsi st = 418
      SRV_ENVOYER(c, 418, {{"Content-Type", "text/plain; charset=utf-8"}, {"X-More-Info", "http://tools.ietf.org/html/rfc2324"}}, car(10) + "    -=[ teapot ]=-" + car(10))
    sinonsi st = 401
      SRV_ENVOYER(c, 401, {{"WWW-Authenticate", 'Basic realm="Fake Realm"'}}, "")
    sinon
      SRV_ENVOYER(c, st, {{"Content-Type", "text/html; charset=utf-8"}}, "")
    finsi
    retourner vrai
  finsi
  si s1 = "redirect" ou s1 = "relative-redirect" ou s1 = "absolute-redirect"
    locale n = nombre(seg[2] ou "1") ou 1
    locale suite = sisinon(n <= 1, "/get", "/" + s1 + "/" + (n - 1))
    si s1 = "absolute-redirect"
      suite = "http://" + (WLX_ENTETE(req.entetes, "host") ou "127.0.0.1") + suite
    finsi
    SRV_REDIRIGER(c, 302, suite)
    retourner vrai
  finsi
  si ch = "/redirect-to"
    locale a = SRV_ARGS_DICT(req)
    SRV_REDIRIGER(c, nombre(a["status_code"] ou "302") ou 302, a["url"] ou "/get")
    retourner vrai
  finsi
  si ch = "/cookies"
    SRV_JSON(c, 200, WLX_DICT({["cookies"] = SRV_COOKIES(req)}))
    retourner vrai
  finsi
  si ch = "/cookies/set"
    locale e = {}
    pour chaque p dans req.args
      inserer(e, {"Set-Cookie", p[1] + "=" + p[2] + "; Path=/"})
    suivant
    SRV_REDIRIGER(c, 302, "/cookies", e)
    retourner vrai
  finsi
  si s1 = "cookies" et seg[2] = "set" et #seg = 4
    SRV_REDIRIGER(c, 302, "/cookies", {{"Set-Cookie", seg[3] + "=" + seg[4] + "; Path=/"}})
    retourner vrai
  finsi
  si ch = "/cookies/delete"
    locale e = {}
    pour chaque p dans req.args
      inserer(e, {"Set-Cookie", p[1] + "=; Expires=Thu, 01 Jan 1970 00:00:00 GMT; Max-Age=0; Path=/"})
    suivant
    SRV_REDIRIGER(c, 302, "/cookies", e)
    retourner vrai
  finsi
  si s1 = "basic-auth"
    locale a = SRV_AUTH_BASIC(req)
    si a <> nul et a[1] = seg[2] et a[2] = seg[3]
      SRV_JSON(c, 200, WLX_DICT({["authenticated"] = vrai, ["user"] = a[1]}))
    sinon
      SRV_ENVOYER(c, 401, {{"WWW-Authenticate", 'Basic realm="Fake Realm"'}}, "")
    finsi
    retourner vrai
  finsi
  si ch = "/bearer"
    locale a = WLX_ENTETE(req.entetes, "authorization") ou ""
    si commencepar(a, "Bearer ")
      SRV_JSON(c, 200, WLX_DICT({["authenticated"] = vrai, ["token"] = souschaine(a, 8)}))
    sinon
      SRV_ENVOYER(c, 401, {{"WWW-Authenticate", "Bearer"}}, "")
    finsi
    retourner vrai
  finsi
  si s1 = "digest-auth"
    SRV_DIGEST(c, req, seg)
    retourner vrai
  finsi
  si ch = "/gzip" ou ch = "/deflate"
    locale d = WLX_DICT({})
    d[sisinon(ch = "/gzip", "gzipped", "deflated")] = vrai
    d["headers"] = SRV_ENTETES_DICT(req)
    d["method"] = m
    d["origin"] = req.origine
    locale brut = DUMPS(d, {indent = 2}) + car(10)
    locale z = sisinon(ch = "/gzip", archive.gzip(brut), archive.zlib(brut))
    SRV_ENVOYER(c, 200, {{"Content-Type", "application/json"}, {"Content-Encoding", sisinon(ch = "/gzip", "gzip", "deflate")}}, z)
    retourner vrai
  finsi
  si ch = "/encoding/utf8"
    SRV_HTML(c, 200, "<!doctype html><html><head><meta charset=" + '"' + "utf-8" + '"' + "><title>UTF-8</title></head><body><p>Où êtes-vous ? À bientôt, cœur d'œuvre — « déjà » ✓</p></body></html>")
    retourner vrai
  finsi
  si ch = "/encoding/latin1"
    && page en ISO-8859-1 sans charset dans Content-Type : le charset n'est que dans la balise meta
    locale page = "<!doctype html><html><head><meta charset=" + '"' + "iso-8859-1" + '"' + "><title>Café crème</title></head><body><p>Déjà vu à Noël, garçon !</p></body></html>"
    SRV_ENVOYER(c, 200, {{"Content-Type", "text/html"}}, WLX_ENCODER(page, "latin-1"))
    retourner vrai
  finsi
  si s1 = "stream"
    locale n = min(nombre(seg[2] ou "3") ou 3, 100)
    locale l = {"HTTP/1.1 200 OK", "Content-Type: application/json", "Transfer-Encoding: chunked", "Connection: close"}
    c:envoyer(joindre(l, car(13) + car(10)) + car(13) + car(10) + car(13) + car(10))
    pour i = 0 a n - 1
      locale d = WLX_DICT({})
      d["id"] = i
      d["url"] = SRV_URL(req)
      d["args"] = SRV_ARGS_DICT(req)
      locale ligne = DUMPS(d) + car(10)
      c:envoyer(minuscule(WLX_HEX(binaire.longueur(ligne))) + car(13) + car(10) + ligne + car(13) + car(10))
    suivant
    c:envoyer("0" + car(13) + car(10) + car(13) + car(10))
    retourner vrai
  finsi
  si s1 = "bytes" ou s1 = "stream-bytes"
    locale n = min(nombre(seg[2] ou "16") ou 16, 102400)
    locale a = SRV_ARGS_DICT(req)
    locale graine = nombre(a["seed"] ou "1") ou 1
    locale o = {}
    pour i = 1 a n
      graine = (graine * 1103515245 + 12345) % 2147483648
      inserer(o, entier(graine / 65536) % 256)
    suivant
    SRV_ENVOYER(c, 200, {{"Content-Type", "application/octet-stream"}}, binaire.depuisoctets(o))
    retourner vrai
  finsi
  si s1 = "delay"
    locale n = min(nombre(seg[2] ou "1") ou 1, 10)
    systeme.attendre(n)
    SRV_JSON(c, 200, SRV_ECHO(req, vrai, faux))
    retourner vrai
  finsi
  si ch = "/json"
    SRV_JSON(c, 200, SRV_DIAPORAMA())
    retourner vrai
  finsi
  si ch = "/html"
    SRV_HTML(c, 200, SRV_PAGE_HTML())
    retourner vrai
  finsi
  si ch = "/xml"
    SRV_ENVOYER(c, 200, {{"Content-Type", "application/xml"}}, SRV_PAGE_XML())
    retourner vrai
  finsi
  si ch = "/robots.txt"
    SRV_ENVOYER(c, 200, {{"Content-Type", "text/plain"}}, "User-agent: *" + car(10) + "Disallow: /deny" + car(10))
    retourner vrai
  finsi
  si ch = "/response-headers"
    locale e = {}
    locale d = WLX_DICT({})
    d["Content-Type"] = "application/json"
    pour chaque p dans req.args
      inserer(e, {p[1], p[2]})
      d[p[1]] = p[2]
    suivant
    SRV_JSON(c, 200, d, e)
    retourner vrai
  finsi
  si s1 = "etag"
    locale etag = '"' + (seg[2] ou "") + '"'
    locale inm = WLX_ENTETE(req.entetes, "if-none-match")
    si inm <> nul et (inm = etag ou inm = seg[2] ou inm = "*")
      SRV_ENVOYER(c, 304, {{"ETag", etag}}, "")
    sinon
      SRV_JSON(c, 200, SRV_ECHO(req, faux, faux), {{"ETag", etag}})
    finsi
    retourner vrai
  finsi
  si s1 = "cache"
    si WLX_ENTETE(req.entetes, "if-modified-since") <> nul ou WLX_ENTETE(req.entetes, "if-none-match") <> nul
      SRV_ENVOYER(c, 304, {}, "")
    sinon
      SRV_JSON(c, 200, SRV_ECHO(req, faux, faux), {{"Last-Modified", "Mon, 02 Mar 2026 10:00:00 GMT"}, {"ETag", '"' + "cache-1" + '"'}})
    finsi
    retourner vrai
  finsi
  si s1 = "links"
    locale n = nombre(seg[2] ou "5") ou 5
    locale k = nombre(seg[3] ou "0") ou 0
    locale l = {"<html><head><title>Links</title></head><body>"}
    pour i = 0 a n - 1
      si i = k
        inserer(l, i + " ")
      sinon
        inserer(l, "<a href='/links/" + n + "/" + i + "'>" + i + "</a> ")
      finsi
    suivant
    inserer(l, "</body></html>")
    SRV_HTML(c, 200, joindre(l, ""))
    retourner vrai
  finsi
  si ch = "/image/png"
    SRV_ENVOYER(c, 200, {{"Content-Type", "image/png"}}, B64DECODE("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAGklEQVR4nGP4z8CAFRHGIwH/NSHG/kAVOAACAIsfF/UjMpkAAAAASUVORK5CYII="))
    retourner vrai
  finsi
  si s1 = "instable"
    && 503 aux deux premiers appels (par clef), puis 200 : pour les nouvelles tentatives
    locale k = seg[2] ou "defaut"
    WLX.srv.compteurs[k] = (WLX.srv.compteurs[k] ou 0) + 1
    si WLX.srv.compteurs[k] <= 2
      SRV_JSON(c, 503, WLX_DICT({["erreur"] = "service momentanément indisponible", ["essai"] = WLX.srv.compteurs[k]}), {{"Retry-After", "0"}})
    sinon
      SRV_JSON(c, 200, WLX_DICT({["ok"] = vrai, ["essai"] = WLX.srv.compteurs[k]}))
    finsi
    retourner vrai
  finsi
  si s1 = "limite"
    && limitation de débit : 429 + Retry-After à chaque 3e requête (par clef)
    locale cle_l = "limite/" + (seg[2] ou "")
    WLX.srv.compteurs[cle_l] = (WLX.srv.compteurs[cle_l] ou 0) + 1
    locale n = WLX.srv.compteurs[cle_l]
    si n % 3 = 0
      SRV_JSON(c, 429, WLX_DICT({["erreur"] = "trop de requêtes"}), {{"Retry-After", "1"}, {"X-RateLimit-Remaining", "0"}})
    sinon
      SRV_JSON(c, 200, WLX_DICT({["requete"] = n}), {{"X-RateLimit-Limit", "2"}, {"X-RateLimit-Remaining", "" + (2 - n % 3)}})
    finsi
    retourner vrai
  finsi
  si s1 = "librairie"
    retourner SRV_LIBRAIRIE(c, req, seg)
  finsi
  si s1 = "api"
    retourner SRV_API(c, req, seg)
  finsi
  SRV_HTML(c, 404, "<!doctype html><title>404 Not Found</title><h1>Not Found</h1><p>The requested URL was not found on the server.</p>")
retourner vrai

procedure SRV_DIGEST(c, req, seg)
  && /digest-auth/<qop>/<utilisateur>/<mot de passe>[/<algorithme>]
  locale qop = seg[2] ou "auth"
  locale u = seg[3] ou "user", mdp = seg[4] ou "passwd"
  locale algo = seg[5] ou "MD5"
  locale a = WLX_ENTETE(req.entetes, "authorization")
  locale nonce = "4d5e6f70" + MD5("weblexis" + u)
  si a <> nul et commencepar(minuscule(a), "digest ")
    locale d = WLX_DIGEST_DEFI(a)
    locale ha1 = WLX_HACHER(majuscule(algo), u + ":" + "tests@weblexis.exemple" + ":" + mdp)
    locale ha2 = WLX_HACHER(majuscule(algo), req.methode + ":" + (d["uri"] ou ""))
    locale attendu = ""
    si d["qop"] <> nul
      attendu = WLX_HACHER(majuscule(algo), ha1 + ":" + d["nonce"] + ":" + d["nc"] + ":" + d["cnonce"] + ":" + d["qop"] + ":" + ha2)
    sinon
      attendu = WLX_HACHER(majuscule(algo), ha1 + ":" + d["nonce"] + ":" + ha2)
    finsi
    si d["username"] = u et d["response"] = attendu
      SRV_JSON(c, 200, WLX_DICT({["authenticated"] = vrai, ["user"] = u}), {{"Set-Cookie", "fake=fake_value; Path=/"}})
      retourner
    finsi
  finsi
  SRV_ENVOYER(c, 401, {{"WWW-Authenticate", 'Digest realm="tests@weblexis.exemple", nonce="' + nonce + '", qop="' + qop + '", opaque="' + MD5(nonce) + '", algorithm=' + algo + ", stale=FALSE"}, {"Set-Cookie", "stale_after=never; Path=/"}, {"Content-Type", "text/html; charset=utf-8"}}, "")
retourner
