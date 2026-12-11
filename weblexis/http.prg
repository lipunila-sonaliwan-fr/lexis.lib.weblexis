&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : transport HTTP/1.1 sur les sockets du paquet « réseau » (TLS pour https)
&&   connexions réutilisées (keep-alive), corps chunked / Content-Length / jusqu'à la fermeture,
&&   gzip et deflate, délais de connexion et de lecture, proxy HTTP, lecture en flux

fonction WLX_CIBLE(url_, souple)
  && décompose une URL pour l'envoi : {scheme, hote, port, chemin, netloc, info}
  locale u = URL_DECOMPOSER(url_)
  si souple
    locale hp0 = PARSE_HOTE_PORT(WLX_OBJ("parse", {_P = u}))
    locale ch0 = sisinon(u.path = "", "/", u.path) + sisinon(u.query <> "", "?" + u.query, "")
    retourner {scheme = u.scheme, hote = minuscule(hp0.hote), port = nombre(hp0.port ou "") ou sisinon(u.scheme = "https", 443, 80), chemin = ch0, info = hp0.info}
  finsi
  si u.scheme = ""
    erreur WLX_EXCEPTION("MissingSchema", "Invalid URL " + REPR(url_) + ": No scheme supplied. Perhaps you meant https://" + url_ + "?")
  finsi
  si u.scheme <> "http" et u.scheme <> "https"
    erreur WLX_EXCEPTION("InvalidSchema", "No connection adapters were found for " + REPR(url_))
  finsi
  locale hp = PARSE_HOTE_PORT(WLX_OBJ("parse", {_P = u}))
  si hp.hote = ""
    erreur WLX_EXCEPTION("InvalidURL", "Invalid URL " + REPR(url_) + ": No host supplied")
  finsi
  locale port = sisinon(u.scheme = "https", 443, 80)
  si hp.port <> nul et hp.port <> ""
    port = nombre(hp.port)
    si port = nul
      erreur WLX_EXCEPTION("InvalidURL", "Failed to parse: " + url_)
    finsi
  finsi
  locale chemin = u.path
  si chemin = ""
    chemin = "/"
  finsi
  si u.query <> ""
    chemin = chemin + "?" + u.query
  finsi
retourner {scheme = u.scheme, hote = minuscule(hp.hote), port = port, chemin = chemin, info = hp.info}

fonction WLX_POOL_NOM(cible)
retourner sisinon(cible.scheme = "https", "HTTPSConnectionPool", "HTTPConnectionPool") + "(host=" + REPR(cible.hote) + ", port=" + cible.port + ")"

fonction WLX_ERREUR_RESEAU(e, cible, delais, phase)
  && traduit une erreur du paquet réseau en exception requests
  locale msg = chaine(e)
  si WLX_EST(e, "exception")
    retourner e
  finsi
  locale pool = WLX_POOL_NOM(cible)
  locale m = minuscule(msg)
  si contient(m, "ssl") ou contient(m, "certificate") ou contient(m, "tls")
    retourner WLX_EXCEPTION("SSLError", pool + ": Max retries exceeded with url: " + cible.chemin + " (Caused by SSLError(" + REPR(msg) + "))")
  finsi
  si contient(m, "délai") ou contient(m, "timed out") ou contient(m, "timeout")
    si phase = "connexion"
      retourner WLX_EXCEPTION("ConnectTimeout", pool + ": Max retries exceeded with url: " + cible.chemin + " (Caused by ConnectTimeoutError('Connection to " + cible.hote + " timed out. (connect timeout=" + REPR(delais.connexion) + ")'))")
    finsi
    retourner WLX_EXCEPTION("ReadTimeout", pool + ": Read timed out. (read timeout=" + REPR(delais.lecture) + ")")
  finsi
  si phase = "connexion"
    locale raison = msg
    locale p = position(" : ", msg)
    si p > 0
      raison = souschaine(msg, p + 3)
    finsi
    retourner WLX_EXCEPTION("ConnectionError", pool + ": Max retries exceeded with url: " + cible.chemin + " (Caused by NewConnectionError('Failed to establish a new connection: " + raison + "'))")
  finsi
retourner WLX_EXCEPTION("ConnectionError", "('Connection aborted.', " + REPR(msg) + ")")

fonction WLX_DELAIS(timeout)
  && timeout : nombre, tuple (connexion, lecture) ou nul
  si timeout = nul ou timeout = WLX.none
    retourner {connexion = nul, lecture = nul}
  finsi
  si type(timeout) = "table"
    retourner {connexion = timeout[1], lecture = timeout[2]}
  finsi
