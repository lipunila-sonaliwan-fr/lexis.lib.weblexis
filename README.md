```
   _._   
 o|- -|o This project is licensed under CC BY-NC-SA 4.0 international license.
  ( l )  http://sonaliwan.fr - SIRET 13033319800013
    =    Author: jean-marc "jihem" quere 2026          
```
> L'usage commercial n'est pas couvert par cette licence, contactez **metalab (at) sonaliwan.fr**.

![](galerie.png)
# Galerie WebLexis — 65 exemples Requests et BeautifulSoup en Lexis+

Application graphique Lexis+ qui présente la bibliothèque **weblexis**. À gauche se trouve la
liste des exemples. À droite, en haut, le résultat affiché ; en bas, le **code source** de
l'exemple et des petites fonctions qu'il utilise.

Au démarrage, la galerie lance le **serveur de test local** de weblexis
(`http://127.0.0.1:8765`, ou le port libre suivant). Il propose des points d'accès à la manière
de httpbin.org, ainsi qu'un site et une API **fictifs** : la « Librairie des Tilleuls », dont les
livres, auteurs, prix et comptes sont inventés. Tous les exemples fonctionnent donc sans
Internet, avec des résultats reproductibles. Seul `EX_INTERNET` tente une vraie requête vers
httpbin.org, et l'indique s'il n'y a pas de réseau.

## Utilisation

- **Interface** : ouvrir le projet dans l'atelier, ou lancer `wdlexisrt principal.prg`.
  - *Filtrer* cherche dans les titres et dans le code (`session`, `cookies`, `select`,
    `find_all`…).
  - *Réexécuter* relance l'exemple.
  - *Enregistrer le résultat…* écrit la sortie texte.
  - *Exporter toute la galerie…* produit `index.html` et un fichier `.txt` par exemple.
  - *Générer le catalogue* relit les fichiers `ex_*.prg` et réécrit `catalogue.prg`.
- **Console** :
  - `wdlexisrt principal.prg --generer dossier [EX_…]` exporte toute la galerie, ou seulement
    les exemples nommés ;
  - `wdlexisrt principal.prg --exemple EX_CONNEXION` exécute un exemple dans le terminal ;
  - `wdlexisrt principal.prg --voir EX_CSS_AVANCE` ouvre la galerie sur un exemple ;
  - `wdlexisrt principal.prg --catalogue [dossier]` régénère `catalogue.prg`.

Le dossier `apercus/` contient le résultat de tous les exemples (`index.html`).

## Les exemples

| Catégorie | Exemples |
| --- | --- |
| Requests : les bases | GET et lecture de la réponse, paramètres d'URL, POST de formulaire et JSON, PUT / PATCH / DELETE / HEAD / OPTIONS, en-têtes et CaseInsensitiveDict, objet Response, codes de statut et `raise_for_status`, exceptions et leur hiérarchie, délais, redirections, cookies, Request / PreparedRequest |
| Requests : sessions, sécurité, flux | Session, authentification Basic, Digest, jeton OAuth2 + Bearer personnalisé, envoi de fichiers, téléchargement en flux, lignes en flux (chunked), gzip / deflate, encodages, pagination par l'en-tête Link, API REST complète, nouvelles tentatives (`Retry`), limitation de débit (429), crochets, MockAdapter, cache conditionnel (ETag, 304), proxy, requête sur Internet |
| URL, JSON et expressions régulières | `urlparse`, `urljoin`, `quote` / `urlencode` / `parse_qs`, `json.dumps` / `loads`, module `re` |
| BeautifulSoup : navigation et recherche | premiers pas, `get_text`, enfants, parents et frères, `find_all` sous toutes ses formes, filtres par procédure, `find_parent` / `find_next`…, attributs, types de chaînes et entités |
| BeautifulSoup : CSS, modification, sorties | sélecteurs CSS simples et avancés (`:has`, `:nth-child`, `:-soup-contains`…), modifier l'arbre, supprimer et restructurer, `prettify` et formateurs, comparaison des analyseurs, XML (RSS, sitemap), SoupStrainer, UnicodeDammit, tableau HTML en dictionnaires |
| Scraping : Requests + BeautifulSoup | catalogue paginé, fiche produit (JSON-LD, tableau, avis), connexion avec jeton CSRF et page privée, collecte de liens, métadonnées (Open Graph, canonique), texte nettoyé, analyse et envoi d'un formulaire, recherche, RSS vers JSON, API + pages HTML |

Chaque exemple est une procédure `EX_…` qui utilise la globale `web` (la bibliothèque), la
globale `SERVEUR` (l'adresse du serveur de test) et `print(…)` :

```lexis
procedure EX_CONNEXION
  && Se connecter : lire le jeton CSRF du formulaire, envoyer identifiants, cookie de session, page privée
  locale s = web.Session_()
  locale r = s:get(SERVEUR + "/librairie/compte")
  print("sans connexion → redirigé vers", web.urlparse(r.url).path)
  locale soupe = web.BeautifulSoup(r.text, "html.parser")
  locale form = soupe:find("form", {id = "connexion"})
  locale champs = web.dict()
  pour chaque entree dans form:find_all("input")
    champs[entree["name"]] = entree:get("value", "")
  suivant
  champs["identifiant"] = "lecteur"
  champs["motdepasse"] = "tilleul"
  r = s:post(web.urljoin(r.url, form["action"]), {data = champs})
  …
retourner
```

```
sans connexion → redirigé vers /librairie/connexion
champs du formulaire : ['csrf_token', 'identifiant', 'motdepasse', 'retour'] | jeton : csrf-9ebf4dbf9a1b
après POST : 200 /librairie/compte | historique : [<Response [303]>]
cookies de session : ['visite', 'session']
Bonjour, lecteur
   ['C-1042', '2026-01-14', 'Le Phare des Brumes', '21,90\xa0€', 'Livrée']
   …
```

## Ajouter un exemple

1. Écrire une procédure `EX_MON_EXEMPLE` dans l'un des fichiers `ex_*.prg`. Sa première ligne
   de commentaire `&& …` devient son titre. N'y mettez pas de `retourner` intermédiaire : le
   catalogue s'arrête au premier.
2. Cliquer sur *Générer le catalogue*. On peut aussi lancer `--catalogue` en console.
3. Relancer la galerie.

## Fichiers

| Fichier | Rôle |
| --- | --- |
| `principal.prg` | interface, export, mode console, démarrage et arrêt du serveur de test |
| `ex_*.prg` | les 65 exemples |
| `donnees.prg` | documents HTML fictifs et petites fonctions communes aux exemples |
| `catalogue.prg` | liste des exemples et leur code (généré) |
| `generateur_catalogue.prg` | génération du catalogue en Lexis+ |
| `lib/weblexis.lxb` | la bibliothèque |

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
