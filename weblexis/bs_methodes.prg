&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : méthodes et propriétés des objets BeautifulSoup (Tag, NavigableString, CSS…)

procedure BS_METHODES
  locale navig = {{"find_parent findParent", @TAG_FIND_PARENT}, {"find_parents findParents", @TAG_FIND_PARENTS}, {"find_next_sibling findNextSibling", @TAG_FIND_NEXT_SIBLING}, {"find_next_siblings findNextSiblings fetchNextSiblings", @TAG_FIND_NEXT_SIBLINGS}, {"find_previous_sibling findPreviousSibling", @TAG_FIND_PREVIOUS_SIBLING}, {"find_previous_siblings findPreviousSiblings fetchPreviousSiblings", @TAG_FIND_PREVIOUS_SIBLINGS}, {"find_next findNext", @TAG_FIND_NEXT}, {"find_all_next findAllNext", @TAG_FIND_ALL_NEXT}, {"find_previous findPrevious", @TAG_FIND_PREVIOUS}, {"find_all_previous findAllPrevious fetchPrevious", @TAG_FIND_ALL_PREVIOUS}, {"extract", @TAG_EXTRACT}, {"replace_with replaceWith", @TAG_REPLACE_WITH}, {"insert_before", @TAG_INSERT_BEFORE}, {"insert_after", @TAG_INSERT_AFTER}, {"wrap", @TAG_WRAP}, {"get_text getText", @TAG_GET_TEXT}, {"decode", @TAG_DECODE}, {"egal equals __eq__", @TAG_EGAL}, {"__copy__ copy", @COPY}, {"output_ready", @CH_OUTPUT_READY}}
  locale navp = {{"parent", @TAG_P_PARENT}, {"parents", @TAG_P_PARENTS}, {"next_sibling nextSibling", @TAG_P_NEXT_SIBLING}, {"previous_sibling previousSibling", @TAG_P_PREVIOUS_SIBLING}, {"next_siblings", @TAG_P_NEXT_SIBLINGS}, {"previous_siblings", @TAG_P_PREVIOUS_SIBLINGS}, {"next_element next", @TAG_P_NEXT_ELEMENT}, {"previous_element previous", @TAG_P_PREVIOUS_ELEMENT}, {"next_elements", @TAG_P_NEXT_ELEMENTS}, {"previous_elements", @TAG_P_PREVIOUS_ELEMENTS}, {"text", @TAG_P_TEXT}, {"strings", @TAG_P_STRINGS}, {"stripped_strings", @TAG_P_STRIPPED_STRINGS}, {"decomposed", @TAG_P_DECOMPOSED}}
  pour chaque c dans {"tag", "chaine"}
    pour chaque m dans navig
      WLX_M(c, m[1], m[2])
    suivant
    pour chaque m dans navp
      WLX_P(c, m[1], m[2])
    suivant
  suivant
  && ---- Tag et BeautifulSoup
  WLX_M("tag", "find_all findAll findChildren", @TAG_FIND_ALL)
  WLX_M("tag", "find findChild", @TAG_FIND)
  WLX_M("tag", "select", @TAG_SELECT)
  WLX_M("tag", "select_one", @TAG_SELECT_ONE)
  WLX_M("tag", "get", @TAG_GET)
  WLX_M("tag", "get_attribute_list", @TAG_GET_ATTRIBUTE_LIST)
  WLX_M("tag", "has_attr has_key", @TAG_HAS_ATTR)
  WLX_M("tag", "append", @TAG_APPEND)
  WLX_M("tag", "extend", @TAG_EXTEND)
  WLX_M("tag", "insert", @TAG_INSERT)
  WLX_M("tag", "unwrap replace_with_children replaceWithChildren", @TAG_UNWRAP)
  WLX_M("tag", "decompose", @TAG_DECOMPOSE)
  WLX_M("tag", "clear", @TAG_CLEAR)
  WLX_M("tag", "smooth", @TAG_SMOOTH)
  WLX_M("tag", "index", @TAG_INDEX)
  WLX_M("tag", "prettify", @TAG_PRETTIFY)
  WLX_M("tag", "encode", @TAG_ENCODE)
  WLX_M("tag", "decode_contents", @TAG_DECODE_CONTENTS)
  WLX_M("tag", "encode_contents renderContents", @TAG_ENCODE_CONTENTS)
  WLX_M("tag", "new_tag", @BS_NEW_TAG)
  WLX_M("tag", "new_string", @BS_NEW_STRING)
  WLX_M("tag", "len __len__", @TAG_LEN)
  WLX_P("tag", "name", @TAG_P_NAME)
  WLX_S("tag", "name", @TAG_S_NAME)
  WLX_P("tag", "attrs", @TAG_P_ATTRS)
  WLX_S("tag", "attrs", @TAG_S_ATTRS)
  WLX_P("tag", "contents", @TAG_P_CONTENTS)
  WLX_P("tag", "children", @TAG_P_CHILDREN)
  WLX_P("tag", "descendants", @TAG_P_DESCENDANTS)
  WLX_P("tag", "string", @TAG_P_STRING)
  WLX_S("tag", "string", @TAG_S_STRING)
  WLX_P("tag", "prefix", @TAG_P_PREFIX)
  WLX_P("tag", "hidden", @TAG_P_HIDDEN)
  WLX_P("tag", "sourceline", @TAG_P_SOURCELINE)
  WLX_P("tag", "sourcepos", @TAG_P_SOURCEPOS)
  WLX_P("tag", "is_empty_element isSelfClosing", @TAG_P_IS_EMPTY_ELEMENT)
  WLX_P("tag", "can_be_empty_element", @TAG_P_CAN_BE_EMPTY_ELEMENT)
  WLX_P("tag", "is_xml", @TAG_P_IS_XML)
  WLX_P("tag", "original_encoding", @TAG_P_ORIGINAL_ENCODING)
  WLX_P("tag", "builder", @TAG_P_BUILDER)
  WLX_P("tag", "css", @TAG_P_CSS)
  WLX.cle["tag"] = @TAG_CLE
  WLX.ecr["tag"] = @TAG_ECR
  WLX.repr["tag"] = @TAG_REPR
  WLX.mt["tag"].__call = @TAG_APPEL
  WLX.mt["tag"].__len = @TAG_LEN
  && ---- NavigableString, Comment…
  WLX_M("chaine", "strip", @CH_STRIP)
  WLX_M("chaine", "lower", @CH_LOWER)
  WLX_M("chaine", "upper", @CH_UPPER)
  WLX_M("chaine", "replace", @CH_REPLACE)
  WLX_M("chaine", "split", @CH_SPLIT)
  WLX_M("chaine", "startswith", @CH_STARTSWITH)
  WLX_M("chaine", "endswith", @CH_ENDSWITH)
  WLX_M("chaine", "len __len__", @CH_LEN)
  WLX_P("chaine", "name", @CH_P_NAME)
  WLX_P("chaine", "type genre", @CH_P_TYPE)
  WLX_P("chaine", "string", @TAG_P_STRING)
  WLX.repr["chaine"] = @CH_REPR
  WLX.mt["chaine"].__tostring = @CH_TOSTRING
  WLX.mt["chaine"].__len = @CH_LEN
  WLX.mt["chaine"].__concat = @CH_CONCAT
  WLX.mt["chaine"].__add = @CH_CONCAT
  && ---- CSS, SoupStrainer, formateurs, UnicodeDammit
  WLX_M("css", "select iselect", @CSSO_SELECT)
  WLX_M("css", "select_one", @CSSO_SELECT_ONE)
  WLX_M("css", "match", @CSSO_MATCH)
  WLX_M("css", "filter", @CSSO_FILTER)
  WLX_M("css", "closest", @CSSO_CLOSEST)
  WLX_M("css", "escape", @CSSO_ESCAPE)
  WLX.repr["css"] = @CSSO_REPR
  WLX_M("soupstrainer", "search match", @STRAINER_SEARCH)
  WLX.repr["soupstrainer"] = @STRAINER_REPR
  WLX.repr["formatter"] = @FMT_REPR
  WLX.repr["dammit"] = @DAMMIT_REPR
retourner

fonction DAMMIT_REPR(d)
retourner "<UnicodeDammit " + REPR(lirebrut(d, "ORIGINAL_ENCODING")) + ">"
