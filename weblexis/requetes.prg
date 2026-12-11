&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : l'API de Requests (get, post…, Session, Request, PreparedRequest, Response)

&& ------------------------------------------------------------------ options et clefs

fonction WLX_NOMS_OPTIONS()
  si WLX.noms_options = nul
    WLX.noms_options = {}
    pour chaque n dans decouper("METHOD URL PARAMS DATA JSON HEADERS COOKIES FILES AUTH TIMEOUT ALLOW_REDIRECTS PROXIES HOOKS STREAM VERIFY CERT", " ")
      WLX.noms_options[n] = vrai
    suivant
  finsi
retourner WLX.noms_options

fonction WLX_EST_OPTIONS_REQ(t)
  && table d'options de requête : toutes ses clefs sont des noms d'options (params, headers…)
  si type(t) <> "table" ou WLX_CLASSE_DE(t) <> nul
    retourner faux
  finsi
  locale noms = WLX_NOMS_OPTIONS()
  locale n = 0
  pour chaque k, v dans t
    si type(k) <> "chaine" ou noms[k] = nul
      retourner faux
    finsi
    n += 1
  suivant
retourner n > 0

fonction WLX_CLES(t, mode)
  && clefs tout en capitales (écrites sans crochets) → minuscules, ou Casse-De-Titre pour les en-têtes
  si t = WLX.none
    retourner t
  finsi
  si type(t) <> "table" ou WLX_CLASSE_DE(t) <> nul ou WLX_EST_LISTE(t)
    si mode = "json" et type(t) = "table" et (WLX_CLASSE_DE(t) = nul ou WLX_EST(t, "list")) et WLX_EST_LISTE(t)
      locale l = WLX_LISTE({})
      pour chaque v dans t
        inserer(l, WLX_CLES(v, mode))
      suivant
      retourner l
    finsi
    retourner t
  finsi
  locale r = WLX_DICT({})
  pour chaque k, v dans t
    locale kk = k
    si type(k) = "chaine" et k = majuscule(k) et k <> minuscule(k)
      si mode = "titre"
        kk = WLX_TITRE_ENTETE(k)
      sinon
        kk = minuscule(k)
      finsi
    finsi
    si mode = "json"
      v = WLX_CLES(v, mode)
    finsi
    ecrirebrut(r, kk, v)
  suivant
retourner r

fonction WLX_TITRE_ENTETE(k)
  && « X-REQUEST-ID » ou « USER_AGENT » → « X-Request-Id », « User-Agent »
  locale parts = decouper(remplacertexte(k, "_", "-"), "-")
  locale r = {}
  pour chaque p dans parts
    inserer(r, majuscule(gauche(p, 1)) + minuscule(souschaine(p, 2)))
  suivant
retourner joindre(r, "-")

&& ------------------------------------------------------------------ Request

fonction REQUEST_(methode, url_, o)
  && requests.Request(method, url, {headers, files, data, json, params, auth, cookies, hooks})
  si type(methode) = "table" et url_ = nul
    o = methode
    methode = WLX_OPT(o, "method", nul)
    url_ = WLX_OPT(o, "url", nul)
  finsi
  locale r = WLX_OBJ("requete", {})
  r._METHOD = methode
  r._URL = url_
  r._HEADERS = WLX_OPT(o, "headers", nul)
  r._FILES = WLX_OPT(o, "files", nul)
  r._DATA = WLX_OPT(o, "data", nul)
  r._JSON = WLX_OPT(o, "json", nul)
  r._PARAMS = WLX_OPT(o, "params", nul)
  r._AUTH = WLX_OPT(o, "auth", nul)
  r._COOKIES = WLX_OPT(o, "cookies", nul)
  r._HOOKS = WLX_OPT(o, "hooks", nul)
retourner r

fonction RQ_PREPARE(r)
retourner PREPARE_REQUETE(r, nul)

fonction RQ_P_METHOD(r)
retourner lirebrut(r, "_METHOD")

fonction RQ_P_URL(r)
retourner lirebrut(r, "_URL")

fonction RQ_P_HEADERS(r)
retourner lirebrut(r, "_HEADERS")

fonction RQ_P_DATA(r)
retourner lirebrut(r, "_DATA")

fonction RQ_P_PARAMS(r)
retourner lirebrut(r, "_PARAMS")

fonction RQ_P_JSON(r)
retourner lirebrut(r, "_JSON")

fonction RQ_REPR(r)
retourner "<Request [" + majuscule(lirebrut(r, "_METHOD") ou "") + "]>"

&& ------------------------------------------------------------------ PreparedRequest

fonction PREPARE_REQUETE(r, sess)
  && Request → PreparedRequest (fusion avec la sess si elle est donnée)
  locale p = WLX_OBJ("prepa", {})
  p._METHOD = majuscule(STR(lirebrut(r, "_METHOD") ou "GET"))
  && en-têtes
  locale h = CASEINSENSITIVEDICT()
  si sess <> nul
    CID_UPDATE(h, lirebrut(sess, "_HEADERS"))
  finsi
  pour chaque e dans WLX_PAIRES(WLX_CLES(lirebrut(r, "_HEADERS"), "titre"))
    si e[2] = nul ou e[2] = WLX.none
      CID_SET(h, e[1], nul)
    sinon
      CID_SET(h, e[1], STR(e[2]))
    finsi
  suivant
  && paramètres et URL
  locale params = {}
  si sess <> nul
    pour chaque e dans WLX_PAIRES(lirebrut(sess, "_PARAMS"))
      inserer(params, e)
    suivant
  finsi
  locale rp = lirebrut(r, "_PARAMS")
  si type(rp) = "chaine"
    p._URL = WLX_URL_AVEC(STR(lirebrut(r, "_URL")), rp)
  sinon
    pour chaque e dans WLX_PAIRES(WLX_CLES(rp, "min"))
      inserer(params, e)
    suivant
    p._URL = WLX_URL_AVEC(STR(lirebrut(r, "_URL") ou ""), WLX_PARAMS_TEXTE(params))
  finsi
  WLX_VALIDER_URL(p._URL)
  && corps
  p._BODY = nul
  locale donnees = lirebrut(r, "_DATA")
  locale fichiers = lirebrut(r, "_FILES")
  locale js = lirebrut(r, "_JSON")
  si fichiers <> nul
    locale mp = WLX_MULTIPART(WLX_CLES(fichiers, "min"), WLX_CLES(donnees, "min"))
    p._BODY = mp.corps
    si non CID_CONTAINS(h, "Content-Type")
      CID_SET(h, "Content-Type", mp.type)
    finsi
  sinonsi donnees <> nul et donnees <> WLX.none
    si type(donnees) = "chaine"
      p._BODY = donnees
    sinon
      p._BODY = URLENCODE(WLX_CLES(donnees, "min"), {doseq = vrai})
      si non CID_CONTAINS(h, "Content-Type")
        CID_SET(h, "Content-Type", "application/x-www-form-urlencoded")
      finsi
    finsi
  sinonsi js <> nul
    p._BODY = DUMPS(WLX_CLES(js, "json"))
    si non CID_CONTAINS(h, "Content-Type")
      CID_SET(h, "Content-Type", "application/json")
    finsi
  finsi
  si p._BODY <> nul
    si non CID_CONTAINS(h, "Transfer-Encoding")
      CID_SET(h, "Content-Length", "" + binaire.longueur(p._BODY))
    finsi
  sinonsi p._METHOD <> "GET" et p._METHOD <> "HEAD" et non CID_CONTAINS(h, "Content-Length")
    CID_SET(h, "Content-Length", "0")
  finsi
  p._HEADERS = h
  && cookies : sess + requête
  locale jar = REQUESTSCOOKIEJAR()
  si sess <> nul
    JAR_UPDATE(jar, lirebrut(sess, "_COOKIES"))
  finsi
  locale rc = lirebrut(r, "_COOKIES")
  si rc <> nul
    si WLX_EST(rc, "jar")
      JAR_UPDATE(jar, rc)
    sinon
      COOKIEJAR_FROM_DICT(WLX_CLES(rc, "min"), jar)
    finsi
  finsi
  p._COOKIES = jar
  locale ch = GET_COOKIE_HEADER(jar, p._URL)
  si ch <> nul et non CID_CONTAINS(h, "Cookie")
    CID_SET(h, "Cookie", ch)
  finsi
  && authentification : requête, sess, ou utilisateur:motdepasse dans l'URL
  locale auth = lirebrut(r, "_AUTH")
  si auth = nul et sess <> nul
    auth = lirebrut(sess, "_AUTH")
  finsi
  si auth = nul
    locale up = URLPARSE(p._URL)
    si PARSE_USERNAME(up) <> nul
      auth = TUPLE(UNQUOTE(PARSE_USERNAME(up)), UNQUOTE(PARSE_PASSWORD(up) ou ""))
    finsi
  finsi
  p._AUTH = auth
  && crochets
  locale hooks = {response = {}}
  si sess <> nul
    WLX_AJOUTER_HOOKS(hooks, lirebrut(sess, "_HOOKS"))
  finsi
  WLX_AJOUTER_HOOKS(hooks, lirebrut(r, "_HOOKS"))
  p._HOOKS = hooks
  si auth <> nul et auth <> WLX.none
    p = WLX_APPLIQUER_AUTH(p, auth)
  finsi
