&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : cookies (RequestsCookieJar, Cookie, Set-Cookie, en-tête Cookie)
&&   la boîte est une liste de cookies : « pour chaque c dans jar » parcourt les Cookie

fonction REQUESTSCOOKIEJAR()
retourner WLX_OBJ("jar", {})

fonction COOKIEJAR_FROM_DICT(d, jar, ecraser)
  && cookiejar_from_dict(dict) → RequestsCookieJar
  jar = jar ou REQUESTSCOOKIEJAR()
  pour chaque p dans WLX_PAIRES(d)
    si ecraser <> faux ou JAR_GET(jar, p[1]) = nul
      JAR_SET(jar, p[1], p[2])
    finsi
  suivant
retourner jar

fonction CREATE_COOKIE(nom, val_, o)
  && create_cookie(name, value, {domain, path, expires, secure, rest = {HttpOnly}})
  locale c = WLX_OBJ("cookie", {})
  c.name = STR(nom)
  c.value = STR(val_)
  c.domain = WLX_OPT(o, "domain", "")
  c.path = WLX_OPT(o, "path", "/")
  c.expires = WLX_OPT(o, "expires", nul)
  c.secure = WLX_OPT(o, "secure", faux)
  c.httponly = WLX_OPT(o, "httponly", faux)
  c.samesite = WLX_OPT(o, "samesite", nul)
  c.hostonly = WLX_OPT(o, "hostonly", faux)
  c.version = 0
  c.discard = c.expires = nul
retourner c

fonction COOKIE_NOM(c)
retourner lirebrut(c, "NAME")

fonction COOKIE_REPR(c)
retourner "<Cookie " + lirebrut(c, "NAME") + "=" + lirebrut(c, "VALUE") + " for " + lirebrut(c, "DOMAIN") + lirebrut(c, "PATH") + ">"

fonction COOKIE_EST_EXPIRE(c, maintenant_)
  locale e = lirebrut(c, "EXPIRES")
retourner e <> nul et e <= (maintenant_ ou horodatage())

fonction COOKIE_HAS_NONSTANDARD_ATTR(c, nom)
  si minuscule(nom) = "httponly"
    retourner lirebrut(c, "HTTPONLY") = vrai
  finsi
  si minuscule(nom) = "samesite"
    retourner lirebrut(c, "SAMESITE") <> nul
  finsi
retourner faux

&& ------------------------------------------------------------------ RequestsCookieJar

fonction JAR_LISTE(jar)
  locale r = {}
  pour i = 1 a #jar
    inserer(r, lirebrut(jar, i))
  suivant
retourner r

procedure JAR_REMPLACER(jar, l)
  pour i = #jar a 1 pas -1
    ecrirebrut(jar, i, nul)
  suivant
  pour i = 1 a #l
    ecrirebrut(jar, i, l[i])
  suivant
retourner

