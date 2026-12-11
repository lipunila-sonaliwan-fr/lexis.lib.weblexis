&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : documents HTML FICTIFS utilisés par les exemples BeautifulSoup
&& (les autres exemples interrogent le serveur de test local : SERVEUR = "http://127.0.0.1:8765")

fonction DOC_LOIR()
  && le petit conte des trois sœurs (version française du document d'exemple de BeautifulSoup)
  locale doc = [[<html><head><title>L'histoire du Loir</title></head>
<body>
<p class="titre"><b>L'histoire du Loir</b></p>

<p class="histoire">Il était une fois trois petites sœurs ; elles s'appelaient
<a href="http://exemple.org/elsie" class="soeur" id="lien1">Elsie</a>,
<a href="http://exemple.org/lacie" class="soeur" id="lien2">Lacie</a> et
<a href="http://exemple.org/tillie" class="soeur" id="lien3">Tillie</a> ;
et elles vivaient au fond d'un puits.</p>

<p class="histoire">...</p>
</body></html>
]]
retourner doc

fonction DOC_ARTICLE()
  && un article de blog fictif : métadonnées, menu, script, style, commentaire, tableau
  locale doc = [[<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>Planter un tilleul &mdash; Carnet du jardin</title>
  <meta name="description" content="Choisir, planter et tailler un tilleul au jardin.">
  <meta name="author" content="Rose Jardinier">
  <meta property="og:title" content="Planter un tilleul">
  <meta property="og:image" content="/images/tilleul.jpg">
  <link rel="canonical" href="https://carnet.exemple/articles/tilleul">
  <link rel="stylesheet" href="/css/site.css">
  <style>body { font-family: serif; }</style>
  <script>var statistiques = {"pages": 3};</script>
</head>
<body>
  <nav class="menu"><a href="/">Accueil</a> | <a href="/articles/">Articles</a> | <a href="https://autre.exemple/partenaire">Partenaire</a></nav>
  <article id="principal" data-categorie="arbres">
    <h1>Planter un tilleul</h1>
    <p class="chapo">Le tilleul aime les sols <em>profonds</em> et <strong>frais</strong>.</p>
    <!-- TODO : ajouter des photos -->
    <h2>Calendrier</h2>
    <table class="calendrier">
      <tr><th>Mois</th><th>Travaux</th><th>Durée (h)</th></tr>
      <tr><td>Novembre</td><td>Plantation</td><td>3</td></tr>
      <tr><td>Mars</td><td>Paillage</td><td>1,5</td></tr>
      <tr><td>Juillet</td><td>Arrosage</td><td>0,5</td></tr>
    </table>
    <h2>Conseils</h2>
    <ul class="conseils">
      <li class="important">Creuser un trou deux fois plus large que la motte.</li>
      <li>Arroser abondamment&nbsp;la première année.</li>
      <li class="important rappel">Tailler en hiver, hors gel.</li>
    </ul>
    <p>Voir aussi <a href="/articles/erable">l'érable</a> et <a href="../articles/chene#taille">le chêne</a>.</p>
  </article>
  <footer><p>&copy; 2026 Carnet du jardin (site fictif)</p></footer>
  <script src="/js/app.js"></script>
</body>
</html>
]]
retourner doc

fonction CLE_UNIQUE(prefixe)
  && clef unique pour les points d'accès à compteur du serveur de test (/instable, /limite)
  COMPTEUR_CLES = (COMPTEUR_CLES ou 0) + 1
retourner prefixe + "-" + entier(horodatage() * 1000) + "-" + COMPTEUR_CLES

&& ---------------------------------------------------------------- petites aides communes aux exemples

fonction LIST_TEXTES(l)
  && textes (nettoyés) d'une liste de balises
  locale r = web.list()
  pour chaque x dans l
    inserer(r, x:get_text(" ", vrai))
  suivant
retourner r

fonction LIST_ATTR(l, nom)
  locale r = web.list()
  pour chaque x dans l
    inserer(r, x[nom])
  suivant
retourner r

fonction EST_COMMENTAIRE(s)
retourner web.type_noeud(s) = "Comment"