retourner p

procedure WLX_AJOUTER_HOOKS(hooks, h)
  si h = nul
    retourner
  finsi
  pour chaque e dans WLX_PAIRES(h)
    si minuscule(e[1]) = "response"
      si type(e[2]) = "procedure"
        inserer(hooks.response, e[2])
      sinon
        pour chaque f dans e[2]
          inserer(hooks.response, f)
        suivant
      finsi
    finsi
  suivant
retourner

fonction WLX_PARAMS_TEXTE(params)
  locale l = {}
  pour chaque e dans params
    locale v = e[2]
    si v <> nul et v <> WLX.none
      si type(v) = "table" et (WLX_CLASSE_DE(v) = nul ou WLX_EST(v, "list") ou WLX_EST(v, "tuple"))
        pour chaque x dans v
          inserer(l, QUOTE_PLUS(STR(e[1])) + "=" + QUOTE_PLUS(WLX_VAL_URL(x)))
        suivant
      sinon
        inserer(l, QUOTE_PLUS(STR(e[1])) + "=" + QUOTE_PLUS(WLX_VAL_URL(v)))
      finsi
    finsi
  suivant
retourner joindre(l, "&")

fonction WLX_URL_AVEC(url_, requete_texte)
  && ajoute des paramètres à la query existante (avant le fragment)
  url_ = rogner(url_)
  si requete_texte = nul ou requete_texte = ""
    retourner REQUOTE_URI(url_)
  finsi
  locale frag = ""
  locale p = position("#", url_)
  si p > 0
    frag = souschaine(url_, p)
    url_ = gauche(url_, p - 1)
  finsi
  si contient(url_, "?")
    si finitpar(url_, "?") ou finitpar(url_, "&")
      url_ = url_ + requete_texte
    sinon
      url_ = url_ + "&" + requete_texte
    finsi
  sinon
    locale u = URL_DECOMPOSER(url_)
    si u.path = "" et u.netloc <> ""
      url_ = url_ + "/"
    finsi
    url_ = url_ + "?" + requete_texte
  finsi
retourner REQUOTE_URI(url_ + frag)

procedure WLX_VALIDER_URL(url_)
  locale u = URL_DECOMPOSER(url_)
  si url_ = ""
    erreur WLX_EXCEPTION("MissingSchema", "Invalid URL '': No scheme supplied. Perhaps you meant https://?")
  finsi
  si u.scheme = ""
    erreur WLX_EXCEPTION("MissingSchema", "Invalid URL " + REPR(url_) + ": No scheme supplied. Perhaps you meant https://" + url_ + "?")
  finsi
  si (u.scheme = "http" ou u.scheme = "https") et u.netloc = ""
    erreur WLX_EXCEPTION("InvalidURL", "Invalid URL " + REPR(url_) + ": No host supplied")
  finsi
retourner

fonction WLX_MULTIPART(fichiers, donnees)
  && multipart/form-data : champs (data) puis fichiers ; un fichier : contenu, ou {nom, contenu, type, en-têtes}
  locale borne = WLX_ALEA_HEX(32)
  locale l = {}
  locale crlf = car(13) + car(10)
  si donnees <> nul et type(donnees) <> "chaine"
    pour chaque e dans WLX_PAIRES(donnees)
      locale vs = e[2]
      si type(vs) <> "table"
        vs = {vs}
      finsi
      pour chaque v dans vs
        inserer(l, "--" + borne + crlf + 'Content-Disposition: form-data; name="' + STR(e[1]) + '"' + crlf + crlf + WLX_VAL_URL(v) + crlf)
      suivant
    suivant
  finsi
  pour chaque e dans WLX_PAIRES(fichiers)
    locale v = e[2]
    locale nomf = STR(e[1]), contenu = v, ctype = nul, extra = nul
    si WLX_EST(v, "fichier")
      nomf = lirebrut(v, "_NOM")
      contenu = lirebrut(v, "_DONNEES")
    sinonsi type(v) = "table"
      nomf = v[1]
      contenu = v[2]
      ctype = v[3]
      extra = v[4]
    finsi
    si WLX_EST(contenu, "fichier")
      contenu = lirebrut(contenu, "_DONNEES")
    finsi
    locale entete = "--" + borne + crlf + 'Content-Disposition: form-data; name="' + STR(e[1]) + '"'
    si nomf <> nul et nomf <> WLX.none
      entete = entete + '; filename="' + STR(nomf) + '"'
    finsi
    entete = entete + crlf
    si ctype <> nul
      entete = entete + "Content-Type: " + ctype + crlf
    finsi
    pour chaque x dans WLX_PAIRES(extra)
      entete = entete + x[1] + ": " + x[2] + crlf
    suivant
    inserer(l, entete + crlf + STR(contenu ou "") + crlf)
  suivant
  inserer(l, "--" + borne + "--" + crlf)
retourner {corps = joindre(l, ""), type = "multipart/form-data; boundary=" + borne}

fonction OPEN(chemin, mode)
  && open(chemin, "rb") : fichier à envoyer dans files = {…}
  locale d = fichier.lireoctets(chemin)
retourner WLX_OBJ("fichier", {_DONNEES = d, _NOM = fichier.nom(chemin)})

fonction PR_P_METHOD(p)
retourner lirebrut(p, "_METHOD")

fonction PR_P_URL(p)
retourner lirebrut(p, "_URL")

fonction PR_P_HEADERS(p)
retourner lirebrut(p, "_HEADERS")

fonction PR_P_BODY(p)
  locale b = lirebrut(p, "_BODY")
  si b = nul
    retourner WLX.none
  finsi
retourner b

fonction PR_P_HOOKS(p)
retourner lirebrut(p, "_HOOKS")

fonction PR_P_PATH_URL(p)
retourner WLX_CIBLE(lirebrut(p, "_URL"), vrai).chemin

procedure PR_S_URL(p, v)
  ecrirebrut(p, "_URL", v)
retourner

procedure PR_S_BODY(p, v)
  ecrirebrut(p, "_BODY", v)
  CID_SET(lirebrut(p, "_HEADERS"), "Content-Length", "" + binaire.longueur(v ou ""))
retourner

procedure PR_S_METHOD(p, v)
  ecrirebrut(p, "_METHOD", majuscule(v))
retourner

