&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : outils (urllib.parse, json, re) livrés avec la bibliothèque

procedure EX_URL_ANALYSE
  && urlparse / urlsplit : découper une adresse en morceaux
  locale u = web.urlparse("https://lecteur:secret@librairie.exemple:8443/livres/2;v=1?tri=prix&page=3#avis")
  print(u)
  print("scheme :", u.scheme, "| hostname :", u.hostname, "| port :", u.port)
  print("username :", u.username, "| password :", u.password)
  print("path :", u.path, "| params :", u.params, "| query :", u.query, "| fragment :", u.fragment)
  print("geturl :", u:geturl())
  print("remplacer :", web.urlunparse(u:_replace({scheme = "http", netloc = "miroir.exemple", fragment = ""})))
  print(web.urlsplit("//cdn.exemple/a.js"))
retourner

procedure EX_URL_JOIN
  && urljoin : rendre absolus des liens relatifs (règles RFC 3986)
  locale base_page = "https://carnet.exemple/articles/arbres/tilleul.html?v=2"
  pour chaque lien dans {"erable.html", "../outils/", "/contact", "?page=2", "#commentaires", "//cdn.exemple/img.png", "https://autre.exemple/", "./photos/../plan.pdf"}
    print(web.ljust(lien, 22), "→", web.urljoin(base_page, lien))
  suivant
  print(web.urldefrag("https://carnet.exemple/a#b"))
retourner

procedure EX_URL_ENCODAGE
  && quote, unquote, urlencode, parse_qs, parse_qsl
  print(web.quote("/dossier/été 2026/plan & notes.pdf"))
  print(web.quote("a/b c", ""), "|", web.quote_plus("a b&c=d"))
  print(web.unquote("caf%C3%A9%20cr%C3%A8me"), "|", web.unquote_plus("a+b%2Bc"))
  print(web.urlencode({q = "thé vert", page = 2, actif = vrai}))
  print(web.urlencode({tag = {"a", "b"}}, {doseq = vrai}), "|", web.urlencode({{"x", 1}, {"x", 2}}))
  locale qs = "tri=prix&tag=roman&tag=poche&vide="
  print(web.parse_qs(qs))
  print(web.parse_qs(qs, {keep_blank_values = vrai}))
  print(web.parse_qsl(qs))
  print(web.requote_uri("http://exemple.org/un chemin/é?x=a b"))
retourner

procedure EX_JSON
  && json.dumps / json.loads : indentation, tri des clés, ASCII, None, erreurs
  locale livre = {titre = "Le Goût du sel", prix = 27, tags = {"recettes", "sel"}, epuise = faux, ["édition"] = NONE}
  print(web.dumps(livre))
  print(web.dumps(livre, {ensure_ascii = faux, sort_keys = vrai}))
  print(web.dumps({a = {1, 2}, b = {}}, {indent = 2}))
  locale d = web.loads('{"nom": "Zoé", "notes": [12, 15.5, null], "actif": true, "adresse": {"ville": "Villefleurie"}}')
  print(d, "| type :", type(d))
  print(d.nom, d.notes[2], d.notes[3], d.adresse.ville, "| accès par crochets :", d["adresse"]["ville"])
  essayer
    web.loads('{"nom": "Zoé",}')
  capturer e
    print(e.type, ":", e.message)
  finessayer
retourner

procedure EX_REGEX
  && Module re : search, match, findall, finditer, sub (avec fonction), split, groupes nommés
  locale texte_ = "Commandes : C-1042 le 2026-01-14 (27,00 €), C-1077 le 2026-02-03 (49,00 €)"
  locale m = web.re_search("C-(\\d+) le (?P<date>\\d{4}-\\d{2}-\\d{2})", texte_)
  print(m)
  print("group() :", m:group(), "| group(1) :", m:group(1), "| date :", m:group("date"), "| span :", m:span())
  print("groupdict :", m:groupdict())
  print("findall :", web.re_findall("C-\\d+", texte_))
  print("findall (2 groupes) :", web.re_findall("(\\d+),(\\d+) €", texte_))
  pour chaque x dans web.re_finditer("\\((.*?)\\)", texte_)
    print("  finditer :", x:group(1), x:start())
  suivant
  print("sub :", web.re_sub("\\d{4}-(\\d{2})-(\\d{2})", "\\2/\\1", texte_))
  print("sub + fonction :", web.re_sub("(\\d+),(\\d+) €", @EN_CENTIMES, texte_))
  print("split :", web.re_split("\\s*[,:]\\s*", "a , b:c,d"))
  locale motif = web.re_compile("^c-\\d+$", "i")
  print(motif, motif:match("C-12") <> nul, motif:fullmatch("C-12x"))
  print("escape :", web.re_escape("1+1=2 ?"))
retourner

fonction EN_CENTIMES(m)
  && reçoit l'objet Match : 27,00 € → 2700 c
retourner web.int(m:group(1) + m:group(2)) + " c"