retourner {connexion = timeout, lecture = timeout}

&& ------------------------------------------------------------------ connexions

fonction WLX_CONNEXION(pool, cle, hote, port, tls, delais, cible)
  && connexion inactive du pool ou nouvelle connexion {sock, cle, reutilisee}
  si pool <> nul et pool[cle] <> nul et #pool[cle] > 0
    locale c = retirer(pool[cle])
    c.reutilisee = vrai
    retourner c
  finsi
  locale o = {tls = tls}
  si delais.connexion <> nul et delais.connexion <> WLX.none
    o.delai = delais.connexion
  finsi
  locale s = nul
  essayer
    s = reseau.connecter(hote, port, o)
  capturer e
    erreur WLX_ERREUR_RESEAU(e, cible, delais, "connexion")
  finessayer
  si delais.lecture <> nul et delais.lecture <> WLX.none
    s:delai(delais.lecture)
  sinon
    s:delai(nul)
  finsi
retourner {sock = s, cle = cle, reutilisee = faux}

procedure WLX_RENDRE(pool, conn)
  && remet une connexion encore valable dans le pool
  si pool = nul
    WLX_FERMER(conn)
    retourner
  finsi
  si pool[conn.cle] = nul
    pool[conn.cle] = {}
  finsi
  si #pool[conn.cle] >= 10
    WLX_FERMER(conn)
    retourner
  finsi
  inserer(pool[conn.cle], conn)
retourner

procedure WLX_FERMER(conn)
  si conn <> nul et conn.sock <> nul
    essayer
      conn.sock:fermer()
    capturer e
    finessayer
    conn.sock = nul
  finsi
retourner

procedure WLX_POOL_FERMER(pool)
  si pool = nul
    retourner
  finsi
  pour chaque k, l dans pool
    pour chaque c dans l
      WLX_FERMER(c)
    suivant
  suivant
retourner

&& ------------------------------------------------------------------ échange

fonction WLX_ENVOYER_HTTP(pool, prep, reglages)
  && envoie une requête préparée et lit la réponse (en-têtes ; le corps aussi sauf en flux)
  && → {statut, raison, vers, entetes (liste de paires), corps, flux}
  locale cible = WLX_CIBLE(lirebrut(prep, "_URL"))
  locale delais = WLX_DELAIS(reglages.timeout)
  locale hote = cible.hote, port = cible.port, tls = cible.scheme = "https"
  locale ligne_cible = cible.chemin
  locale proxy_auth = nul
  locale proxy = WLX_PROXY_POUR(reglages.proxies, cible)
  si proxy <> nul
    si cible.scheme = "https"
      erreur WLX_EXCEPTION("ProxyError", "Le tunnel HTTPS par proxy (CONNECT) n'est pas pris en charge par weblexis : " + proxy)
    finsi
    locale pc = WLX_CIBLE(proxy)
    hote = pc.hote
    port = pc.port
    tls = pc.scheme = "https"
    ligne_cible = lirebrut(prep, "_URL")
    si pc.info <> nul
      proxy_auth = "Basic " + B64ENCODE(UNQUOTE(PARSE_USERNAME(URLPARSE(proxy))) + ":" + UNQUOTE(PARSE_PASSWORD(URLPARSE(proxy)) ou ""))
    finsi
  finsi
  locale cle = sisinon(tls, "https://", "http://") + hote + ":" + port
  locale methode = lirebrut(prep, "_METHOD")
  && en-têtes, Host en premier
  locale l = {methode + " " + ligne_cible + " HTTP/1.1"}
  locale hd = lirebrut(prep, "_HEADERS")
  si non CID_CONTAINS(hd, "Host")
    locale hh = cible.hote
    si (cible.scheme = "http" et cible.port <> 80) ou (cible.scheme = "https" et cible.port <> 443)
      hh = hh + ":" + cible.port
    finsi
    inserer(l, "Host: " + hh)
  finsi
  pour chaque p dans WLX_PAIRES(hd)
    si p[2] <> nul et p[2] <> WLX.none
      inserer(l, p[1] + ": " + STR(p[2]))
    finsi
  suivant
  si proxy_auth <> nul et non CID_CONTAINS(hd, "Proxy-Authorization")
    inserer(l, "Proxy-Authorization: " + proxy_auth)
  finsi
  locale corps = lirebrut(prep, "_BODY")
  locale paquet_ = joindre(l, car(13) + car(10)) + car(13) + car(10) + car(13) + car(10)
  si corps <> nul et corps <> WLX.none
    paquet_ = paquet_ + corps
  finsi
  locale essais = 0
  tantque vrai
    essais += 1
    locale conn = WLX_CONNEXION(pool, cle, hote, port, tls, delais, cible)
    locale rep = nul
    locale echec = nul
    essayer
      conn.sock:envoyer(paquet_)
      rep = WLX_LIRE_REPONSE(conn, methode, delais, cible, reglages.stream)
    capturer e
      echec = e
    finessayer
    si echec = nul et rep <> nul
      && corps lu (ou flux) : la connexion revient au pool si possible
      si rep.flux = nul
        si rep.garder
          WLX_RENDRE(pool, conn)
        sinon
          WLX_FERMER(conn)
        finsi
      sinon
        rep.flux.pool = pool
        rep.flux.conn = conn
      finsi
      retourner rep
    finsi
    WLX_FERMER(conn)
    si conn.reutilisee et essais < 3 et (echec = nul ou non WLX_EST(echec, "exception") ou non ISINSTANCE(echec, "Timeout"))
      && connexion du pool fermée par le serveur : on recommence avec une connexion neuve
      boucler
    finsi
    si echec = nul
      echec = "connexion fermée par le serveur sans réponse"
    finsi
    erreur WLX_ERREUR_RESEAU(echec, cible, delais, "lecture")
  fintantque