fonction PR_COPY(p)
  locale c = WLX_OBJ("prepa", {})
  pour chaque k, v dans p
    ecrirebrut(c, k, v)
  suivant
  c._HEADERS = CID_COPY(lirebrut(p, "_HEADERS"))
  c._COOKIES = JAR_COPY(lirebrut(p, "_COOKIES") ou REQUESTSCOOKIEJAR())
retourner c

fonction PR_REPR(p)
retourner "<PreparedRequest [" + lirebrut(p, "_METHOD") + "]>"

&& ------------------------------------------------------------------ authentification

fonction HTTPBASICAUTH(utilisateur, motdepasse)
retourner WLX_OBJ("auth", {_TYPE = "basic", USERNAME = utilisateur, PASSWORD = motdepasse})

fonction HTTPPROXYAUTH(utilisateur, motdepasse)
retourner WLX_OBJ("auth", {_TYPE = "proxy", USERNAME = utilisateur, PASSWORD = motdepasse})

fonction HTTPDIGESTAUTH(utilisateur, motdepasse)
retourner WLX_OBJ("auth", {_TYPE = "digest", USERNAME = utilisateur, PASSWORD = motdepasse, _NC = 0})

fonction _BASIC_AUTH_STR(utilisateur, motdepasse)
retourner "Basic " + B64ENCODE(STR(utilisateur) + ":" + STR(motdepasse))

fonction AUTH_REPR(a)
retourner "<HTTP" + sisinon(lirebrut(a, "_TYPE") = "digest", "Digest", sisinon(lirebrut(a, "_TYPE") = "proxy", "Proxy", "Basic")) + "Auth>"

fonction WLX_APPLIQUER_AUTH(p, auth)
  && tuple (utilisateur, mot de passe), objet HTTP…Auth ou procédure F(prep) → prep
  si type(auth) = "procedure"
    locale r = appeler(auth, p)
    retourner r ou p
  finsi
  si WLX_EST(auth, "tuple") ou (WLX_CLASSE_DE(auth) = nul et type(auth) = "table")
    CID_SET(lirebrut(p, "_HEADERS"), "Authorization", _BASIC_AUTH_STR(auth[1], auth[2]))
    retourner p
  finsi
  si WLX_EST(auth, "auth")
    locale t = lirebrut(auth, "_TYPE")
    si t = "basic"
      CID_SET(lirebrut(p, "_HEADERS"), "Authorization", _BASIC_AUTH_STR(lirebrut(auth, "USERNAME"), lirebrut(auth, "PASSWORD")))
    sinonsi t = "proxy"
      CID_SET(lirebrut(p, "_HEADERS"), "Proxy-Authorization", _BASIC_AUTH_STR(lirebrut(auth, "USERNAME"), lirebrut(auth, "PASSWORD")))
    sinonsi t = "digest"
      && en-tête calculé d'avance si un défi a déjà été reçu
      si lirebrut(auth, "_DEFI") <> nul
        CID_SET(lirebrut(p, "_HEADERS"), "Authorization", WLX_DIGEST_ENTETE(auth, lirebrut(p, "_METHOD"), lirebrut(p, "_URL")))
      finsi
    finsi
    retourner p
  finsi
  locale appel = WLX_OPT(auth, "__call", nul)
retourner p

fonction WLX_DIGEST_DEFI(texte_)
  && « Digest realm="x", nonce="y", qop="auth" » → table
  locale r = {}
  locale s = rogner(texte_)
  si commencepar(minuscule(s), "digest ")
    s = souschaine(s, 8)
  finsi
  locale cs = caracteres(s)
  locale i = 1
  tantque i <= #cs
    tantque i <= #cs et (cs[i] = " " ou cs[i] = ",")
      i += 1
    fintantque
    locale nom = ""
    tantque i <= #cs et cs[i] <> "="
      nom = nom + cs[i]
      i += 1
    fintantque
    i += 1
    locale v = ""
    si cs[i] = '"'
      i += 1
      tantque i <= #cs et cs[i] <> '"'
        v = v + cs[i]
        i += 1
      fintantque
      i += 1
    sinon
      tantque i <= #cs et cs[i] <> ","
        v = v + cs[i]
        i += 1
      fintantque
    finsi
    si nom <> ""
      r[minuscule(rogner(nom))] = rogner(v)
    finsi
  fintantque
retourner r

fonction WLX_DIGEST_ENTETE(auth, methode, url_)
  && RFC 7616 : MD5 / SHA-256, qop=auth
  locale d = lirebrut(auth, "_DEFI")
  locale algo = majuscule(d["algorithm"] ou "MD5")
  locale cible = WLX_CIBLE(url_, vrai)
  locale uri = cible.chemin
  locale ha1 = WLX_HACHER(algo, lirebrut(auth, "USERNAME") + ":" + d["realm"] + ":" + lirebrut(auth, "PASSWORD"))
  locale nc = lirebrut(auth, "_NC") + 1
  ecrirebrut(auth, "_NC", nc)
  locale ncv = minuscule(WLX_HEX(nc, 8))
  locale cnonce = gauche(SHA256(chaine(nc) + d["nonce"] + horodatage() + aleatoire()), 16)
  si algo = "MD5-SESS" ou algo = "SHA-256-SESS"
    ha1 = WLX_HACHER(algo, ha1 + ":" + d["nonce"] + ":" + cnonce)
  finsi
  locale ha2 = WLX_HACHER(algo, methode + ":" + uri)
  locale qop = d["qop"]
  locale rep = ""
  si qop = nul
    rep = WLX_HACHER(algo, ha1 + ":" + d["nonce"] + ":" + ha2)
  sinon
    rep = WLX_HACHER(algo, ha1 + ":" + d["nonce"] + ":" + ncv + ":" + cnonce + ":auth:" + ha2)
  finsi
  locale h = 'Digest username="' + lirebrut(auth, "USERNAME") + '", realm="' + d["realm"] + '", nonce="' + d["nonce"] + '", uri="' + uri + '", response="' + rep + '"'
  si d["opaque"] <> nul
    h = h + ', opaque="' + d["opaque"] + '"'
  finsi
  si d["algorithm"] <> nul
    h = h + ', algorithm="' + d["algorithm"] + '"'
  finsi
  si qop <> nul
    h = h + ', qop="auth", nc=' + ncv + ', cnonce="' + cnonce + '"'
  finsi
retourner h

fonction WLX_HACHER(algo, s)
  si commencepar(algo, "SHA-256")
    retourner SHA256(s)
  finsi
retourner MD5(s)

&& ------------------------------------------------------------------ Retry et adaptateurs

fonction RETRY(total, o)
  && urllib3.util.Retry(total, {backoff_factor, status_forcelist, allowed_methods, raise_on_status, respect_retry_after_header})
  si type(total) = "table" et o = nul
    o = total
    total = WLX_OPT(o, "total", 10)
  finsi
  locale r = WLX_OBJ("retry", {})
  r.total = sisinon(total = nul, 10, total)
  r.connect = WLX_OPT(o, "connect", nul)
  r.read = WLX_OPT(o, "read", nul)
  r.status = WLX_OPT(o, "status", nul)
  r.backoff_factor = WLX_OPT(o, "backoff_factor", 0)
  r.backoff_max = WLX_OPT(o, "backoff_max", 120)
  r.status_forcelist = WLX_OPT(o, "status_forcelist", {})
  r.allowed_methods = WLX_OPT(o, "allowed_methods", {"DELETE", "GET", "HEAD", "OPTIONS", "PUT", "TRACE"})
  r.raise_on_status = WLX_OPT(o, "raise_on_status", vrai)
  r.respect_retry_after_header = WLX_OPT(o, "respect_retry_after_header", vrai)
retourner r

