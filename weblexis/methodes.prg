&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : tables des méthodes (obj:methode()), propriétés (obj.prop) et mutateurs (obj.prop = v)

procedure WLX_METHODES
  && ---- tuple
  WLX_M("tuple", "count", @TUPLE_COUNT)
  WLX_M("tuple", "index", @TUPLE_INDEX)
  WLX.repr["tuple"] = @REPR
  && ---- CaseInsensitiveDict
  WLX_M("cidict", "get", @CID_GET)
  WLX_M("cidict", "items", @CID_ITEMS)
  WLX_M("cidict", "keys", @CID_KEYS)
  WLX_M("cidict", "values", @CID_VALUES)
  WLX_M("cidict", "lower_items", @CID_LOWER_ITEMS)
  WLX_M("cidict", "copy", @CID_COPY)
  WLX_M("cidict", "update", @CID_UPDATE)
  WLX_M("cidict", "pop", @CID_POP)
  WLX_M("cidict", "setdefault", @CID_SETDEFAULT)
  WLX_M("cidict", "contains __contains__ has_key", @CID_CONTAINS)
  WLX_M("cidict", "len __len__", @CID_LEN)
  WLX_M("cidict", "dict to_dict", @CID_DICT)
  WLX.cle["cidict"] = @CID_CLE
  WLX.ecr["cidict"] = @CID_ECR
  WLX.repr["cidict"] = @CID_REPR
  WLX.mt["cidict"].__len = @CID_LEN
  && ---- re : Pattern et Match
  WLX_M("regex", "search", @RX_O_SEARCH)
  WLX_M("regex", "match", @RX_O_MATCH)
  WLX_M("regex", "fullmatch", @RX_O_FULLMATCH)
  WLX_M("regex", "findall", @RX_O_FINDALL)
  WLX_M("regex", "finditer", @RX_O_FINDITER)
  WLX_M("regex", "sub", @RX_O_SUB)
  WLX_M("regex", "subn", @RX_O_SUBN)
  WLX_M("regex", "split", @RX_O_SPLIT)
  WLX_P("regex", "pattern", @RX_P_PATTERN)
  WLX_P("regex", "flags", @RX_P_FLAGS)
  WLX_P("regex", "groups", @RX_P_GROUPS)
  WLX_P("regex", "groupindex", @RX_P_GROUPINDEX)
  WLX.repr["regex"] = @RX_REPR
  WLX_M("match", "group", @MT_GROUP)
  WLX_M("match", "groups", @MT_GROUPS)
  WLX_M("match", "groupdict", @MT_GROUPDICT)
  WLX_M("match", "start", @MT_START)
  WLX_M("match", "end", @MT_END)
  WLX_M("match", "span", @MT_SPAN)
  WLX_M("match", "expand", @MT_EXPAND)
  WLX_P("match", "string", @MT_P_STRING)
  WLX_P("match", "lastindex", @MT_P_LASTINDEX)
  WLX.cle["match"] = @MT_CLE
  WLX.repr["match"] = @MT_REPR
  && ---- urlparse
  WLX_P("parse", "scheme", @PARSE_SCHEME)
  WLX_P("parse", "netloc", @PARSE_NETLOC)
  WLX_P("parse", "path", @PARSE_PATH)
  WLX_P("parse", "params", @PARSE_PARAMS)
  WLX_P("parse", "query", @PARSE_QUERY)
  WLX_P("parse", "fragment", @PARSE_FRAGMENT)
  WLX_P("parse", "hostname", @PARSE_HOSTNAME)
  WLX_P("parse", "port", @PARSE_PORT)
  WLX_P("parse", "username", @PARSE_USERNAME)
  WLX_P("parse", "password", @PARSE_PASSWORD)
  WLX_M("parse", "geturl", @PARSE_GETURL)
  WLX_M("parse", "_replace remplacer", @PARSE_REPLACE)
  WLX.cle["parse"] = @PARSE_INDEX_NUM
  WLX.repr["parse"] = @PARSE_REPR
  && ---- exceptions
  WLX_M("exception", "est isinstance", @EXC_EST)
  WLX_M("exception", "mro", @EXC_MRO)
  WLX_P("exception", "type", @EXC_TYPE)
  WLX_P("exception", "message", @EXC_MESSAGE)
  WLX_P("exception", "args", @EXC_ARGS)
  WLX_P("exception", "response", @EXC_RESPONSE)
  WLX_P("exception", "request", @EXC_REQUEST)
  WLX.repr["exception"] = @EXC_REPR
  && ---- cookies
  WLX_M("jar", "get", @JAR_GET)
  WLX_M("jar", "set", @JAR_SET)
  WLX_M("jar", "set_cookie", @JAR_SET_COOKIE)
  WLX_M("jar", "clear", @JAR_CLEAR)
  WLX_M("jar", "clear_expired_cookies", @JAR_CLEAR_EXPIRED)
  WLX_M("jar", "keys", @JAR_KEYS)
  WLX_M("jar", "values", @JAR_VALUES)
  WLX_M("jar", "items", @JAR_ITEMS)
  WLX_M("jar", "get_dict", @JAR_GET_DICT)
  WLX_M("jar", "list_domains", @JAR_LIST_DOMAINS)
  WLX_M("jar", "list_paths", @JAR_LIST_PATHS)
  WLX_M("jar", "multiple_domains", @JAR_MULTIPLE_DOMAINS)
  WLX_M("jar", "copy", @JAR_COPY)
  WLX_M("jar", "update", @JAR_UPDATE)
  WLX_M("jar", "contains __contains__", @JAR_CONTAINS)
  WLX.cle["jar"] = @JAR_CLE
  WLX.ecr["jar"] = @JAR_ECR
  WLX.repr["jar"] = @JAR_REPR
  WLX_M("cookie", "is_expired", @COOKIE_EST_EXPIRE)
  WLX_M("cookie", "has_nonstandard_attr", @COOKIE_HAS_NONSTANDARD_ATTR)
  WLX.repr["cookie"] = @COOKIE_REPR
  && ---- Request, PreparedRequest
  WLX_M("requete", "prepare", @RQ_PREPARE)
  WLX_P("requete", "method", @RQ_P_METHOD)
  WLX_P("requete", "url", @RQ_P_URL)
  WLX_P("requete", "headers", @RQ_P_HEADERS)
  WLX_P("requete", "data", @RQ_P_DATA)
  WLX_P("requete", "params", @RQ_P_PARAMS)
  WLX_P("requete", "json", @RQ_P_JSON)
  WLX.repr["requete"] = @RQ_REPR
  WLX_P("prepa", "method", @PR_P_METHOD)
  WLX_P("prepa", "url", @PR_P_URL)
  WLX_P("prepa", "headers", @PR_P_HEADERS)
  WLX_P("prepa", "body", @PR_P_BODY)
  WLX_P("prepa", "hooks", @PR_P_HOOKS)
  WLX_P("prepa", "path_url", @PR_P_PATH_URL)
  WLX_S("prepa", "url", @PR_S_URL)
  WLX_S("prepa", "body", @PR_S_BODY)
  WLX_S("prepa", "method", @PR_S_METHOD)
  WLX_M("prepa", "copy", @PR_COPY)
  WLX.repr["prepa"] = @PR_REPR
  && ---- authentification, Retry, adaptateurs
  WLX.repr["auth"] = @AUTH_REPR
  WLX.repr["retry"] = @RETRY_REPR
  WLX_M("adaptateur", "send", @AD_SEND)
  WLX_M("adaptateur", "close", @AD_CLOSE)
  WLX_P("adaptateur", "max_retries", @AD_P_MAX_RETRIES)
  WLX.repr["adaptateur"] = @AD_REPR
  WLX_M("mock", "register register_uri", @MOCK_REGISTER)
  WLX_M("mock", "get", @MOCK_GET)
  WLX_M("mock", "post", @MOCK_POST)
  WLX_M("mock", "put", @MOCK_PUT)
  WLX_M("mock", "patch", @MOCK_PATCH)
  WLX_M("mock", "delete", @MOCK_DELETE)
  WLX_M("mock", "head", @MOCK_HEAD)
  WLX_M("mock", "send", @MOCK_SEND)
  WLX_M("mock", "close", @MOCK_CLOSE)
  WLX_M("mock", "reset", @MOCK_RESET)
  WLX_P("mock", "call_count", @MOCK_P_CALL_COUNT)
  WLX_P("mock", "called", @MOCK_P_CALLED)
  WLX_P("mock", "request_history", @MOCK_P_REQUEST_HISTORY)
  WLX_P("mock", "last_request", @MOCK_P_LAST_REQUEST)
  WLX.repr["mock"] = @MOCK_REPR
  && ---- Response
  WLX_P("reponse", "status_code", @RESP_P_STATUS_CODE)
  WLX_P("reponse", "reason", @RESP_P_REASON)
  WLX_P("reponse", "headers", @RESP_P_HEADERS)
  WLX_P("reponse", "url", @RESP_P_URL)
  WLX_P("reponse", "history", @RESP_P_HISTORY)
  WLX_P("reponse", "request", @RESP_P_REQUEST)
  WLX_P("reponse", "cookies", @RESP_P_COOKIES)
  WLX_P("reponse", "elapsed", @RESP_P_ELAPSED)
  WLX_P("reponse", "connection", @RESP_P_CONNECTION)
  WLX_P("reponse", "encoding", @RESP_P_ENCODING)
  WLX_S("reponse", "encoding", @RESP_S_ENCODING)
  WLX_P("reponse", "ok", @RESP_P_OK)
  WLX_P("reponse", "is_redirect", @RESP_P_IS_REDIRECT)
  WLX_P("reponse", "is_permanent_redirect", @RESP_P_IS_PERMANENT_REDIRECT)
  WLX_P("reponse", "next", @RESP_P_NEXT)
  WLX_P("reponse", "content", @RESP_P_CONTENT)
  WLX_P("reponse", "apparent_encoding", @RESP_P_APPARENT_ENCODING)
  WLX_P("reponse", "text", @RESP_P_TEXT)
  WLX_P("reponse", "links", @RESP_P_LINKS)
  WLX_P("reponse", "raw", @RESP_P_RAW)
  WLX_M("reponse", "json", @RESP_JSON)
  WLX_M("reponse", "raise_for_status", @RESP_RAISE_FOR_STATUS)
  WLX_M("reponse", "iter_content", @RESP_ITER_CONTENT)
  WLX_M("reponse", "iter_lines", @RESP_ITER_LINES)
  WLX_M("reponse", "close", @RESP_CLOSE)
  WLX.repr["reponse"] = @RESP_REPR
  WLX_M("flux", "read", @FLUX_READ)
  WLX_P("flux", "closed", @FLUX_P_CLOSED)
  WLX_M("temps", "total_seconds", @TD_TOTAL_SECONDS)
  WLX_P("temps", "seconds", @TD_P_SECONDS)
  WLX_P("temps", "microseconds", @TD_P_MICROSECONDS)
  WLX_P("temps", "days", @TD_P_DAYS)
  WLX.repr["temps"] = @TD_REPR
  && ---- Session
  WLX_M("session", "request", @SESS_REQUEST)
  WLX_M("session", "get", @SESS_GET)
  WLX_M("session", "options", @SESS_OPTIONS)
  WLX_M("session", "head", @SESS_HEAD)
  WLX_M("session", "post", @SESS_POST)
  WLX_M("session", "put", @SESS_PUT)
  WLX_M("session", "patch", @SESS_PATCH)
  WLX_M("session", "delete", @SESS_DELETE)
  WLX_M("session", "send", @SESS_SEND)
  WLX_M("session", "prepare_request", @SESS_PREPARE_REQUEST)
  WLX_M("session", "mount", @SESS_MOUNT)
  WLX_M("session", "get_adapter", @SESS_GET_ADAPTER)
  WLX_M("session", "close", @SESS_CLOSE)
  WLX_P("session", "headers", @SESS_P_HEADERS)
  WLX_S("session", "headers", @SESS_S_HEADERS)
  WLX_P("session", "cookies", @SESS_P_COOKIES)
  WLX_S("session", "cookies", @SESS_S_COOKIES)
  WLX_P("session", "auth", @SESS_P_AUTH)
  WLX_S("session", "auth", @SESS_S_AUTH)
  WLX_P("session", "params", @SESS_P_PARAMS)
  WLX_S("session", "params", @SESS_S_PARAMS)
  WLX_P("session", "proxies", @SESS_P_PROXIES)
  WLX_S("session", "proxies", @SESS_S_PROXIES)
  WLX_P("session", "hooks", @SESS_P_HOOKS)
  WLX_S("session", "hooks", @SESS_S_HOOKS)
  WLX_P("session", "verify", @SESS_P_VERIFY)
  WLX_S("session", "verify", @SESS_S_VERIFY)
  WLX_P("session", "max_redirects", @SESS_P_MAX_REDIRECTS)
  WLX_S("session", "max_redirects", @SESS_S_MAX_REDIRECTS)
  WLX_P("session", "stream", @SESS_P_STREAM)
  WLX_S("session", "stream", @SESS_S_STREAM)
  WLX_P("session", "trust_env", @SESS_P_TRUST_ENV)
  WLX_S("session", "trust_env", @SESS_S_TRUST_ENV)
  WLX_P("session", "cert", @SESS_P_CERT)
  WLX_S("session", "cert", @SESS_S_CERT)
  WLX_P("session", "adapters", @SESS_P_ADAPTERS)
  WLX.repr["session"] = @SESS_REPR
  && ---- BeautifulSoup
  BS_METHODES()
retourner

fonction TUPLE_COUNT(t, v)
  locale n = 0
  pour chaque x dans t
    si x = v
      n += 1
    finsi
  suivant
retourner n

fonction TUPLE_INDEX(t, v)
  pour i = 1 a #t
    si t[i] = v
      retourner i
    finsi
  suivant
  erreur WLX_EXCEPTION("ValueError", "tuple.index(x): x not in tuple")
retourner nul
