```
   _._   
 o|- -|o This project is licensed under CC BY-NC-SA 4.0 international license.
  ( l )  http://sonaliwan.fr - SIRET 13033319800013
    =    Author: jean-marc "jihem" quere 2026          
```
> L'usage commercial n'est pas couvert par cette licence, contactez **metalab (at) sonaliwan.fr**.

![](weblexis.png)
# WebLexis — Requests et BeautifulSoup pour Lexis+

**WebLexis** est une bibliothèque Lexis+ (`weblexis.lxb`) qui reprend les interfaces de deux
bibliothèques Python :

- **[Requests](https://fr.python-requests.org)** : `get`, `post`… ; `Session` ; cookies ; authentification Basic, Digest ou
  personnalisée ; redirections ; délais ; nouvelles tentatives (`Retry`) ; envoi de fichiers ;
  lecture en flux ; gzip ; proxy HTTP ; adaptateur simulé pour les tests.
- **[BeautifulSoup](https://www.crummy.com/software/BeautifulSoup)** : analyse HTML / XML ; navigation ; `find` / `find_all` ; sélecteurs CSS
  `select` ; modification de l'arbre ; `prettify` et formateurs ; `SoupStrainer` ;
  `UnicodeDammit`.

Elle apporte aussi les outils dont un programme de collecte a besoin : `urllib.parse`
(`urljoin`, `urlencode`…), `json` et un module `re` (expressions régulières).

Tout est écrit en Lexis+, sans dépendance extérieure :

- le client HTTP/1.1 s'appuie sur les sockets TCP / TLS du paquet `réseau` ;
- l'analyseur HTML, le moteur de sélecteurs CSS, les expressions régulières, le JSON, MD5 et
  base64 sont implémentés dans la bibliothèque (environ 10 000 lignes) ;
- `web.serveur_test()` démarre un serveur HTTP de test local, à la manière de httpbin.org, avec
  un site et une API fictifs pour s'exercer sans réseau.

La galerie `exemples-weblexis` présente 65 exemples commentés, avec leur résultat.

---

## Démarrage

1. Copier `distribution/lib/weblexis.lxb` dans le dossier `lib/` de votre projet.
2. Dans le programme :

```lexis
web = paquet("weblexis")

r = web.get("https://exemple.org/api/livres", {params = {page = 2}, timeout = 5})
r:raise_for_status()
web.print(r.status_code, r.headers["Content-Type"])
pour chaque livre dans r:json().livres
  web.print(livre.titre, livre.prix)
suivant

soupe = web.BeautifulSoup(web.get("https://exemple.org/").text, "html.parser")
web.print(soupe.title.string)
pour chaque a dans soupe:select("article h2 a")
  web.print(a:get_text(nul, vrai), web.urljoin("https://exemple.org/", a["href"]))
suivant
```

### Sans réseau : le serveur de test

```lexis
web = paquet("weblexis")
SERVEUR = web.serveur_test()          && « http://127.0.0.1:8765 » (port suivant s'il est pris)
r = web.get(SERVEUR + "/get", {params = {q = "thé"}})
web.pprint(r:json())
web.arreter_serveur_test()            && à appeler avant la fin du programme
```

```
{'args': {'q': 'thé'},
 'headers': {'Accept': '*/*',
             'Accept-Encoding': 'gzip, deflate',
             'Connection': 'keep-alive',
             'Host': '127.0.0.1:8765',
             'User-Agent': 'python-requests/2.32.3 (weblexis 1.0)'},
 'origin': '127.0.0.1',
 'url': 'http://127.0.0.1:8765/get?q=th%C3%A9'}
```

Le serveur tourne dans un fil d'exécution et traite une connexion à la fois. Il propose les points
d'accès de httpbin et un site fictif, la « Librairie des Tilleuls » :

- **Points d'accès httpbin** :
  - échos : `/get`, `/post`, `/put`, `/patch`, `/delete`, `/anything`, `/headers`, `/ip`,
    `/user-agent` ;
  - statuts et redirections : `/status/<code>`, `/redirect/<n>`, `/redirect-to?url=` ;
  - cookies : `/cookies`, `/cookies/set`, `/cookies/delete` ;
  - authentification : `/basic-auth/<u>/<p>`, `/digest-auth/auth/<u>/<p>[/SHA-256]`, `/bearer` ;
  - contenus : `/gzip`, `/deflate`, `/stream/<n>`, `/bytes/<n>`, `/delay/<s>`, `/json`, `/html`,
    `/xml`, `/image/png`, `/encoding/utf8`, `/encoding/latin1` ;
  - en-têtes et cache : `/response-headers`, `/etag/<e>`, `/cache` ;
  - divers : `/links/<n>/<i>`, `/robots.txt` ;
  - nouvelles tentatives : `/instable/<clef>` (503 deux fois puis 200), `/limite/<clef>`
    (429 + Retry-After).
- **Site** (`/librairie/`) :
  - accueil, catalogue paginé (`?page=`, `?genre=`), fiches de livre (JSON-LD, tableau, avis),
    pages d'auteur et recherche ;
  - connexion avec jeton CSRF et cookie de session (`lecteur` / `tilleul`), puis page de compte ;
  - flux RSS (`flux.rss`) et plan du site XML (`plan.xml`).
- **API** (`/api/`) :
  - `livres` paginés, avec les en-têtes `Link` et `X-Total-Count` ;
  - `livres/<id>` en GET / PUT / PATCH / DELETE, avec jeton Bearer pour les modifications ;
  - création par POST (201 + Location) ; erreurs 404 et 422 ;
  - `jeton` en OAuth2 « client credentials » (`galerie` / `s3cr3t`).

Les modifications ne sont pas conservées, si bien que les résultats restent reproductibles. Le
serveur accepte aussi les requêtes de proxy en forme absolue.

---

## Passer de Python à WebLexis

| Python | WebLexis (Lexis+) |
| --- | --- |
| `import requests` · `from bs4 import BeautifulSoup` | `web = paquet("weblexis")` |
| `requests.get(url, params={"q": "x"}, timeout=5)` | `web.get(url, {params = {q = "x"}, timeout = 5})` |
| `requests.post(url, data={...})` / `json={...}` | `web.post(url, {data = {…}})` / `{json = {…}}` (ou `web.post(url, {…})` : 2e argument = data) |
| `requests.Session()` · `requests.Request(...)` | `web.Session_()` · `web.Request_(...)` (voir les remarques) |
| `r.status_code`, `r.headers["x"]`, `r.json()` | `r.status_code`, `r.headers["x"]`, `r:json()` (propriétés : point ; méthodes : deux-points) |
| `BeautifulSoup(html, "html.parser")` | `web.BeautifulSoup(html, "html.parser")` |
| `soup.title.string`, `soup.p["class"]` | identique |
| `soup.find_all("a", class_="x", limit=2)` | `soupe:find_all("a", {class_ = "x", limit = 2})` |
| `soup.find("div", attrs={"data-id": "3"})` | `soupe:find("div", {["data-id"] = "3"})` |
| `soup.find_all(string=re.compile("x"))` | `soupe:find_all({string = web.re_compile("x")})` |
| `soup.select("ul > li:nth-of-type(2)")` | identique, avec `:` : `soupe:select("ul > li:nth-of-type(2)")` |
| `for a in soup("a"):` | `pour chaque a dans soupe("a")` |
| `del tag["href"]` | `tag["href"] = nul` |
| `tag.contents[0]` | `tag.contents[1]` (listes Lexis+ à partir de 1) |
| `None` | `NONE` (globale) ; `web.isnone(v)` |
| `lambda`, fonction de filtre | une fonction Lexis+ passée par `@NOM` |
| `try: … except requests.Timeout as e:` | `essayer … capturer e … si e:est("Timeout")` |
| `print(x)`, `pprint(x)`, `repr(x)` | `web.print(x)`, `web.pprint(x)`, `web.repr(x)` |

**Remarques**

- **Options.** Les mots-clés Python forment une table en dernier argument :
  `{params = …, headers = …, timeout = …}`.
- **Clefs écrites sans crochets.** Lexis+ met en capitales les clefs écrites sans crochets
  (`{page = 2}` donne la clef `PAGE`). WebLexis les remet en minuscules dans `params`, `data`,
  `json`, `cookies`, `files` et `dumps`, et en Casse-De-Titre dans `headers` (`{accept = …}`
  devient `Accept`, `{x_trace = …}` devient `X-Trace`). Pour une clef réellement en capitales,
  utilisez une liste de paires : `{params = {{"ID", 5}}}`.
- **Noms en conflit.** Les noms de Lexis+ ignorent la casse : `Session` et `Request`
  entreraient en conflit avec la table `SESSION` et la fonction `requête()` de Lexis+. D'où
  `web.Session_()` et `web.Request_()`.
- **Dictionnaires JSON.** Leurs clefs restent exactes. L'accès par point ignore la casse
  (`d.access_token`), l'accès par crochets est exact (`d["access_token"]`).
- **Positions.** `tag:insert(position, x)` et `tag:index(x)` comptent à partir de 0, comme en
  Python. Les listes (`contents`, résultats de `find_all`…) commencent à 1.
- **Attributs et balises enfants.** `tag["…"]` (clef en minuscules) donne l'attribut, et `tag.b`
  la première balise `<b>` descendante. Pour une balise dont le nom est aussi celui d'une
  méthode (`select`…), utilisez `tag:find("select")`.
- **Exceptions.** Les exceptions sont des objets : `e.type`, `e.message`, `e.response`,
  `e:est("RequestException")`, `e:mro()`. Une exception non capturée s'affiche « table: 0x… » :
  capturez-la et affichez `web.exception_texte(e)`.
- **`web.print`.** Il affiche comme Python (`None`, `True`, `'texte'` dans les listes,
  `<Response [200]>`, balises en HTML) et accepte jusqu'à 12 valeurs. `web.capture_debut()` et
  `web.capture_fin()` récupèrent la sortie en texte.

---

## Référence — Requests

### Fonctions

| Fonction | Rôle |
| --- | --- |
| `get(url, [params], [options])`, `post(url, [data], [options])`, `put`, `patch`, `delete(url, [options])`, `head(url, [options])` (sans suivre les redirections), `options(url, [options])`, `request(méthode, url, [options])` | requête ; renvoie une `Response` |
| `Session_()` | session : en-têtes, cookies, auth, paramètres, proxies, crochets et connexions partagés |
| `Request_(méthode, url, [options])`, `r:prepare()` | requête à préparer (`PreparedRequest`) |
| `HTTPBasicAuth(u, p)`, `HTTPDigestAuth(u, p)`, `HTTPProxyAuth(u, p)`, `tuple(u, p)`, ou une procédure `F(prep)` | authentification |
| `HTTPAdapter({max_retries})`, `Retry(total, {backoff_factor, status_forcelist, allowed_methods, raise_on_status, respect_retry_after_header, connect, read, status})` | nouvelles tentatives |
| `MockAdapter()` → `m:get(url, spec)`, `m:post`, `m:register(méthode, url, spec)` | réponses simulées (`spec` : `{status_code, json, text, content, headers, cookies, reason, exc}`, une liste de specs successives ou une procédure `F(requête)`) ; `m.call_count`, `m.last_request`, `m.request_history` |
| `codes()` | `codes().ok`, `codes().not_found`, `codes().teapot`… |
| `RequestsCookieJar()`, `cookiejar_from_dict(d)`, `dict_from_cookiejar(jar)`, `add_dict_to_cookiejar`, `create_cookie(nom, valeur, {domain, path, expires, secure})` | cookies |
| `CaseInsensitiveDict(d)` | dictionnaire insensible à la casse (en-têtes) |
| `open(chemin)` | fichier à envoyer dans `files` |
| `serveur_test([port])`, `arreter_serveur_test([port])` | serveur de test local |

**Options d'une requête** :

| Option | Rôle |
| --- | --- |
| `params` | dictionnaire, liste de paires ou texte ; valeurs multiples par une liste ; `NONE` ignoré |
| `data` | dictionnaire (formulaire), liste de paires ou texte brut |
| `json` | valeur envoyée en JSON |
| `headers`, `cookies` | dictionnaire, ou boîte à cookies (`cookies`) |
| `files` | `{champ = contenu}` ou `{champ = {"nom.csv", contenu, "text/csv", {en-têtes}}}` ou `web.open(chemin)` |
| `auth` | voir le tableau des fonctions |
| `timeout` | secondes, ou `tuple(connexion, lecture)` |
| `allow_redirects` | vrai par défaut (faux pour `head`) |
| `proxies` | `{http = "http://hôte:port"}` ; identifiants possibles dans l'URL |
| `hooks` | `{response = @F}` ou une liste de procédures |
| `stream` | lecture différée du corps |
| `verify`, `cert` | acceptés ; voir les limites |

### Response

| Élément | Rôle |
| --- | --- |
| propriétés | `status_code`, `ok`, `reason`, `url`, `headers`, `content` (octets), `text` (décodé), `encoding` (modifiable), `apparent_encoding`, `cookies`, `history`, `elapsed` (`:total_seconds()`), `request`, `links` (en-tête Link), `is_redirect`, `is_permanent_redirect`, `next`, `raw` (`:read(n)`, `.closed`), `connection` |
| méthodes | `json()`, `raise_for_status()`, `iter_content(taille, decode_unicode)`, `iter_lines()` (des listes), `close()` |

### Session

| Élément | Rôle |
| --- | --- |
| méthodes | `get`, `post`, `put`, `patch`, `delete`, `head`, `options`, `request`, `send(prep, {timeout, stream, allow_redirects, proxies})`, `prepare_request(req)`, `mount(préfixe, adaptateur)`, `get_adapter(url)`, `close()` |
| propriétés modifiables | `headers`, `cookies`, `auth`, `params`, `proxies`, `hooks`, `verify`, `cert`, `stream`, `max_redirects`, `trust_env`, `adapters` |

### Comportements repris de Requests

- **Redirections** 301, 302, 303, 307 et 308 :
  - POST devient GET pour 301, 302 et 303 ; le corps est conservé pour 307 et 308 ;
  - les cookies suivent ;
  - `Authorization` est retiré si l'hôte change ;
  - `TooManyRedirects` au-delà de `max_redirects` (30).
- **Cookies** :
  - domaines et chemins ;
  - `Expires` et `Max-Age` ;
  - `Secure` ;
  - plusieurs `Set-Cookie` dans une même réponse.
- **Décodage du texte** :
  - `charset` de Content-Type ;
  - `ISO-8859-1` pour du `text/*` sans charset ;
  - `utf-8` pour du JSON ;
  - à défaut, détection (`ascii`, `utf-8` ou `Windows-1252`).
- **Corps de réponse** : `Content-Length`, `chunked` ou lecture jusqu'à la fermeture ; gzip et
  deflate ; connexions réutilisées (keep-alive).
- **Exceptions** :
  - `RequestException`, dont dérivent :
    - `HTTPError` ;
    - `ConnectionError` (`ProxyError`, `SSLError`, `ConnectTimeout`) ;
    - `Timeout` (`ConnectTimeout`, `ReadTimeout`) ;
    - `TooManyRedirects` ;
    - `MissingSchema`, `InvalidSchema`, `InvalidURL` ;
    - `ChunkedEncodingError`, `ContentDecodingError`, `StreamConsumedError` ;
    - `RetryError` ;
    - `JSONDecodeError`, `NoMockAddress`.
  - Les messages suivent le format de Requests, par exemple
    `404 Client Error: Not Found for url: …`.

---

## Référence — BeautifulSoup

### Créer et analyser

```lexis
soupe = web.BeautifulSoup(html, "html.parser")       && ou "lxml", "html5lib", "xml"
soupe = web.BeautifulSoup(r.content, "html.parser", {from_encoding = "windows-1252", parse_only = web.SoupStrainer("a")})
```

| Analyseur | Comportement |
| --- | --- |
| `"html.parser"` (défaut) | comme celui de Python : aucune balise ajoutée, balises non fermées imbriquées, `<br>` vides, entités et `&#147;` (Windows-1252), `script` / `style` bruts, textes faits d'espaces réduits à `\n` ou à une espace, comme BeautifulSoup |
| `"lxml"`, `"html5lib"` | `html`, `head` et `body` ajoutés, fermetures implicites (`p`, `li`, `dt` / `dd`, `tr` / `td`, `option`…) : une approximation des deux analyseurs |
| `"xml"` (`"lxml-xml"`) | casse conservée, `<a/>` vides, préfixes (`dc:creator` : `name` = `creator`, `prefix` = `dc`), CDATA lues comme du texte, déclaration `<?xml …?>` en tête de la sortie |

Si on lui donne des octets, `BeautifulSoup` détecte l'encodage dans cet ordre : UTF-8, puis le
`<meta charset>` ou la déclaration XML, puis Windows-1252. Le résultat est dans
`soupe.original_encoding`. `web.UnicodeDammit(octets, [encodages])` fait la même détection et
donne `unicode_markup` et `original_encoding`.

### Naviguer

| Élément | Rôle |
| --- | --- |
| propriétés | `name` (modifiable), `attrs` (modifiable), `contents`, `children`, `descendants`, `parent`, `parents`, `next_sibling`, `previous_sibling`, `next_siblings`, `previous_siblings`, `next_element`, `previous_element`, `next_elements`, `previous_elements`, `string` (modifiable), `strings`, `stripped_strings`, `text`, `prefix`, `sourceline`, `sourcepos`, `is_empty_element`, `hidden`, `decomposed` |
| méthodes | `get_text(séparateur, strip)` ou `get_text({separator, strip, types})`, `get(attr, défaut)`, `has_attr`, `get_attribute_list` |
| balises enfants | `tag.b` : première balise `<b>` descendante, comme en Python |
| types | `web.type_noeud(x)` : `Tag`, `BeautifulSoup`, `NavigableString`, `Comment`, `CData`, `Doctype`, `Script`, `Stylesheet`… ou `NoneType` |

### Chercher

| Élément | Rôle |
| --- | --- |
| méthodes | `find_all` / `find` (alias `findAll`, `findChild`…), `find_parent(s)`, `find_next_sibling(s)`, `find_previous_sibling(s)`, `find_next`, `find_all_next`, `find_previous`, `find_all_previous` ; `tag("a")` équivaut à `tag:find_all("a")` |
| filtres | texte exact, liste, `vrai`, expression régulière (`web.re_compile`), procédure ; sur le nom, chaque attribut (`{href = vrai}`, `{["data-id"] = "3"}`, `{class_ = "x"}`, 2e argument texte = classe), `string` / `text`, `limit`, `recursive` |
| classes | une valeur multiple (`class`, `rel`…) correspond si l'un des mots ou la valeur entière correspond |

### Sélecteurs CSS (`select`, `select_one`, `tag.css`)

| Élément | Syntaxe |
| --- | --- |
| sélecteurs simples | `type`, `*`, `#id`, `.classe`, `ns\|type` |
| attributs | `[a]`, `[a=v]`, `~=`, `\|=`, `^=`, `$=`, `*=`, `!=`, drapeau ` i` |
| combinateurs | descendant, `>`, `+`, `~`, listes `a, b` |
| position | `:first-child`, `:last-child`, `:only-child`, `:nth-child(an+b [of S])`, `:nth-last-child`, `:first-of-type`, `:last-of-type`, `:only-of-type`, `:nth-of-type`, `:nth-last-of-type` |
| logique | `:not()`, `:is()` / `:matches()` / `:any()`, `:where()`, `:has(> x, + y, ~ z)` |
| état et document | `:empty`, `:root`, `:scope`, `:checked`, `:disabled`, `:enabled`, `:required`, `:optional`, `:link`, `:any-link`, `:read-only`, `:read-write`, `:placeholder-shown`, `:lang()` |
| texte | `:-soup-contains("texte", …)`, `:-soup-contains-own()`, `:contains()` |
| objet `tag.css` | `select(sel, limite)`, `select_one`, `match`, `filter`, `closest`, `escape` |

Une erreur de syntaxe lève `SelectorSyntaxError`.

### Modifier

| Élément | Rôle |
| --- | --- |
| attributs | `tag["a"] = v`, `tag["a"] = nul` (suppression) |
| contenu | `tag.string = "…"`, `tag.name = "…"`, `append`, `extend`, `insert(pos, x)`, `insert_before`, `insert_after` |
| déplacer, retirer | `replace_with`, `wrap`, `unwrap`, `extract`, `decompose`, `clear`, `smooth` |
| créer | `soupe:new_tag(nom, {attr = …, string = …})`, `soupe:new_string(texte, "Comment")`, `web.NavigableString`, `web.Comment`, `web.CData`, `web.Doctype` |
| copier, comparer | `web.copy(tag)` (copie profonde), `tag:egal(autre)` |

### Sorties

| Élément | Rôle |
| --- | --- |
| texte HTML | `web.str(tag)` ou `web.print(tag)`, `tag:decode()`, `tag:decode_contents()`, `tag:encode("utf-8")` |
| mise en page | `tag:prettify()` (une balise par ligne, retrait d'une espace) |
| formateurs | `"minimal"` (défaut : `&amp; &lt; &gt;`), `"html"` (entités nommées : `&eacute;`…), `"html5"` (`<br>` et attributs booléens), `faux` (aucun) ; `web.HTMLFormatter({indent = 4, entity_substitution = @F, void_element_close_prefix, empty_attributes_are_booleans})` |
| attributs | triés à la sortie, guillemets simples si la valeur contient des guillemets doubles, `script` et `style` jamais échappés |

---

## Référence — outils

| Domaine | Fonctions |
| --- | --- |
| `urllib.parse` | `urlparse` / `urlsplit` (`scheme netloc path params query fragment hostname port username password`, `:geturl()`, `:_replace({…})`), `urlunparse`, `urlunsplit`, `urljoin`, `urldefrag`, `urlencode(d, {doseq, safe, quote_via})`, `quote(s, safe)`, `quote_plus`, `unquote`, `unquote_plus`, `parse_qs(qs, {keep_blank_values})`, `parse_qsl`, `requote_uri`, `parse_header_links` |
| `json` | `dumps(v, {indent, sort_keys, ensure_ascii, separators})`, `loads(texte)` (objets → dictionnaires, `null` → `NONE`, `JSONDecodeError`) |
| `re` | `re_compile(motif, "ims")` → `search`, `match`, `fullmatch`, `findall`, `finditer`, `sub`, `subn`, `split`, `pattern`, `groups`, `groupindex` ; `re_search`, `re_match`, `re_fullmatch`, `re_findall`, `re_finditer`, `re_sub(motif, remplacement \| @F, texte)`, `re_subn`, `re_split`, `re_escape` ; objet Match : `group(n \| nom)`, `groups`, `groupdict`, `start`, `end`, `span`, `m[1]` |
| syntaxe des motifs | `. ^ $ * + ? {m,n}`, quantificateurs paresseux, `( )`, `(?: )`, `(?P<nom> )`, `(?= )`, `(?! )`, `(?<= )`, `(?<! )`, `[ ]`, `\d \w \s \b \A \Z`, références `\1`, drapeaux `(?i)`, `(?m)`, `(?s)` |
| Python | `print`, `pprint`, `pformat`, `repr`, `str`, `dict`, `list`, `tuple`, `len`, `int`, `float`, `sorted`, `enumerate`, `dict_keys`, `dict_values`, `dict_items`, `ljust`, `rjust`, `strip`, `encode(texte, enc)`, `decode(octets, enc)`, `isinstance(e, "Timeout")`, `isnone` |
| divers | `b64encode`, `b64decode`, `md5`, `sha256`, `gzip`, `gunzip`, `formatdate(t)` / `parsedate(texte)` (dates HTTP), `date_iso(t)`, `exception_texte(e)`, `version()` |

---

## Organisation des sources

| Fichier | Contenu |
| --- | --- |
| `principal.prg` | en-tête, version, globale `NONE` |
| `noyau.prg` | objets à métatables, affichage façon Python, CaseInsensitiveDict, encodages, base64, MD5, dates HTTP |
| `json.prg`, `url.prg`, `regex.prg`, `re.prg` | JSON, urllib.parse, moteur d'expressions régulières et module `re` |
| `exceptions.prg` | hiérarchie des exceptions |
| `http.prg` | transport HTTP/1.1 sur sockets (TLS, keep-alive, chunked, gzip, proxy, flux) |
| `cookies.prg` | boîte à cookies, Set-Cookie, en-tête Cookie |
| `requetes.prg` | Request, PreparedRequest, Session, Response, authentification, Retry, adaptateurs |
| `mock.prg` | adaptateur simulé |
| `serveur.prg`, `site.prg` | serveur de test et site / API fictifs |
| `entites.prg` | entités HTML5 |
| `analyse.prg` | analyse HTML / XML et construction de l'arbre |
| `soupe.prg`, `sortie.prg`, `css.prg` | API BeautifulSoup, sorties et formateurs, sélecteurs CSS |
| `methodes.prg`, `bs_methodes.prg` | tables des méthodes et propriétés |

Pour régénérer la bibliothèque : `wdlexisgen weblexis --type=bibliotheque-lexis`, qui produit
`distribution/lib/weblexis.lxb`.

## Limites connues

- **Protocoles.** HTTP/1.1 seulement : ni HTTP/2, ni Brotli, ni SOCKS. Le HTTPS passe par le TLS
  du paquet `réseau`, qui vérifie toujours les certificats : `verify = faux` et `cert` sont
  acceptés mais sans effet. Un proxy est utilisable pour les URL `http://` ; pour `https://`, il
  faudrait le tunnel `CONNECT`, qui n'est pas pris en charge (`ProxyError`). Le HTTPS a été vérifié
  contre un serveur TLS local : avec un certificat reconnu par le système, la requête aboutit ;
  avec un certificat refusé, on obtient `SSLError`. Il n'a pas été testé contre des sites
  réels : l'environnement de développement n'avait pas d'accès à Internet.
- **Flux.** `iter_content` et `iter_lines` renvoient des listes, pas des générateurs. Pour lire
  au fil de l'eau, utilisez `r.raw:read(n)`.
- **Exceptions non capturées.** Lexis+ affiche alors « table: 0x… » ; voir la remarque sur
  `web.exception_texte(e)`.
- **Analyseurs.** `"lxml"` et `"html5lib"` sont des approximations : pas de `tbody` ajouté, ni
  d'algorithme complet d'adoption des balises mal imbriquées. Pas de XPath.
- **Performances.** Tout est interprété : l'analyse prend environ 1 seconde pour 100 Ko de HTML.
  Le serveur de test traite une connexion à la fois. Après une requête interrompue par un délai,
  il finit la précédente avant de répondre à la suivante.
- **Nombres.** Lexis+ ne distingue pas les entiers des décimaux : `27.0` s'affiche `27` dans le
  JSON.

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](../buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