fonction RETRY_REPR(r)
retourner "Retry(total=" + REPR(lirebrut(r, "TOTAL")) + ", connect=" + REPR(lirebrut(r, "CONNECT")) + ", read=" + REPR(lirebrut(r, "READ")) + ", redirect=None, status=" + REPR(lirebrut(r, "STATUS")) + ")"

fonction HTTPADAPTER(o)
  && HTTPAdapter({max_retries = n | Retry(...), pool_connections, pool_maxsize})
  locale mr = WLX_OPT(o, "max_retries", 0)
  si type(mr) = "nombre"
    mr = RETRY(mr, {read = faux})
  finsi
retourner WLX_OBJ("adaptateur", {_RETRY = mr, _POOL = {}})

fonction AD_P_MAX_RETRIES(a)
retourner lirebrut(a, "_RETRY")

fonction AD_REPR(a)
retourner "<requests.adapters.HTTPAdapter>"

procedure AD_CLOSE(a)
  WLX_POOL_FERMER(lirebrut(a, "_POOL"))
  ecrirebrut(a, "_POOL", {})
retourner

fonction AD_SEND(a, prep, reglages)
  && envoie avec les nouvelles tentatives prévues par Retry
  reglages = reglages ou {}
  locale rt = lirebrut(a, "_RETRY")
  locale methode = lirebrut(prep, "_METHOD")
  locale essai = 0
  tantque vrai
    locale brut = nul
    locale echec = nul
    essayer
      brut = WLX_ENVOYER_HTTP(lirebrut(a, "_POOL"), prep, reglages)
    capturer e
      echec = e
    finessayer
    si echec <> nul
      locale lecture = ISINSTANCE(echec, "ReadTimeout")
      locale autorise = rt.total > essai et (non lecture ou (rt.read <> faux et contient(rt.allowed_methods, methode)))
      si rt.connect <> nul et non lecture et essai >= rt.connect
        autorise = faux
      finsi
      si non autorise ou ISINSTANCE(echec, "SSLError") ou ISINSTANCE(echec, "InvalidSchema") ou ISINSTANCE(echec, "MissingSchema") ou ISINSTANCE(echec, "InvalidURL") ou ISINSTANCE(echec, "ProxyError")
        erreur echec
      finsi
      essai += 1
      WLX_ATTENDRE_BACKOFF(rt, essai, nul)
      boucler
    finsi
    locale rep = WLX_REPONSE(brut, prep, a)
    si contient(rt.status_forcelist, brut.statut) et contient(rt.allowed_methods, methode)
      si rt.total > essai et (rt.status = nul ou rt.status > essai)
        essai += 1
        locale ra = nul
        si rt.respect_retry_after_header
          ra = nombre(CID_GET(lirebrut(rep, "_HEADERS"), "Retry-After") ou "")
        finsi
        RESP_CLOSE(rep)
        WLX_ATTENDRE_BACKOFF(rt, essai, ra)
        boucler
      finsi
      si rt.raise_on_status et essai > 0
        locale cible = WLX_CIBLE(lirebrut(prep, "_URL"), vrai)
        erreur WLX_EXCEPTION("RetryError", WLX_POOL_NOM(cible) + ": Max retries exceeded with url: " + cible.chemin + " (Caused by ResponseError('too many " + brut.statut + " error responses'))", rep, prep)
      finsi
    finsi
    retourner rep
  fintantque
retourner nul

procedure WLX_ATTENDRE_BACKOFF(rt, essai, retry_after)
  locale d = 0
  si retry_after <> nul
    d = retry_after
  sinonsi essai > 1
    d = min(rt.backoff_factor * (2 ^ (essai - 1)), rt.backoff_max)
  finsi
  si d > 0
    systeme.attendre(d)
  finsi
retourner

&& ------------------------------------------------------------------ Response

fonction WLX_REPONSE(brut, prep, adaptateur)
  locale r = WLX_OBJ("reponse", {})
  r._STATUS = brut.statut
  r._REASON = brut.raison
  r._VERSION = brut.version
  r._RAW_HEADERS = brut.entetes
  locale h = CASEINSENSITIVEDICT()
  pour chaque e dans brut.entetes
    locale ex = CID_GET(h, e[1])
    si ex <> nul
      CID_SET(h, e[1], ex + ", " + e[2])
    sinon
      CID_SET(h, e[1], e[2])
    finsi
  suivant
  r._HEADERS = h
  r._URL = lirebrut(prep, "_URL")
  r._REQUEST = prep
  r._HISTORY = WLX_LISTE({})
  r._CONNECTION = adaptateur
  r._ENCODING = GET_ENCODING_FROM_HEADERS(h)
  r._FLUX = brut.flux
  si brut.flux = nul
    r._CONTENT = WLX_DECOMPRESSER(brut.corps ou "", CID_GET(h, "Content-Encoding"))
  finsi
  locale jar = REQUESTSCOOKIEJAR()
  EXTRACT_COOKIES_TO_JAR(jar, lirebrut(prep, "_URL"), brut.entetes)
  r._COOKIES = jar
  r._ELAPSED = TIMEDELTA(0)
retourner r

