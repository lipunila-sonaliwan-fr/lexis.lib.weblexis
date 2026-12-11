&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : exceptions (requests.exceptions et quelques exceptions Python)
&&   essayer … capturer e : e:est("Timeout"), e.type, e.message, e.response

procedure WLX_EXC_INIT
  locale h = {}
  h["RequestException"] = {"IOError"}
  h["IOError"] = {"OSError"}
  h["OSError"] = {"Exception"}
  h["HTTPError"] = {"RequestException"}
  h["ConnectionError"] = {"RequestException"}
  h["ProxyError"] = {"ConnectionError"}
  h["SSLError"] = {"ConnectionError"}
  h["Timeout"] = {"RequestException"}
  h["ConnectTimeout"] = {"ConnectionError", "Timeout"}
  h["ReadTimeout"] = {"Timeout"}
  h["URLRequired"] = {"RequestException"}
  h["TooManyRedirects"] = {"RequestException"}
  h["MissingSchema"] = {"RequestException", "ValueError"}
  h["InvalidSchema"] = {"RequestException", "ValueError"}
  h["InvalidURL"] = {"RequestException", "ValueError"}
  h["InvalidHeader"] = {"RequestException", "ValueError"}
  h["InvalidProxyURL"] = {"InvalidURL"}
  h["ChunkedEncodingError"] = {"RequestException"}
  h["ContentDecodingError"] = {"RequestException"}
  h["StreamConsumedError"] = {"RequestException", "TypeError"}
  h["RetryError"] = {"RequestException"}
  h["UnrewindableBodyError"] = {"RequestException"}
  h["InvalidJSONError"] = {"RequestException"}
  h["JSONDecodeError"] = {"InvalidJSONError", "ValueError"}
  h["NoMockAddress"] = {"ConnectionError"}
  h["ValueError"] = {"Exception"}
  h["TypeError"] = {"Exception"}
  h["KeyError"] = {"LookupError"}
  h["IndexError"] = {"LookupError"}
  h["LookupError"] = {"Exception"}
  h["AttributeError"] = {"Exception"}
  h["NotImplementedError"] = {"Exception"}
  h["FeatureNotFound"] = {"ValueError"}
  h["SelectorSyntaxError"] = {"ValueError"}
  h["Exception"] = {}
  WLX.exc = h
retourner

fonction WLX_EXCEPTION(ty, message, reponse, requete_)
  && crée une exception (à lever par « erreur »)
retourner WLX_OBJ("exception", {_TYPE = ty, _MESSAGE = message, _RESPONSE = reponse, _REQUEST = requete_})

fonction ISINSTANCE(e, nom)
  && vrai si l'exception e est du type nom ou d'un type dérivé (Timeout, ConnectionError…)
  si type(e) = "chaine"
    retourner nom = "Exception"
  finsi
  si non WLX_EST(e, "exception")
    retourner faux
  finsi
retourner WLX_EXC_DERIVE(lirebrut(e, "_TYPE"), nom)

fonction WLX_EXC_DERIVE(ty, nom)
  si minuscule(ty) = minuscule(nom)
    retourner vrai
  finsi
  locale parents = WLX.exc[ty]
  si parents = nul
    retourner minuscule(nom) = "exception"
  finsi
  pour chaque p dans parents
    si WLX_EXC_DERIVE(p, nom)
      retourner vrai
    finsi
  suivant
retourner faux

fonction EXC_EST(e, nom)
retourner ISINSTANCE(e, nom)

fonction EXC_TYPE(e)
retourner lirebrut(e, "_TYPE")

fonction EXC_MESSAGE(e)
retourner lirebrut(e, "_MESSAGE")

fonction EXC_ARGS(e)
retourner TUPLE(lirebrut(e, "_MESSAGE"))

fonction EXC_RESPONSE(e)
retourner lirebrut(e, "_RESPONSE") ou WLX.none

fonction EXC_REQUEST(e)
  locale r = lirebrut(e, "_REQUEST")
  si r = nul et lirebrut(e, "_RESPONSE") <> nul
    r = lirebrut(lirebrut(e, "_RESPONSE"), "_REQUEST")
  finsi
retourner r ou WLX.none

fonction EXC_MRO(e)
  && types parents, du plus précis au plus général (parcours en profondeur, Exception à la fin)
  locale r = WLX_LISTE({})
  locale vus = {}
  locale pile = {lirebrut(e, "_TYPE")}
  tantque #pile > 0
    locale t = retirer(pile)
    si non vus[t] et t <> "Exception"
      vus[t] = vrai
      inserer(r, t)
      locale ps = WLX.exc[t] ou {}
      pour i = #ps a 1 pas -1
        inserer(pile, ps[i])
      suivant
    finsi
  fintantque
  inserer(r, "Exception")
retourner r

fonction EXC_REPR(e)
retourner lirebrut(e, "_TYPE") + "(" + REPR(lirebrut(e, "_MESSAGE")) + ")"

fonction EXCEPTION_TEXTE(e)
  && texte d'une erreur capturée : « Type: message » (exception weblexis ou erreur Lexis+)
  si WLX_EST(e, "exception")
    retourner lirebrut(e, "_TYPE") + ": " + lirebrut(e, "_MESSAGE")
  finsi
retourner chaine(e)

fonction RAISE(ty, message)
  && lève une exception weblexis
  erreur WLX_EXCEPTION(ty, message)
retourner nul
