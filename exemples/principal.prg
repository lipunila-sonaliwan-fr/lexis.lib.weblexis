&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Galerie WebLexis : exemples commentés de la bibliothèque weblexis (Requests et BeautifulSoup pour Lexis+)
&&
&&   interface : liste des exemples, résultat affiché, code source
&&   console   : wdlexisrt principal.prg --generer <dossier> [EX_…]   → résultats (.txt) et index.html
&&               wdlexisrt principal.prg --exemple EX_GET              → exécute un exemple dans le terminal
&&               wdlexisrt principal.prg --catalogue [dossier]         → regénère catalogue.prg
&&               wdlexisrt principal.prg --voir EX_CONNEXION           → ouvre la galerie sur cet exemple
&& Les exemples interrogent le serveur de test local de weblexis (http://127.0.0.1:8765), lancé au démarrage :
&& un site et une API fictifs (« Librairie des Tilleuls ») et des points d'accès à la manière de httpbin.org.

web = paquet("weblexis")
EXEMPLES = CATALOGUE()
GAL = {}
SERVEUR = web.serveur_test(8765)

si #système.args >= 2 et système.args[1] = "--generer"
  GENERER(système.args[2])
sinonsi #système.args >= 2 et système.args[1] = "--exemple"
  pour chaque ex dans EXEMPLES
    si ex.nom = majuscule(système.args[2])
      essayer
        ex.proc()
      capturer e
        ? "Erreur :", web.exception_texte(e)
      finessayer
    finsi
  suivant
sinonsi #système.args >= 1 et système.args[1] = "--catalogue"
  locale dossier_cat = sisinon(#système.args >= 2, système.args[2], système.dossierprogramme())
  locale gen = GENERER_CATALOGUE(dossier_cat)
  ? gen.n, "exemples →", fichier.joindre(dossier_cat, "catalogue.prg")
sinonsi #système.args >= 2 et système.args[1] = "--voir"
  GALERIE(majuscule(système.args[2]))
sinon
  GALERIE()
finsi
web.arreter_serveur_test()

procedure PRINT(a, b, c, d, e, f, g, h, i, j, k, l)
  && print() de Python : str() de chaque valeur (capturé par la galerie)
  web.print(a, b, c, d, e, f, g, h, i, j, k, l)
retourner

procedure PPRINT(v)
  && pprint.pprint : dictionnaires et listes, clefs triées, une entrée par ligne au-delà de 80 colonnes
  web.pprint(v)
retourner

&& ---------------------------------------------------------------- exécution d'un exemple

fonction EXECUTER_EXEMPLE(ex)
  && exécute un exemple ; renvoie {texte, erreur}
  web.capture_debut()
  locale err = nul
  essayer
    ex.proc()
  capturer e
    err = web.exception_texte(e)
  finessayer
  locale txt = web.capture_fin()
  si err <> nul
    txt = txt + sisinon(txt = "", "", car(10) + car(10)) + "Erreur : " + err
  finsi
retourner {texte = txt, erreur = err}

procedure GENERER(dossier)
  fichier.creerdossier(dossier)
  locale filtre = {}, filtre_actif = faux
  pour i = 3 a #système.args
    filtre[majuscule(système.args[i])] = vrai
    filtre_actif = vrai
  suivant
  locale page = "<!doctype html><meta charset=utf-8><title>Galerie WebLexis</title>" + ;
                "<style>body{font-family:sans-serif;margin:24px;background:#f6f7f9;color:#1f2937}section{background:#fff;border:1px solid #e5e7eb;border-radius:6px;margin:14px 0;padding:12px 16px}" + ;
                "pre{background:#f8fafc;padding:10px;overflow:auto;font-size:12px}h2{font-size:16px;margin:4px 0}small{color:#6b7280}details{margin-top:6px}</style>" + ;
                "<h1>Galerie WebLexis</h1><p>Requests et BeautifulSoup pour Lexis+ — résultats de tous les exemples (serveur de test local, données fictives).</p>"
  locale ok = 0, ko = 0
  pour chaque ex dans EXEMPLES
    si non filtre_actif ou filtre[ex.nom] = vrai
      locale t0 = système.horloge()
      locale r = EXECUTER_EXEMPLE(ex)
      locale nomf = minuscule(ex.nom)
      fichier.ecrire(fichier.joindre(dossier, nomf + ".txt"), r.texte)
      si r.erreur = nul
        ok += 1
        ? "ok   ", ex.nom, chaine(système.horloge() - t0, 1, 2) + " s"
      sinon
        ko += 1
        ? "ERREUR", ex.nom, ":", r.erreur
      finsi
      page += "<section><h2>" + html(ex.titre) + "</h2><small>" + html(ex.categorie) + " · " + ex.nom + "</small><pre>" + html(r.texte) + "</pre><details><summary>Code</summary><pre>" + html(ex.code) + "</pre></details></section>"
    finsi
  suivant
  fichier.ecrire(fichier.joindre(dossier, "index.html"), page)
  ? ok, "exemple(s),", ko, "erreur(s) →", dossier
retourner

&& ---------------------------------------------------------------- interface graphique

procedure GALERIE(premier)
  globale ui
  ui = paquet("interface")
  ui.icone("galerie.png")
  locale fen = ui.fenetre{titre = "Galerie WebLexis " + web.version() + " — serveur de test : " + SERVEUR, largeur = 1360, hauteur = 880, disposition = "bordure", densite = "compacte"}
  GAL.fen = fen
  locale barre = fen:ajouter(ui.rangee())
  barre.ancrage = "haut"
  barre.espacement = 4
  GAL.titre = barre:ajouter(ui.etiquette(""))
  GAL.titre.poids = 1
  locale b1 = barre:ajouter(ui.bouton("Réexécuter", {plat = vrai}))
  b1.surclic = @REEXECUTER
  locale b2 = barre:ajouter(ui.bouton("Enregistrer le résultat…", {plat = vrai}))
  b2.surclic = @ENREGISTRER_RESULTAT
  locale b3 = barre:ajouter(ui.bouton("Exporter toute la galerie…", {plat = vrai}))
  b3.surclic = @EXPORTER_TOUT
  locale b4 = barre:ajouter(ui.bouton("Générer le catalogue", {plat = vrai}))
  b4.surclic = @BOUTON_CATALOGUE
  locale sep = fen:ajouter(ui.separateur{vertical = vrai, position = 0.26})
  sep.ancrage = "centre"
  locale gauche_ = sep:ajouter(ui.colonne())
  GAL.recherche = gauche_:ajouter(ui.saisie{indication = "Filtrer (session, cookies, select, find_all…)"})
  GAL.recherche.sursaisie = @FILTRER
  GAL.liste = gauche_:ajouter(ui.liste())
  GAL.liste.poids = 1
  GAL.liste.surselection = @CHOISIR
  locale droite_ = sep:ajouter(ui.separateur{vertical = faux, position = 0.56})
  GAL.sortie = droite_:ajouter(ui.editeur{onglets = faux, minicarte = faux, numeros = "simples"})
  GAL.sortie:nouveau("resultat.txt")
  locale bas_ = droite_:ajouter(ui.colonne())
  GAL.info = bas_:ajouter(ui.etiquette(""))
  GAL.info.couleur = "#6B7280"
  GAL.code = bas_:ajouter(ui.editeur{onglets = faux, minicarte = faux, numeros = "simples"})
  GAL.code.poids = 1
  GAL.code:nouveau("exemple.prg")
  GAL.code:langage("lexis")
  REMPLIR_LISTE("")
  locale k0 = 2
  pour k = 1 a #GAL.visibles
    si GAL.visibles[k] <> faux et GAL.visibles[k].nom = premier
      k0 = k
    finsi
  suivant
  GAL.liste:selectionner(k0)
  AFFICHER(GAL.visibles[k0])
  fen:premierplan()
  ui.executer()
retourner

procedure REMPLIR_LISTE(filtre)
  GAL.liste:vider()
  GAL.visibles = {}
  locale f = minuscule(filtre)
  locale cat = ""
  pour chaque ex dans EXEMPLES
    si f = "" ou position(f, minuscule(ex.titre + " " + ex.nom + " " + ex.categorie + " " + ex.code)) > 0
      si ex.categorie <> cat
        cat = ex.categorie
        GAL.liste:ajouter("▸ " + majuscule(cat))
        inserer(GAL.visibles, faux)
      finsi
      GAL.liste:ajouter("    " + ex.titre)
      inserer(GAL.visibles, ex)
    finsi
  suivant
retourner

procedure FILTRER(ev)
  REMPLIR_LISTE(GAL.recherche.valeur)
  si GAL.attente <> nul
    GAL.attente:arreter()
  finsi
  GAL.attente = ui.minuterie(600, @FILTRER_VALIDER, faux)
retourner

procedure FILTRER_VALIDER(ev)
  si GAL.attente <> nul
    GAL.attente:arreter()
    GAL.attente = nul
  finsi
  si #GAL.visibles > 1
    GAL.liste:selectionner(2)
    AFFICHER(GAL.visibles[2])
  finsi
retourner

procedure CHOISIR(ev)
  locale i = GAL.liste:selection()
  si i <> nul et i >= 1 et i <= #GAL.visibles
    si GAL.visibles[i] = faux
      si i < #GAL.visibles
        GAL.liste:selectionner(i + 1)
        AFFICHER(GAL.visibles[i + 1])
      finsi
    sinon
      AFFICHER(GAL.visibles[i])
    finsi
  finsi
retourner

procedure AFFICHER(ex)
  si ex = nul ou ex = faux
    retourner
  finsi
  GAL.courant = ex
  GAL.titre.valeur = ex.categorie + " — " + sisinon(#ex.titre > 70, gauche(ex.titre, 68) + "…", ex.titre)
  GAL.code:fixertexte(ex.code, nul, vrai)
  locale t0 = système.horloge()
  locale r = EXECUTER_EXEMPLE(ex)
  GAL.resultat = r.texte
  GAL.sortie:fixertexte(r.texte, nul, vrai)
  GAL.info.valeur = ex.nom + " · exécuté en " + chaine(système.horloge() - t0, 1, 2) + " s" + sisinon(r.erreur <> nul, " · ERREUR", "")
retourner

procedure REEXECUTER(ev)
  AFFICHER(GAL.courant)
retourner

procedure ENREGISTRER_RESULTAT(ev)
  locale p = ui.enregistrerfichier{titre = "Enregistrer le résultat", nom = minuscule(GAL.courant.nom) + ".txt", filtre = "Texte|*.txt"}
  GAL.fen:premierplan()
  si p <> nul
    fichier.ecrire(p, GAL.resultat ou "")
    GAL.info.valeur = "Enregistré : " + p
  finsi
retourner

procedure EXPORTER_TOUT(ev)
  locale p = ui.enregistrerfichier{titre = "Dossier de la galerie (index.html)", nom = "index.html", filtre = "HTML|*.html"}
  GAL.fen:premierplan()
  si p = nul
    retourner
  finsi
  locale dossier = fichier.dossier(p)
  GAL.info.valeur = "Export en cours…"
  GENERER(dossier)
  GAL.info.valeur = "Galerie exportée dans " + dossier
retourner

procedure BOUTON_CATALOGUE(ev)
  locale dossier = système.dossierprogramme()
  essayer
    locale gen = GENERER_CATALOGUE(dossier)
    locale nouveaux = ACTUALISER_EXEMPLES(gen)
    REMPLIR_LISTE(GAL.recherche.valeur)
    si GAL.courant <> nul
      GAL.code:fixertexte(GAL.courant.code, nul, vrai)
      pour k = 1 a #GAL.visibles
        si GAL.visibles[k] = GAL.courant
          GAL.liste:selectionner(k)
        finsi
      suivant
    finsi
    locale msg = "Catalogue regénéré : " + gen.n + " exemples"
    si #nouveaux > 0
      msg = msg + " · nouveaux (relancer la galerie) : " + joindre(nouveaux, ", ")
    finsi
    GAL.info.valeur = msg
  capturer e
    GAL.info.valeur = "Catalogue non généré : " + chaine(e)
  finessayer
retourner