fonction GET_ENCODING_FROM_HEADERS(h)
  && charset de Content-Type ; text/* sans charset : ISO-8859-1 ; JSON : utf-8
  locale ct = CID_GET(h, "Content-Type")
  si ct = nul
    retourner nul
  finsi
  locale prm = WLX_PARAMETRES_ENTETE(ct)
  si prm.params["charset"] <> nul
    retourner STRIP(prm.params["charset"], "'" + '"' + " ")
  finsi
  si contient(prm.val_, "text")
    retourner "ISO-8859-1"
  finsi
  si contient(prm.val_, "application/json")
    retourner "utf-8"
  finsi
retourner nul

fonction WLX_PARAMETRES_ENTETE(v)
  && « text/html; charset=utf-8 » → {val_ = "text/html", params = {charset = "utf-8"}}
  locale morceaux = decouper(v, ";")
  locale r = {val_ = minuscule(rogner(morceaux[1] ou "")), params = {}}
  pour i = 2 a #morceaux
    locale m = rogner(morceaux[i])
    locale p = position("=", m)
    si p > 0
      r.params[minuscule(rogner(gauche(m, p - 1)))] = STRIP(souschaine(m, p + 1), '"' + " ")
    sinonsi m <> ""
      r.params[minuscule(m)] = vrai
    finsi
  suivant
retourner r

fonction RESP_P_STATUS_CODE(r)
retourner lirebrut(r, "_STATUS")

fonction RESP_P_REASON(r)
retourner lirebrut(r, "_REASON")

fonction RESP_P_HEADERS(r)
retourner lirebrut(r, "_HEADERS")

fonction RESP_P_URL(r)
retourner lirebrut(r, "_URL")

fonction RESP_P_HISTORY(r)
retourner lirebrut(r, "_HISTORY")

fonction RESP_P_REQUEST(r)
retourner lirebrut(r, "_REQUEST")

fonction RESP_P_COOKIES(r)
retourner lirebrut(r, "_COOKIES")

fonction RESP_P_ELAPSED(r)
retourner lirebrut(r, "_ELAPSED")

fonction RESP_P_CONNECTION(r)
retourner lirebrut(r, "_CONNECTION")

fonction RESP_P_ENCODING(r)
  locale e = lirebrut(r, "_ENCODING")
  si e = nul
    retourner WLX.none
  finsi
retourner e

procedure RESP_S_ENCODING(r, v)
  ecrirebrut(r, "_ENCODING", v)
retourner

fonction RESP_P_OK(r)
retourner lirebrut(r, "_STATUS") < 400

fonction RESP_P_IS_REDIRECT(r)
  locale s = lirebrut(r, "_STATUS")
retourner CID_CONTAINS(lirebrut(r, "_HEADERS"), "Location") et (s = 301 ou s = 302 ou s = 303 ou s = 307 ou s = 308)

fonction RESP_P_IS_PERMANENT_REDIRECT(r)
  locale s = lirebrut(r, "_STATUS")
retourner CID_CONTAINS(lirebrut(r, "_HEADERS"), "Location") et (s = 301 ou s = 308)

fonction RESP_P_NEXT(r)
retourner lirebrut(r, "_NEXT") ou WLX.none

fonction RESP_P_CONTENT(r)
  && le corps (octets), lu entièrement si la réponse est en flux
  locale c = lirebrut(r, "_CONTENT")
  si c = nul
    locale fl = lirebrut(r, "_FLUX")
    si lirebrut(r, "_CONSOMME")
      erreur WLX_EXCEPTION("StreamConsumedError", "The content for this response was already consumed")
    finsi
    c = WLX_DECOMPRESSER(WLX_FLUX_TOUT(fl), CID_GET(lirebrut(r, "_HEADERS"), "Content-Encoding"))
    ecrirebrut(r, "_CONTENT", c)
  finsi
retourner c

fonction RESP_P_APPARENT_ENCODING(r)
retourner WLX_DETECTER_ENCODAGE(RESP_P_CONTENT(r))

fonction WLX_DETECTER_ENCODAGE(c)
  && à la manière de chardet : ascii, utf-8 ou Windows-1252
  locale ascii = vrai
  pour chaque b dans binaire.octets(c)
    si b > 127
      ascii = faux
      sortir
    finsi
  suivant
  si ascii
    retourner "ascii"
  finsi
  si WLX_EST_UTF8(c)
    retourner "utf-8"
  finsi
retourner "Windows-1252"

fonction RESP_P_TEXT(r)
  locale enc = lirebrut(r, "_ENCODING")
  locale c = RESP_P_CONTENT(r)
  si c = ""
    retourner ""
  finsi
  si enc = nul
    enc = WLX_DETECTER_ENCODAGE(c)
  finsi
  locale t = WLX_DECODER(c, enc)
  && marque d'ordre des octets UTF-8
  si commencepar(t, car(65279))
    t = souschaine(t, 2)
  finsi
retourner t

fonction RESP_JSON(r)
  && r:json() → dictionnaire / liste ; JSONDecodeError si le corps n'est pas du JSON
  locale t = RESP_P_TEXT(r)
  locale v = nul
  essayer
    v = LOADS(t)
  capturer e
    si WLX_EST(e, "exception")
      ecrirebrut(e, "_RESPONSE", r)
    finsi
    erreur e
  finessayer
retourner v

fonction RESP_RAISE_FOR_STATUS(r)
  && HTTPError pour les statuts 4xx et 5xx
  locale s = lirebrut(r, "_STATUS")
  locale raison = lirebrut(r, "_REASON") ou ""
  locale msg = nul
  si s >= 400 et s < 500
    msg = s + " Client Error: " + raison + " for url: " + lirebrut(r, "_URL")
  sinonsi s >= 500 et s < 600
    msg = s + " Server Error: " + raison + " for url: " + lirebrut(r, "_URL")
  finsi
  si msg <> nul
    erreur WLX_EXCEPTION("HTTPError", msg, r, lirebrut(r, "_REQUEST"))
  finsi
retourner nul

fonction RESP_ITER_CONTENT(r, taille_bloc, decode_unicode)
  && liste des morceaux du corps (taille_bloc octets ; tout d'un bloc si taille_bloc = nul et pas de flux)
  si type(taille_bloc) = "table"
    decode_unicode = WLX_OPT(taille_bloc, "decode_unicode", faux)
    taille_bloc = WLX_OPT(taille_bloc, "chunk_size", 1)
  finsi
  taille_bloc = taille_bloc ou 1
  locale r_ = WLX_LISTE({})
  locale c = lirebrut(r, "_CONTENT")
  locale fl = lirebrut(r, "_FLUX")
  locale enc = CID_GET(lirebrut(r, "_HEADERS"), "Content-Encoding")
  si c = nul et fl <> nul et (enc = nul ou enc = "identity")
    && lecture progressive sur la socket
    si lirebrut(r, "_CONSOMME")
      erreur WLX_EXCEPTION("StreamConsumedError", "The content for this response was already consumed")
    finsi
    ecrirebrut(r, "_CONSOMME", vrai)
    locale tampon = ""
    tantque non fl.fini
      locale m = WLX_FLUX_LIRE(fl, taille_bloc - binaire.longueur(tampon))
      si m = nul
        sortir
      finsi
      tampon = tampon + m
      si binaire.longueur(tampon) >= taille_bloc
        inserer(r_, tampon)
        tampon = ""
      finsi
    fintantque
    si tampon <> ""
      inserer(r_, tampon)
    finsi
    WLX_FLUX_LIBERER(fl)
  sinon
    c = RESP_P_CONTENT(r)
    locale n = binaire.longueur(c)
    locale i = 1
    tantque i <= n
      inserer(r_, binaire.extraire(c, i, taille_bloc))
      i += taille_bloc
    fintantque
  finsi
  si decode_unicode
    && découpe des textes sans casser les caractères UTF-8
    locale texte_ = WLX_DECODER(joindre(r_, ""), lirebrut(r, "_ENCODING") ou "utf-8")
    locale l = WLX_LISTE({})
    locale cs = caracteres(texte_)
    locale morceau = {}
    pour chaque ch dans cs
      inserer(morceau, ch)
      si #morceau >= taille_bloc
        inserer(l, joindre(morceau, ""))
        morceau = {}
      finsi
    suivant
    si #morceau > 0
      inserer(l, joindre(morceau, ""))
    finsi
    retourner l
  finsi
retourner r_

fonction RESP_ITER_LINES(r, taille_bloc, decode_unicode, delimiteur)
  && lignes du corps (fins de ligne \n, \r\n ou \r ; ou un délimiteur donné)
  si type(taille_bloc) = "table"
    decode_unicode = WLX_OPT(taille_bloc, "decode_unicode", faux)
    delimiteur = WLX_OPT(taille_bloc, "delimiter", nul)
    taille_bloc = WLX_OPT(taille_bloc, "chunk_size", 512)
  finsi
  locale tout_ = joindre(RESP_ITER_CONTENT(r, taille_bloc ou 512), "")
  si decode_unicode
    tout_ = WLX_DECODER(tout_, lirebrut(r, "_ENCODING") ou "utf-8")
  finsi
  locale l = WLX_LISTE({})
  si delimiteur <> nul
    pour chaque x dans decouper(tout_, delimiteur)
      inserer(l, x)
    suivant
    retourner l
  finsi
  tout_ = remplacertexte(remplacertexte(tout_, car(13) + car(10), car(10)), car(13), car(10))
  locale parts = decouper(tout_, car(10))
  si #parts > 0 et parts[#parts] = ""
    retirer(parts)
  finsi
  pour chaque x dans parts
    inserer(l, x)
  suivant
retourner l

fonction RESP_P_LINKS(r)
  && en-tête Link analysé : {rel → {url, rel, …}}
  locale lk = CID_GET(lirebrut(r, "_HEADERS"), "Link")
  locale d = WLX_DICT({})
  si lk = nul
    retourner d
  finsi
  pour chaque l dans PARSE_HEADER_LINKS(lk)
    locale cle_ = l["rel"] ou l["url"]
    d[cle_] = l
  suivant
retourner d

fonction PARSE_HEADER_LINKS(val_)
  && '<https://x?page=2>; rel="next", <…>; rel="last"' → liste de dictionnaires
  locale r = WLX_LISTE({})
  locale cour = ""
  locale dans_url = faux
  locale morceaux = {}
  pour chaque c dans caracteres(val_)
    si c = "<"
      dans_url = vrai
    sinonsi c = ">"
      dans_url = faux
    finsi
    si c = "," et non dans_url
      inserer(morceaux, cour)
      cour = ""
    sinon
      cour = cour + c
    finsi
  suivant
  inserer(morceaux, cour)
  pour chaque m dans morceaux
    locale parts = decouper(m, ";")
    locale u = STRIP(parts[1], "<> '" + '"')
    si u <> ""
      locale lien = WLX_DICT({})
      lien["url"] = u
      pour i = 2 a #parts
        locale p = position("=", parts[i])
        si p > 0
          lien[STRIP(gauche(parts[i], p - 1), " '" + '"')] = STRIP(souschaine(parts[i], p + 1), " '" + '"')
        finsi
      suivant
      inserer(r, lien)
    finsi
  suivant
retourner r

fonction RESP_P_RAW(r)
  && corps brut en flux (stream = vrai) : r.raw:read(n)
  locale fl = lirebrut(r, "_FLUX")
  locale f = lirebrut(r, "_RAWOBJ")
  si f = nul
    f = WLX_OBJ("flux", {_FL = fl, _REP = r})
    ecrirebrut(r, "_RAWOBJ", f)
  finsi
retourner f

fonction FLUX_READ(f, n)
  && lit n octets bruts (sans décompression) ; tout si n est absent
  locale fl = lirebrut(f, "_FL")
  si fl = nul
    locale r = lirebrut(f, "_REP")
    locale c = lirebrut(r, "_CONTENT") ou ""
    locale pos_ = lirebrut(f, "_POS") ou 1
    locale morceau = binaire.extraire(c, pos_, n ou binaire.longueur(c))
    ecrirebrut(f, "_POS", pos_ + binaire.longueur(morceau))
    retourner morceau
  finsi
  ecrirebrut(lirebrut(f, "_REP"), "_CONSOMME", vrai)
  si n = nul
    retourner WLX_FLUX_TOUT(fl)
  finsi
  locale l = {}
  locale lu = 0
  tantque lu < n et non fl.fini
    locale m = WLX_FLUX_LIRE(fl, n - lu)
    si m = nul
      sortir
    finsi
    inserer(l, m)
    lu += binaire.longueur(m)
  fintantque
  si fl.fini
    WLX_FLUX_LIBERER(fl)
  finsi
retourner joindre(l, "")

fonction FLUX_P_CLOSED(f)
  locale fl = lirebrut(f, "_FL")
retourner fl = nul ou fl.fini

procedure RESP_CLOSE(r)
  locale fl = lirebrut(r, "_FLUX")
  si fl <> nul et non fl.fini
    WLX_FERMER(fl.conn)
    fl.conn = nul
    fl.fini = vrai
  finsi
retourner

fonction RESP_REPR(r)
retourner "<Response [" + lirebrut(r, "_STATUS") + "]>"

&& ------------------------------------------------------------------ timedelta (r.elapsed)

fonction TIMEDELTA(secondes)
retourner WLX_OBJ("temps", {_S = secondes ou 0})

fonction TD_TOTAL_SECONDS(t)
retourner lirebrut(t, "_S")

fonction TD_P_SECONDS(t)
retourner entier(lirebrut(t, "_S"))

fonction TD_P_MICROSECONDS(t)
  locale s = lirebrut(t, "_S")
retourner arrondi((s - entier(s)) * 1000000)

fonction TD_P_DAYS(t)
retourner entier(lirebrut(t, "_S") / 86400)

fonction TD_REPR(t)
  locale s = TD_P_SECONDS(t), us = TD_P_MICROSECONDS(t)
  locale l = {}
  si s > 0
    inserer(l, "seconds=" + s)
  finsi
  si us > 0
    inserer(l, "microseconds=" + us)
  finsi
retourner "datetime.timedelta(" + joindre(l, ", ") + ")"

fonction TD_STR(t)
  locale s = TD_P_SECONDS(t), us = TD_P_MICROSECONDS(t)
  locale r = entier(s / 3600) + ":" + WLX_ZERO(entier(s / 60) % 60) + ":" + WLX_ZERO(s % 60)
  si us > 0
    r = r + "." + droite("000000" + us, 6)
  finsi
retourner r

&& ------------------------------------------------------------------ Session

fonction SESSION_()
  && requests.Session() : en-têtes, cookies, auth et connexions partagés
  locale s = WLX_OBJ("session", {})
  s._HEADERS = DEFAULT_HEADERS()
  s._COOKIES = REQUESTSCOOKIEJAR()
  s._AUTH = nul
  s._PARAMS = WLX_DICT({})
  s._PROXIES = WLX_DICT({})
  s._HOOKS = {response = {}}
  s._VERIFY = vrai
  s._CERT = nul
  s._STREAM = faux
  s._TRUST_ENV = vrai
  s._MAX_REDIRECTS = 30
  s._ADAPTERS = {}
  SESS_MOUNT(s, "https://", HTTPADAPTER())
  SESS_MOUNT(s, "http://", HTTPADAPTER())
retourner s

fonction DEFAULT_HEADERS()
  locale h = CASEINSENSITIVEDICT()
  CID_SET(h, "User-Agent", DEFAULT_USER_AGENT())
  CID_SET(h, "Accept-Encoding", "gzip, deflate")
  CID_SET(h, "Accept", "*/*")
  CID_SET(h, "Connection", "keep-alive")