retourner nul

fonction WLX_LIGNE(conn)
  locale l = conn.sock:recevoir()
retourner l

fonction WLX_LIRE_REPONSE(conn, methode, delais, cible, flux_)
  locale ligne = WLX_LIGNE(conn)
  si ligne = nul
    retourner nul
  finsi
  locale st = nul
  tantque vrai
    st = WLX_LIGNE_STATUT(ligne)
    locale ents = {}
    locale l = WLX_LIGNE(conn)
    tantque l <> nul et l <> ""
      locale p = position(":", l)
      si p > 0
        inserer(ents, {rogner(gauche(l, p - 1)), rogner(souschaine(l, p + 1))})
      finsi
      l = WLX_LIGNE(conn)
    fintantque
    st.entetes = ents
    si st.statut >= 100 et st.statut < 200 et st.statut <> 101
      && 100 Continue : la vraie réponse suit
      ligne = WLX_LIGNE(conn)
      si ligne = nul
        retourner nul
      finsi
    sinon
      sortir
    finsi
  fintantque
  && mode de lecture du corps
  locale te = minuscule(WLX_ENTETE(st.entetes, "transfer-encoding") ou "")
  locale cl = WLX_ENTETE(st.entetes, "content-length")
  locale connexion = minuscule(WLX_ENTETE(st.entetes, "connection") ou "")
  locale garder = st.version = "HTTP/1.1" et connexion <> "close" ou connexion = "keep-alive"
  locale fl = {mode = "fin", reste = 0, fini = faux, sock = conn.sock, tampon = ""}
  si methode = "HEAD" ou st.statut = 204 ou st.statut = 304
    fl.mode = "vide"
    fl.fini = vrai
  sinonsi contient(te, "chunked")
    fl.mode = "chunked"
  sinonsi cl <> nul
    fl.mode = "longueur"
    fl.reste = nombre(cl) ou 0
    si fl.reste = 0
      fl.fini = vrai
    finsi
  sinon
    fl.mode = "fin"
    garder = faux
  finsi
  st.garder = garder
  st.flux = nul
  si flux_ et non fl.fini
    fl.garder = garder
    fl.delais = delais
    fl.cible = cible
    st.flux = fl
    st.corps = nul
    retourner st
  finsi
  st.corps = WLX_FLUX_TOUT(fl)
retourner st

fonction WLX_LIGNE_STATUT(ligne)
  && « HTTP/1.1 200 OK »
  locale p = position(" ", ligne)
  si p = 0 ou non commencepar(ligne, "HTTP/")
    erreur WLX_EXCEPTION("ConnectionError", "('Connection aborted.', BadStatusLine(" + REPR(ligne) + "))")
  finsi
  locale vers = gauche(ligne, p - 1)
  locale reste = souschaine(ligne, p + 1)
  locale q = position(" ", reste)
  locale statut = reste, raison = ""
  si q > 0
    statut = gauche(reste, q - 1)
    raison = souschaine(reste, q + 1)
  finsi
retourner {version = vers, statut = nombre(statut) ou 0, raison = raison}

fonction WLX_ENTETE(ents, nom)
  && dernière valeur d'un en-tête (liste de paires)
  locale r = nul
  pour chaque p dans ents
    si minuscule(p[1]) = nom
      r = p[2]
    finsi
  suivant
