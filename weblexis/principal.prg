&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& weblexis : bibliothèque Lexis+ inspirée de Requests (HTTP) et de BeautifulSoup (HTML / XML)
&&
&& Utilisation :
&&   web = paquet("weblexis")
&&   r = web.get("https://exemple.org/api", {params = {page = 2}, timeout = 5})
&&   web.print(r.status_code, r.headers["Content-Type"], r:json())
&&   soupe = web.BeautifulSoup(r.text, "html.parser")
&&   pour chaque a dans soupe:select("article h2 a")
&&     web.print(a:get_text(), a["href"])
&&   suivant
&&
&& None (null JSON) : la globale NONE ou web.none().

WEBLEXIS_VERSION = "1.0"
WLX_INIT()
WLX_EXC_INIT()
NONE = WLX.none

fonction VERSION()
retourner WEBLEXIS_VERSION

fonction __VERSION__()
retourner WEBLEXIS_VERSION