retourner h

fonction DEFAULT_USER_AGENT()
retourner "python-requests/2.32.3 (weblexis " + WEBLEXIS_VERSION + ")"

fonction SESS_MOUNT(s, prefixe, adaptateur)
  && les préfixes les plus longs sont essayés d'abord
  locale l = lirebrut(s, "_ADAPTERS")
  pour i = 1 a #l
    si l[i][1] = prefixe
      l[i][2] = adaptateur
      retourner nul
    finsi
  suivant
  inserer(l, {prefixe, adaptateur})
  trier(l, @WLX_PREFIXE_AVANT)
retourner nul

fonction WLX_PREFIXE_AVANT(a, b)
retourner #a[1] > #b[1]

fonction SESS_GET_ADAPTER(s, url_)
  pour chaque p dans lirebrut(s, "_ADAPTERS")
    si commencepar(minuscule(url_), minuscule(p[1]))
      retourner p[2]
    finsi
  suivant
  erreur WLX_EXCEPTION("InvalidSchema", "No connection adapters were found for " + REPR(url_))
retourner nul

fonction SESS_P_ADAPTERS(s)
  locale d = WLX_DICT({})
  pour chaque p dans lirebrut(s, "_ADAPTERS")
    d[p[1]] = p[2]
  suivant
retourner d

procedure SESS_CLOSE(s)
  pour chaque p dans lirebrut(s, "_ADAPTERS")
    si WLX_EST(p[2], "adaptateur")
      AD_CLOSE(p[2])
    finsi
  suivant
retourner

fonction SESS_PREPARE_REQUEST(s, r)
retourner PREPARE_REQUETE(r, s)

fonction SESS_REQUEST(s, methode, url_, o)
  && session:request(méthode, url, {params, data, json, headers, cookies, files, auth, timeout, allow_redirects, proxies, hooks, stream, verify, cert})
  locale req = REQUEST_(methode, url_, o)
  locale prep = PREPARE_REQUETE(req, s)
  locale proxies = WLX_DICT({})
  pour chaque e dans WLX_PAIRES(lirebrut(s, "_PROXIES"))
    proxies[e[1]] = e[2]
  suivant
  pour chaque e dans WLX_PAIRES(WLX_CLES(WLX_OPT(o, "proxies", nul), "min"))
    proxies[e[1]] = e[2]
  suivant
  locale reglages = {}
  reglages.timeout = WLX_OPT(o, "timeout", nul)
  reglages.allow_redirects = WLX_OPT(o, "allow_redirects", vrai)
  reglages.proxies = proxies
  reglages.stream = WLX_OPT(o, "stream", lirebrut(s, "_STREAM"))
  reglages.verify = WLX_OPT(o, "verify", lirebrut(s, "_VERIFY"))
  reglages.cert = WLX_OPT(o, "cert", lirebrut(s, "_CERT"))