retourner r

&& ------------------------------------------------------------------ lecture du corps (flux)

fonction WLX_FLUX_LIRE(fl, n)
  && lit au plus n octets du corps (nul quand c'est fini) ; n = nul : un bloc quelconque
  si fl.fini
    retourner nul
  finsi
  locale s = fl.sock
  locale r = nul
  si fl.mode = "longueur"
    locale k = fl.reste
    si n <> nul et n < k
      k = n
    finsi
    si n = nul et k > 65536
      k = 65536
    finsi
    r = s:recevoir(k)
    si r = nul
      fl.fini = vrai
      erreur WLX_EXCEPTION("ChunkedEncodingError", "('Connection broken: IncompleteRead(" + fl.reste + " bytes remaining)', IncompleteRead)")
    finsi
    fl.reste -= binaire.longueur(r)
    si fl.reste <= 0
      fl.fini = vrai
    finsi
    retourner r
  finsi
  si fl.mode = "chunked"
    si fl.reste <= 0
      locale l = s:recevoir()
      tantque l = ""
        l = s:recevoir()
      fintantque
      si l = nul
        fl.fini = vrai
        erreur WLX_EXCEPTION("ChunkedEncodingError", "('Connection broken: InvalidChunkLength(got length b'', 0 bytes read)', InvalidChunkLength)")
      finsi
      locale p = position(";", l)
      si p > 0
        l = gauche(l, p - 1)
      finsi
      fl.reste = nombre("0x" + rogner(l)) ou 0
      si fl.reste = 0
        && bloc final et en-têtes de fin
        l = s:recevoir()
        tantque l <> nul et l <> ""
          l = s:recevoir()
        fintantque
        fl.fini = vrai
        retourner nul
      finsi
    finsi
    locale k = fl.reste
    si n <> nul et n < k
      k = n
    finsi
    r = s:recevoir(k)
    si r = nul
      fl.fini = vrai
      erreur WLX_EXCEPTION("ChunkedEncodingError", "('Connection broken: IncompleteRead', IncompleteRead)")
    finsi
    fl.reste -= binaire.longueur(r)
    si fl.reste <= 0
      && fin de ligne après le bloc
      s:recevoir()
    finsi
    retourner r
  finsi
  && jusqu'à la fermeture
  r = s:recevoir(n ou 65536)
  si r = nul
    fl.fini = vrai
  finsi
retourner r

fonction WLX_FLUX_TOUT(fl)
  locale morceaux = {}
  tantque non fl.fini
    locale m = WLX_FLUX_LIRE(fl, nul)
    si m = nul
      sortir
    finsi
    inserer(morceaux, m)
  fintantque
  WLX_FLUX_LIBERER(fl)
retourner joindre(morceaux, "")

procedure WLX_FLUX_LIBERER(fl)
  && corps entièrement lu : la connexion revient au pool (ou est fermée)
  si fl.conn <> nul
    si fl.garder et fl.fini
      WLX_RENDRE(fl.pool, fl.conn)
    sinon
      WLX_FERMER(fl.conn)
    finsi
    fl.conn = nul
  finsi
retourner

fonction WLX_DECOMPRESSER(corps, enc)
  && Content-Encoding : gzip, deflate (zlib ou brut), identity
  enc = minuscule(rogner(enc ou ""))
  si corps = nul ou corps = "" ou enc = "" ou enc = "identity"
    retourner corps
  finsi
  essayer
    si enc = "gzip" ou enc = "x-gzip"
      retourner archive.gunzip(corps)
    finsi
    si enc = "deflate"
      retourner archive.dezlib(corps)
    finsi
  capturer e
    erreur WLX_EXCEPTION("ContentDecodingError", "('Received response with content-encoding: " + enc + ", but failed to decode it.', error(" + REPR(chaine(e)) + "))")
  finessayer
retourner corps

fonction WLX_PROXY_POUR(proxies, cible)
  && proxy à utiliser pour cette cible (clefs "http", "https", "all", "http://hote")
  si proxies = nul
    retourner nul
  finsi
  locale essais = {cible.scheme + "://" + cible.hote, "all://" + cible.hote, cible.scheme, "all"}
  pour chaque k dans essais
    pour chaque p dans WLX_PAIRES(proxies)
      si minuscule(p[1]) = k et p[2] <> nul et p[2] <> WLX.none et p[2] <> ""
        locale v = p[2]
        si non contient(v, "://")
          v = "http://" + v
        finsi
        retourner v
      finsi
    suivant
  suivant
retourner nul
