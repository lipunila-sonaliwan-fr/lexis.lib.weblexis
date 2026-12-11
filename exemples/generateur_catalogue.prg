&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Génération de catalogue.prg (liste des exemples + leur code source) à partir des fichiers ex_*.prg.
&& Galerie WebLexis : les fonctions de données de donnees.prg utilisées sont jointes au code.
&&   interface : bouton « Générer le catalogue »
&&   console   : wdlexisrt principal.prg --catalogue [dossier]

fonction FICHIERS_EXEMPLES()
retourner {{"ex_requetes.prg", "Requests : les bases"}, {"ex_avance.prg", "Requests : sessions, sécurité, flux"}, ;
           {"ex_outils.prg", "URL, JSON et expressions régulières"}, {"ex_soupe.prg", "BeautifulSoup : navigation et recherche"}, ;
           {"ex_soupe2.prg", "BeautifulSoup : CSS, modification, sorties"}, {"ex_scraping.prg", "Scraping : Requests + BeautifulSoup"}}

fonction CAT_LEX(s)
  && chaîne Lexis+ littérale : \ " tabulation et saut de ligne échappés
  s = remplacertexte(s, car(92), car(92) + car(92))
  s = remplacertexte(s, car(34), car(92) + car(34))
  s = remplacertexte(s, car(9), car(92) + "t")
  s = remplacertexte(s, car(10), car(92) + "n")
retourner car(34) + s + car(34)

fonction CAT_EST_MOT(c)
  && lettre, chiffre ou _ (équivalent de \w pour les identifiants)
  si c = nul ou c = ""
    retourner faux
  finsi
  locale k = code(c)
retourner (k >= 48 et k <= 57) ou (k >= 65 et k <= 90) ou (k >= 97 et k <= 122) ou k = 95 ou k > 127

fonction CAT_IDENT(l, prefixe)
  && identifiant qui suit le préfixe en début de ligne (« procedure EX_… »), sinon nul
  si non commencepar(l, prefixe)
    retourner nul
  finsi
  locale reste = droite(l, longueur(l) - longueur(prefixe))
  locale ident = ""
  pour chaque c dans caracteres(reste)
    si non CAT_EST_MOT(c)
      sortir
    finsi
    ident = ident + c
  suivant
  si ident = ""
    retourner nul
  finsi
retourner ident

fonction CAT_DEFINITION(l)
  && nom défini par une ligne « fonction NOM » ou « procedure NOM », sinon nul
retourner CAT_IDENT(l, "fonction ") ou CAT_IDENT(l, "procedure ")

fonction CAT_UTILISE(source_ex, nom)
  && vrai si le code cite @NOM (fin de mot) ou appelle NOM( (début de mot)
  locale depart = 1
  tantque vrai
    locale p = position("@" + nom, souschaine(source_ex, depart))
    si p = 0
      sortir
    finsi
    locale apres = souschaine(source_ex, depart + p + longueur(nom), 1)
    si non CAT_EST_MOT(apres)
      retourner vrai
    finsi
    depart = depart + p
  fintantque
  depart = 1
  tantque vrai
    locale p = position(nom + "(", souschaine(source_ex, depart))
    si p = 0
      sortir
    finsi
    locale ab = depart + p - 1
    locale avant = sisinon(ab > 1, souschaine(source_ex, ab - 1, 1), "")
    si non CAT_EST_MOT(avant)
      retourner vrai
    finsi
    depart = depart + p
  fintantque
retourner faux

fonction CAT_LIGNES(chemin)
  && lignes du fichier (fin de ligne \n ou \r\n)
  locale contenu = remplacertexte(fichier.lire(chemin), car(13) + car(10), car(10))
retourner decouper(contenu, car(10))

fonction GENERER_CATALOGUE(dossier)
  && écrit dossier/catalogue.prg ; renvoie {n, exemples = {{categorie, nom, titre, code}}}
  locale sortie = {"&& CC BY-NC-SA 4.0 - jean-marc " + car(34) + "jihem" + car(34) + " quere 2026", ;
                   "&& Fichier généré (bouton « Générer le catalogue » de la galerie) : ne pas modifier à la main.", "", ;
                   "fonction CATALOGUE()", "  locale c = {}"}
  locale trouves = {}
  pour chaque f dans FICHIERS_EXEMPLES()
    locale chemin = fichier.joindre(dossier, f[1])
    si non fichier.existe(chemin)
      erreur "fichier introuvable : " + chemin
    finsi
    locale cat = f[2]
    locale lg = CAT_LIGNES(chemin)
    locale i = 1
    tantque i <= #lg
      locale nom = CAT_IDENT(lg[i], "procedure EX_")
      si nom <> nul
        nom = "EX_" + nom
        locale j = i + 1
        tantque j <= #lg et rogner(lg[j]) <> "retourner"
          j += 1
        fintantque
        locale bloc = {}
        pour k = i a min(j, #lg)
          inserer(bloc, lg[k])
        suivant
        locale titre = nom
        si #bloc > 1 et commencepar(rogner(bloc[2]), "&&")
          titre = rogner(droite(rogner(bloc[2]), longueur(rogner(bloc[2])) - 2))
        finsi
        && fonctions auxiliaires utilisées par l'exemple (même fichier, puis donnees.prg)
        locale source_ex = joindre(bloc, car(10))
        locale aux = {}
        pour chaque lg2 dans {lg, CAT_LIGNES(fichier.joindre(dossier, "donnees.prg"))}
        GAL_AUX(source_ex, lg2, aux)
        suivant
        si #aux > 0
          source_ex = source_ex + car(10) + car(10) + joindre(aux, car(10) + car(10))
        finsi
        inserer(sortie, "  inserer(c, {categorie = " + CAT_LEX(cat) + ", nom = " + CAT_LEX(nom) + ", titre = " + CAT_LEX(titre) + ;
                        ", proc = @" + nom + ", code = " + CAT_LEX(source_ex) + "})")
        inserer(trouves, {categorie = cat, nom = nom, titre = titre, code = source_ex})
        i = j
      finsi
      i += 1
    fintantque
  suivant
  inserer(sortie, "retourner c")
  inserer(sortie, "")
  fichier.ecrire(fichier.joindre(dossier, "catalogue.prg"), joindre(sortie, car(10)))
retourner {n = #trouves, exemples = trouves}

fonction ACTUALISER_EXEMPLES(gen)
  && met à jour titres et code des exemples en mémoire ; renvoie les exemples nouveaux (à relancer)
  locale connus = {}
  pour chaque ex dans EXEMPLES
    connus[ex.nom] = ex
  suivant
  locale nouveaux = {}
  pour chaque g dans gen.exemples
    locale ex = connus[g.nom]
    si ex = nul
      inserer(nouveaux, g.nom)
    sinon
      ex.titre = g.titre
      ex.code = g.code
      ex.categorie = g.categorie
    finsi
  suivant
retourner nouveaux

procedure GAL_AUX(source_ex, lg, aux)
  && ajoute à aux le code des fonctions de lg appelées par l'exemple
  pour k = 1 a #lg
    locale nd = CAT_DEFINITION(lg[k])
    si nd <> nul et non commencepar(nd, "EX_") et CAT_UTILISE(source_ex, nd)
      locale e = k + 1
      tantque e <= #lg et non commencepar(rogner(lg[e]), "retourner")
        e += 1
      fintantque
      locale morceau = {}
      pour q = k a min(e, #lg)
        inserer(morceau, lg[q])
      suivant
      inserer(aux, joindre(morceau, car(10)))
    finsi
  suivant
retourner