retourner SESS_SEND(s, prep, reglages)

fonction SESS_SEND(s, prep, reglages)
  && envoie une PreparedRequest (redirections, cookies, crochets, Digest)
  reglages = reglages ou {}
  si WLX_EST_OPTIONS(reglages) et reglages.allow_redirects = nul
    reglages.allow_redirects = vrai
  finsi
  locale r = WLX_SEND_UN(s, prep, reglages)
  && authentification Digest : 401 + défi → nouvel envoi
  locale auth = lirebrut(prep, "_AUTH")
  si WLX_EST(auth, "auth") et lirebrut(auth, "_TYPE") = "digest" et lirebrut(r, "_STATUS") = 401
    locale defi = CID_GET(lirebrut(r, "_HEADERS"), "WWW-Authenticate")
    si defi <> nul et commencepar(minuscule(defi), "digest") et lirebrut(auth, "_ESSAI") <> vrai
      ecrirebrut(auth, "_DEFI", WLX_DIGEST_DEFI(defi))
      ecrirebrut(auth, "_NC", 0)
      RESP_P_CONTENT(r)
      locale p2 = PR_COPY(prep)
      EXTRACT_COOKIES_TO_JAR(lirebrut(p2, "_COOKIES"), lirebrut(prep, "_URL"), lirebrut(r, "_RAW_HEADERS"))
      locale ch = GET_COOKIE_HEADER(lirebrut(p2, "_COOKIES"), lirebrut(p2, "_URL"))
      si ch <> nul
        CID_SET(lirebrut(p2, "_HEADERS"), "Cookie", ch)
      finsi
      CID_SET(lirebrut(p2, "_HEADERS"), "Authorization", WLX_DIGEST_ENTETE(auth, lirebrut(p2, "_METHOD"), lirebrut(p2, "_URL")))
      ecrirebrut(auth, "_ESSAI", vrai)
      locale r2 = WLX_SEND_UN(s, p2, reglages)
      ecrirebrut(auth, "_ESSAI", faux)
      inserer(lirebrut(r2, "_HISTORY"), r)
      r = r2
      prep = p2
    finsi
  finsi
  si reglages.allow_redirects = faux
    si RESP_P_IS_REDIRECT(r)
      ecrirebrut(r, "_NEXT", WLX_PREP_REDIRECTION(s, prep, r))
    finsi
    retourner r
  finsi
  locale historique = WLX_LISTE({})
  pour chaque h dans lirebrut(r, "_HISTORY")
    inserer(historique, h)
  suivant
  tantque RESP_P_IS_REDIRECT(r)
    si #historique >= lirebrut(s, "_MAX_REDIRECTS")
      erreur WLX_EXCEPTION("TooManyRedirects", "Exceeded " + lirebrut(s, "_MAX_REDIRECTS") + " redirects.", r, prep)
    finsi
    RESP_P_CONTENT(r)
    inserer(historique, r)
    prep = WLX_PREP_REDIRECTION(s, prep, r)
    r = WLX_SEND_UN(s, prep, reglages)
  fintantque
  ecrirebrut(r, "_HISTORY", historique)
retourner r

fonction WLX_SEND_UN(s, prep, reglages)
  locale ad = SESS_GET_ADAPTER(s, lirebrut(prep, "_URL"))
  locale t0 = systeme.horloge()
  locale r = nul
  si WLX_EST(ad, "mock")
    r = MOCK_SEND(ad, prep, reglages)
  sinonsi WLX_EST(ad, "adaptateur")
    r = AD_SEND(ad, prep, reglages)
  sinon
    r = appeler(ad, prep, reglages)
  finsi
  ecrirebrut(r, "_ELAPSED", TIMEDELTA(systeme.horloge() - t0))
  && crochets « response »
  locale hooks = lirebrut(prep, "_HOOKS")
  si hooks <> nul
    pour chaque f dans hooks.response ou {}
      locale r2 = appeler(f, r)
      si r2 <> nul et WLX_EST(r2, "reponse")
        r = r2
      finsi
    suivant
  finsi
  && les cookies reçus restent dans la session
  EXTRACT_COOKIES_TO_JAR(lirebrut(s, "_COOKIES"), lirebrut(prep, "_URL"), lirebrut(r, "_RAW_HEADERS") ou {})
  si non reglages.stream
    RESP_P_CONTENT(r)
  finsi
retourner r

fonction WLX_PREP_REDIRECTION(s, prep, r)
  && requête suivante d'une redirection (méthode, corps, cookies, Authorization)
  locale loc = CID_GET(lirebrut(r, "_HEADERS"), "Location")
  locale ancienne = lirebrut(prep, "_URL")
  si commencepar(loc, "//")
    loc = URL_DECOMPOSER(ancienne).scheme + ":" + loc
  finsi
  locale nouvelle = URLJOIN(ancienne, loc)
  && le fragment est conservé s'il n'y en a pas de nouveau
  si non contient(nouvelle, "#") et contient(ancienne, "#")
    nouvelle = nouvelle + souschaine(ancienne, position("#", ancienne))
  finsi
  locale p = PR_COPY(prep)
  p._URL = REQUOTE_URI(nouvelle)
  locale st = lirebrut(r, "_STATUS")
  locale m = lirebrut(prep, "_METHOD")
  si (st = 303 et m <> "HEAD") ou (st = 302 et m <> "HEAD") ou (st = 301 et m = "POST")
    p._METHOD = "GET"
  finsi
  si st <> 307 et st <> 308
    locale h = lirebrut(p, "_HEADERS")
    CID_SET(h, "Content-Length", nul)
    CID_SET(h, "Content-Type", nul)
    CID_SET(h, "Transfer-Encoding", nul)
    p._BODY = nul
  finsi
  && cookies : ceux de la requête + session + ceux de la réponse
  locale h = lirebrut(p, "_HEADERS")
  CID_SET(h, "Cookie", nul)
  locale jar = lirebrut(p, "_COOKIES")
  EXTRACT_COOKIES_TO_JAR(jar, ancienne, lirebrut(r, "_RAW_HEADERS"))
  JAR_UPDATE(jar, lirebrut(s, "_COOKIES"))
  locale ch = GET_COOKIE_HEADER(jar, p._URL)
  si ch <> nul
    CID_SET(h, "Cookie", ch)
  finsi
  && Authorization retiré si l'on change d'hôte
  si WLX_CIBLE(ancienne, vrai).hote <> WLX_CIBLE(p._URL, vrai).hote
    CID_SET(h, "Authorization", nul)
  sinon
    locale auth = lirebrut(p, "_AUTH")
    si auth <> nul et non WLX_EST(auth, "auth")
      p = WLX_APPLIQUER_AUTH(p, auth)
    finsi
  finsi
retourner p

fonction SESS_GET(s, url_, params, o)
retourner SESS_REQUEST(s, "GET", url_, WLX_OPTIONS_AVEC(params, o, "params"))

fonction SESS_OPTIONS(s, url_, o)
retourner SESS_REQUEST(s, "OPTIONS", url_, o)

fonction SESS_HEAD(s, url_, o)
  o = WLX_OPTIONS_AVEC(nul, o, nul)
  si WLX_OPT(o, "allow_redirects", nul) = nul
    o.allow_redirects = faux
  finsi
retourner SESS_REQUEST(s, "HEAD", url_, o)

