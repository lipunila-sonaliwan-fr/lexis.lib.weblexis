&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : adaptateur simulé (à la manière de requests-mock) pour tester sans réseau
&&   m = web.MockAdapter()  s:mount("mock://", m)  m:get("mock://api/x", {json = {…}})

fonction MOCKADAPTER()
retourner WLX_OBJ("mock", {_ROUTES = {}, _HISTORIQUE = WLX_LISTE({})})

fonction MOCK_REGISTER(m, methode, url_, spec)
  && spec : {status_code, reason, headers, text, content, json, cookies, exc} ; une liste de specs : réponses successives ; ou une procédure F(requête) → spec
  inserer(lirebrut(m, "_ROUTES"), {methode = majuscule(methode), url = url_, spec = spec, n = 0})
retourner m

fonction MOCK_GET(m, url_, spec)
retourner MOCK_REGISTER(m, "GET", url_, spec)

fonction MOCK_POST(m, url_, spec)
retourner MOCK_REGISTER(m, "POST", url_, spec)

fonction MOCK_PUT(m, url_, spec)
retourner MOCK_REGISTER(m, "PUT", url_, spec)

fonction MOCK_PATCH(m, url_, spec)
retourner MOCK_REGISTER(m, "PATCH", url_, spec)

fonction MOCK_DELETE(m, url_, spec)
retourner MOCK_REGISTER(m, "DELETE", url_, spec)

fonction MOCK_HEAD(m, url_, spec)
retourner MOCK_REGISTER(m, "HEAD", url_, spec)

fonction MOCK_P_CALL_COUNT(m)
retourner #lirebrut(m, "_HISTORIQUE")

fonction MOCK_P_CALLED(m)
retourner #lirebrut(m, "_HISTORIQUE") > 0

fonction MOCK_P_REQUEST_HISTORY(m)
retourner lirebrut(m, "_HISTORIQUE")

fonction MOCK_P_LAST_REQUEST(m)
  locale h = lirebrut(m, "_HISTORIQUE")
  si #h = 0
    retourner WLX.none
  finsi
retourner h[#h]

procedure MOCK_CLOSE(m)
retourner

procedure MOCK_RESET(m)
  ecrirebrut(m, "_HISTORIQUE", WLX_LISTE({}))
retourner

fonction MOCK_REPR(m)
retourner "<MockAdapter (" + #lirebrut(m, "_ROUTES") + " routes)>"

fonction MOCK_CORRESPOND(route, methode, url_)
  si route.methode <> "ANY" et route.methode <> methode
    retourner faux
  finsi
  locale a = URL_DECOMPOSER(route.url)
  locale b = URL_DECOMPOSER(url_)
  si a.scheme <> b.scheme ou minuscule(a.netloc) <> minuscule(b.netloc)
    retourner faux
  finsi
  si a.path <> "" et a.path <> b.path et non (a.path = "/" et b.path = "")
    retourner faux
  finsi
  && les paramètres demandés doivent être présents (les autres sont libres)
  pour chaque p dans PARSE_QSL(a.query, {keep_blank_values = vrai})
    locale ok = faux
    pour chaque q dans PARSE_QSL(b.query, {keep_blank_values = vrai})
      si q[1] = p[1] et q[2] = p[2]
        ok = vrai
      finsi
    suivant
    si non ok
      retourner faux
    finsi
  suivant
retourner vrai

fonction MOCK_SEND(m, prep, reglages)
  locale methode = lirebrut(prep, "_METHOD")
  locale url_ = lirebrut(prep, "_URL")
  inserer(lirebrut(m, "_HISTORIQUE"), prep)
  locale trouvee = nul
  locale routes = lirebrut(m, "_ROUTES")
  && la dernière inscription l'emporte
  pour i = #routes a 1 pas -1
    si MOCK_CORRESPOND(routes[i], methode, url_)
      trouvee = routes[i]
      sortir
    finsi
  suivant
  si trouvee = nul
    erreur WLX_EXCEPTION("NoMockAddress", "No mock address: " + methode + " " + url_, nul, prep)
  finsi
  locale spec = trouvee.spec
  trouvee.n += 1
  si type(spec) = "table" et WLX_CLASSE_DE(spec) = nul et WLX_EST_LISTE(spec)
    spec = spec[min(trouvee.n, #spec)]
  finsi
  si type(spec) = "procedure"
    spec = appeler(spec, prep)
  finsi
  si type(spec) = "chaine"
    spec = {text = spec}
  finsi
  si spec = nul
    spec = {}
  finsi
  locale exc = WLX_OPT(spec, "exc", nul)
  si exc <> nul
    erreur WLX_EXCEPTION(exc, WLX_OPT(spec, "message", exc + " (simulée)"), nul, prep)
  finsi
  locale statut = WLX_OPT(spec, "status_code", 200)
  locale ents = {}
  locale corps = ""
  locale js = WLX_OPT(spec, "json", nul)
  si js <> nul
    corps = DUMPS(WLX_CLES(js, "json"))
    inserer(ents, {"Content-Type", "application/json"})
  sinonsi WLX_OPT(spec, "text", nul) <> nul
    corps = WLX_OPT(spec, "text", "")
    inserer(ents, {"Content-Type", "text/plain; charset=utf-8"})
  sinonsi WLX_OPT(spec, "content", nul) <> nul
    corps = WLX_OPT(spec, "content", "")
  finsi
  pour chaque p dans WLX_PAIRES(WLX_CLES(WLX_OPT(spec, "headers", nul), "titre"))
    locale remplace = faux
    pour chaque e dans ents
      si minuscule(e[1]) = minuscule(p[1])
        e[2] = STR(p[2])
        remplace = vrai
      finsi
    suivant
    si non remplace
      inserer(ents, {p[1], STR(p[2])})
    finsi
  suivant
  pour chaque p dans WLX_PAIRES(WLX_CLES(WLX_OPT(spec, "cookies", nul), "min"))
    inserer(ents, {"Set-Cookie", p[1] + "=" + STR(p[2]) + "; Path=/"})
  suivant
  locale brut = {statut = statut, raison = WLX_OPT(spec, "reason", RAISONS()[statut] ou ""), version = "HTTP/1.1", entetes = ents, corps = corps, flux = nul}
retourner WLX_REPONSE(brut, prep, m)