fonction JAR_SET_COOKIE(jar, c)
  && ajoute (ou remplace : même nom, domaine et chemin)
  locale l = JAR_LISTE(jar)
  pour i = 1 a #l
    si l[i].name = c.name et l[i].domain = c.domain et l[i].path = c.path
      l[i] = c
      JAR_REMPLACER(jar, l)
      retourner c
    finsi
  suivant
  ecrirebrut(jar, #jar + 1, c)
retourner c

fonction JAR_SET(jar, nom, val_, o)
  && jar:set(nom, val_, {domain, path}) ; val_ nul : supprime
  si val_ = nul ou val_ = WLX.none
    JAR_CLEAR(jar, WLX_OPT(o, "domain", nul), WLX_OPT(o, "path", nul), nom)
    retourner nul
  finsi
  si WLX_EST(val_, "cookie")
    retourner JAR_SET_COOKIE(jar, val_)
  finsi
retourner JAR_SET_COOKIE(jar, CREATE_COOKIE(nom, val_, o))

fonction JAR_GET(jar, nom, defaut, domaine, chemin)
  && jar:get(nom, défaut, domaine, chemin)
  locale r = nul
  pour chaque c dans JAR_LISTE(jar)
    si c.name = nom et (domaine = nul ou c.domain = domaine) et (chemin = nul ou c.path = chemin)
      r = c.value
    finsi
  suivant
  si r = nul
    retourner defaut
  finsi
retourner r

fonction JAR_CLE(jar, k)
  && jar["nom"]
  si type(k) = "nombre"
    retourner nul
  finsi
retourner JAR_GET(jar, k)

procedure JAR_ECR(jar, k, v)
  JAR_SET(jar, k, v)
retourner

fonction JAR_CLEAR(jar, domaine, chemin, nom)
  locale garder = {}
  pour chaque c dans JAR_LISTE(jar)
    locale vise = (domaine = nul ou c.domain = domaine) et (chemin = nul ou c.path = chemin) et (nom = nul ou c.name = nom)
    si non vise
      inserer(garder, c)
    finsi
  suivant
  JAR_REMPLACER(jar, garder)
retourner nul

fonction JAR_CLEAR_EXPIRED(jar)
  locale garder = {}
  pour chaque c dans JAR_LISTE(jar)
    si non COOKIE_EST_EXPIRE(c)
      inserer(garder, c)
    finsi
  suivant
  JAR_REMPLACER(jar, garder)
retourner nul

fonction JAR_KEYS(jar)
  locale r = WLX_LISTE({})
  pour chaque c dans JAR_LISTE(jar)
    inserer(r, c.name)
  suivant
retourner r

fonction JAR_VALUES(jar)
  locale r = WLX_LISTE({})
  pour chaque c dans JAR_LISTE(jar)
    inserer(r, c.value)
  suivant
retourner r

fonction JAR_ITEMS(jar)
  locale r = WLX_LISTE({})
  pour chaque c dans JAR_LISTE(jar)
    inserer(r, TUPLE(c.name, c.value))
  suivant
retourner r

fonction JAR_GET_DICT(jar, domaine, chemin)
  locale r = WLX_DICT({})
  pour chaque c dans JAR_LISTE(jar)
    si (domaine = nul ou c.domain = domaine) et (chemin = nul ou c.path = chemin)
      r[c.name] = c.value
    finsi
  suivant
retourner r

fonction JAR_LIST_DOMAINS(jar)
  locale r = WLX_LISTE({})
  pour chaque c dans JAR_LISTE(jar)
    si non contient(r, c.domain)
      inserer(r, c.domain)
    finsi
  suivant
retourner r

fonction JAR_LIST_PATHS(jar)
  locale r = WLX_LISTE({})
  pour chaque c dans JAR_LISTE(jar)
    si non contient(r, c.path)
      inserer(r, c.path)
    finsi
  suivant
retourner r

fonction JAR_MULTIPLE_DOMAINS(jar)
retourner #JAR_LIST_DOMAINS(jar) > 1

fonction JAR_COPY(jar)
  locale r = REQUESTSCOOKIEJAR()
  pour chaque c dans JAR_LISTE(jar)
    ecrirebrut(r, #r + 1, c)
  suivant
retourner r

fonction JAR_UPDATE(jar, autre)
  si WLX_EST(autre, "jar")
    pour chaque c dans JAR_LISTE(autre)
      JAR_SET_COOKIE(jar, c)
    suivant
  sinon
    COOKIEJAR_FROM_DICT(autre, jar)
  finsi
retourner nul

fonction JAR_CONTAINS(jar, nom)
retourner JAR_GET(jar, nom) <> nul

fonction JAR_LEN(jar)
retourner #jar

fonction JAR_REPR(jar)
  locale l = {}
  pour chaque c dans JAR_LISTE(jar)
    inserer(l, COOKIE_REPR(c))
  suivant
retourner "<RequestsCookieJar[" + joindre(l, ", ") + "]>"

fonction DICT_FROM_COOKIEJAR(jar)
retourner JAR_GET_DICT(jar)

fonction ADD_DICT_TO_COOKIEJAR(jar, d)
retourner COOKIEJAR_FROM_DICT(d, jar)

fonction MERGE_COOKIES(jar, cookies)
  si cookies = nul
    retourner jar
  finsi
  JAR_UPDATE(jar, cookies)
retourner jar

&& ------------------------------------------------------------------ Set-Cookie et en-tête Cookie

fonction WLX_ANALYSER_SET_COOKIE(texte_, hote, chemin_req)
  && « a=1; Path=/; Max-Age=60; HttpOnly » → Cookie (nul si invalide)
  locale morceaux = decouper(texte_, ";")
  locale premier = morceaux[1] ou ""
  locale p = position("=", premier)
  si p = 0
    retourner nul
  finsi
  locale c = CREATE_COOKIE(rogner(gauche(premier, p - 1)), rogner(souschaine(premier, p + 1)))
  si commencepar(c.value, '"') et finitpar(c.value, '"') et #c.value >= 2
    c.value = souschaine(c.value, 2, #c.value - 2)
  finsi
  c.domain = hote
  c.hostonly = vrai
  && chemin par défaut : dossier de l'URL
  locale dossier = "/"
  locale q = 0
  pour i = #chemin_req a 1 pas -1
    si souschaine(chemin_req, i, 1) = "/"
      q = i
      sortir
    finsi
  suivant
  si q > 1
    dossier = gauche(chemin_req, q - 1)
  finsi
  c.path = dossier
  locale max_age = nul
  pour i = 2 a #morceaux
    locale m = rogner(morceaux[i])
    locale nom = m, v = ""
    locale e = position("=", m)
    si e > 0
      nom = rogner(gauche(m, e - 1))
      v = rogner(souschaine(m, e + 1))
    finsi
    nom = minuscule(nom)
    si nom = "domain" et v <> ""
      si commencepar(v, ".")
        v = souschaine(v, 2)
      finsi
      v = minuscule(v)
      && le domaine doit couvrir l'hôte
      si hote = v ou finitpar(hote, "." + v)
        c.domain = "." + v
        c.hostonly = faux
      sinon
        retourner nul
      finsi
    sinonsi nom = "path"
      c.path = sisinon(commencepar(v, "/"), v, dossier)
    sinonsi nom = "expires"
      c.expires = PARSEDATE(v)
    sinonsi nom = "max-age"
      max_age = nombre(v)
    sinonsi nom = "secure"
      c.secure = vrai
    sinonsi nom = "httponly"
      c.httponly = vrai
    sinonsi nom = "samesite"
      c.samesite = v
    finsi
  suivant
  si max_age <> nul
    c.expires = entier(horodatage()) + max_age
  finsi
  c.discard = c.expires = nul
retourner c

procedure EXTRACT_COOKIES_TO_JAR(jar, url_, entetes_bruts)
  && Set-Cookie d'une réponse → boîte (les cookies expirés sont retirés)
  locale cible = WLX_CIBLE(url_, vrai)
  locale chemin = cible.chemin
  locale p = position("?", chemin)
  si p > 0
    chemin = gauche(chemin, p - 1)
  finsi
  pour chaque e dans entetes_bruts
    si minuscule(e[1]) = "set-cookie"
      locale c = WLX_ANALYSER_SET_COOKIE(e[2], cible.hote, chemin)
      si c <> nul
        si COOKIE_EST_EXPIRE(c)
          JAR_CLEAR(jar, c.domain, c.path, c.name)
        sinon
          JAR_SET_COOKIE(jar, c)
        finsi
      finsi
    finsi
  suivant
retourner

fonction WLX_COOKIE_CONVIENT(c, cible, chemin)
  si COOKIE_EST_EXPIRE(c)
    retourner faux
  finsi
  si c.secure et cible.scheme <> "https"
    retourner faux
  finsi
  locale d = minuscule(c.domain ou "")
  si d <> ""
    si commencepar(d, ".")
      si non (cible.hote = souschaine(d, 2) ou finitpar(cible.hote, d))
        retourner faux
      finsi
    sinonsi d <> cible.hote
      retourner faux
    finsi
  finsi
  locale cp = c.path ou "/"
  si non commencepar(chemin, cp)
    retourner faux
  finsi
  si cp <> chemin et non finitpar(cp, "/") et souschaine(chemin, #cp + 1, 1) <> "/"
    retourner faux
  finsi
retourner vrai

fonction GET_COOKIE_HEADER(jar, url_)
  && val_ de l'en-tête Cookie pour cette URL (nul si aucun cookie)
  locale cible = WLX_CIBLE(url_, vrai)
  locale chemin = cible.chemin
  locale p = position("?", chemin)
  si p > 0
    chemin = gauche(chemin, p - 1)
  finsi
  locale l = {}
  locale choisis = {}
  pour chaque c dans JAR_LISTE(jar)
    si WLX_COOKIE_CONVIENT(c, cible, chemin)
      inserer(choisis, c)
    finsi
  suivant
  && chemins les plus longs d'abord
  trier(choisis, @WLX_COOKIE_AVANT)
  pour chaque c dans choisis
    inserer(l, c.name + "=" + c.value)
  suivant
  si #l = 0
    retourner nul
  finsi
retourner joindre(l, "; ")

fonction WLX_COOKIE_AVANT(a, b)
retourner #a.path > #b.path