fonction SESS_POST(s, url_, donnees, o)
retourner SESS_REQUEST(s, "POST", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction SESS_PUT(s, url_, donnees, o)
retourner SESS_REQUEST(s, "PUT", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction SESS_PATCH(s, url_, donnees, o)
retourner SESS_REQUEST(s, "PATCH", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction SESS_DELETE(s, url_, o)
retourner SESS_REQUEST(s, "DELETE", url_, o)

fonction WLX_OPTIONS_AVEC(val_, o, nom)
  && get(url, params) / post(url, data) : un 2e argument qui n'est pas une table d'options
  si WLX_EST_OPTIONS_REQ(val_) et o = nul
    retourner val_
  finsi
  locale r = {}
  si o <> nul
    pour chaque k, v dans o
      r[k] = v
    suivant
  finsi
  si val_ <> nul et nom <> nul
    r[majuscule(nom)] = val_
  finsi
retourner r

fonction SESS_P_HEADERS(s)
retourner lirebrut(s, "_HEADERS")

procedure SESS_S_HEADERS(s, v)
  ecrirebrut(s, "_HEADERS", CASEINSENSITIVEDICT(WLX_CLES(v, "titre")))
retourner

fonction SESS_P_COOKIES(s)
retourner lirebrut(s, "_COOKIES")

procedure SESS_S_COOKIES(s, v)
  si WLX_EST(v, "jar")
    ecrirebrut(s, "_COOKIES", v)
  sinon
    ecrirebrut(s, "_COOKIES", COOKIEJAR_FROM_DICT(WLX_CLES(v, "min")))
  finsi
retourner

fonction SESS_P_AUTH(s)
retourner lirebrut(s, "_AUTH") ou WLX.none

procedure SESS_S_AUTH(s, v)
  ecrirebrut(s, "_AUTH", v)
retourner

fonction SESS_P_PARAMS(s)
retourner lirebrut(s, "_PARAMS")

procedure SESS_S_PARAMS(s, v)
  ecrirebrut(s, "_PARAMS", WLX_CLES(v, "min"))
retourner

fonction SESS_P_PROXIES(s)
retourner lirebrut(s, "_PROXIES")

procedure SESS_S_PROXIES(s, v)
  ecrirebrut(s, "_PROXIES", WLX_CLES(v, "min"))
retourner

fonction SESS_P_HOOKS(s)
retourner lirebrut(s, "_HOOKS")

procedure SESS_S_HOOKS(s, v)
  locale h = {response = {}}
  WLX_AJOUTER_HOOKS(h, v)
  ecrirebrut(s, "_HOOKS", h)
retourner

fonction SESS_P_VERIFY(s)
retourner lirebrut(s, "_VERIFY")

procedure SESS_S_VERIFY(s, v)
  ecrirebrut(s, "_VERIFY", v)
retourner

fonction SESS_P_MAX_REDIRECTS(s)
retourner lirebrut(s, "_MAX_REDIRECTS")

procedure SESS_S_MAX_REDIRECTS(s, v)
  ecrirebrut(s, "_MAX_REDIRECTS", v)
retourner

fonction SESS_P_STREAM(s)
retourner lirebrut(s, "_STREAM")

procedure SESS_S_STREAM(s, v)
  ecrirebrut(s, "_STREAM", v)
retourner

fonction SESS_P_TRUST_ENV(s)
retourner lirebrut(s, "_TRUST_ENV")

procedure SESS_S_TRUST_ENV(s, v)
  ecrirebrut(s, "_TRUST_ENV", v)
retourner

fonction SESS_P_CERT(s)
retourner lirebrut(s, "_CERT") ou WLX.none

procedure SESS_S_CERT(s, v)
  ecrirebrut(s, "_CERT", v)
retourner

fonction SESS_REPR(s)
retourner "<requests.sessions.Session>"

&& ------------------------------------------------------------------ fonctions du module

fonction REQUEST(methode, url_, o)
  && requests.request : une session éphémère, fermée après la requête
  locale s = SESSION_()
  locale r = nul
  locale echec = nul
  essayer
    r = SESS_REQUEST(s, methode, url_, o)
  capturer e
    echec = e
  finessayer
  si echec = nul et lirebrut(r, "_FLUX") = nul
    SESS_CLOSE(s)
  finsi
  si echec <> nul
    SESS_CLOSE(s)
    erreur echec
  finsi
retourner r

fonction GET(url_, params, o)
retourner REQUEST("GET", url_, WLX_OPTIONS_AVEC(params, o, "params"))

fonction OPTIONS(url_, o)
retourner REQUEST("OPTIONS", url_, o)

fonction HEAD(url_, o)
  o = WLX_OPTIONS_AVEC(nul, o, nul)
  si WLX_OPT(o, "allow_redirects", nul) = nul
    o.allow_redirects = faux
  finsi
retourner REQUEST("HEAD", url_, o)

fonction POST(url_, donnees, o)
retourner REQUEST("POST", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction PUT(url_, donnees, o)
retourner REQUEST("PUT", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction PATCH(url_, donnees, o)
retourner REQUEST("PATCH", url_, WLX_OPTIONS_AVEC(donnees, o, "data"))

fonction DELETE(url_, o)
retourner REQUEST("DELETE", url_, o)

fonction CODES()
  && requests.codes : web.codes().ok, web.codes().not_found…
  si WLX.codes = nul
    locale c = WLX_DICT({})
    locale noms = {{100, "continue"}, {101, "switching_protocols"}, {200, "ok okay all_ok all_okay all_good"}, {201, "created"}, {202, "accepted"}, {204, "no_content"}, {206, "partial_content"}, {301, "moved_permanently moved"}, {302, "found"}, {303, "see_other other"}, {304, "not_modified"}, {307, "temporary_redirect temporary_moved temporary"}, {308, "permanent_redirect"}, {400, "bad_request bad"}, {401, "unauthorized"}, {403, "forbidden"}, {404, "not_found"}, {405, "method_not_allowed not_allowed"}, {406, "not_acceptable"}, {408, "request_timeout timeout"}, {409, "conflict"}, {410, "gone"}, {413, "request_entity_too_large"}, {415, "unsupported_media_type"}, {418, "im_a_teapot teapot i_am_a_teapot"}, {422, "unprocessable_entity unprocessable"}, {429, "too_many_requests too_many"}, {500, "internal_server_error server_error"}, {501, "not_implemented"}, {502, "bad_gateway"}, {503, "service_unavailable unavailable"}, {504, "gateway_timeout"}}
    pour chaque p dans noms
      pour chaque n dans decouper(p[2], " ")
        c[n] = p[1]
      suivant
    suivant
    WLX.codes = c
  finsi
retourner WLX.codes

fonction RAISONS()
  && texte des statuts (http.client.responses)
  si WLX.raisons = nul
    locale r = {}
    locale l = {{100, "Continue"}, {101, "Switching Protocols"}, {200, "OK"}, {201, "Created"}, {202, "Accepted"}, {203, "Non-Authoritative Information"}, {204, "No Content"}, {206, "Partial Content"}, {301, "Moved Permanently"}, {302, "Found"}, {303, "See Other"}, {304, "Not Modified"}, {307, "Temporary Redirect"}, {308, "Permanent Redirect"}, {400, "Bad Request"}, {401, "Unauthorized"}, {402, "Payment Required"}, {403, "Forbidden"}, {404, "Not Found"}, {405, "Method Not Allowed"}, {406, "Not Acceptable"}, {408, "Request Timeout"}, {409, "Conflict"}, {410, "Gone"}, {411, "Length Required"}, {413, "Content Too Large"}, {415, "Unsupported Media Type"}, {418, "I'm a Teapot"}, {422, "Unprocessable Content"}, {429, "Too Many Requests"}, {500, "Internal Server Error"}, {501, "Not Implemented"}, {502, "Bad Gateway"}, {503, "Service Unavailable"}, {504, "Gateway Timeout"}}
    pour chaque p dans l
      r[p[1]] = p[2]
    suivant
    WLX.raisons = r
  finsi
retourner WLX.raisons
