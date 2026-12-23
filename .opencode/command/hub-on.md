---
description: Active le MCP hub (~66 outils) dans opencode.json pour la prochaine session (redémarrage d'opencode requis).
agent: build
---

Active le serveur MCP `hub` dans `opencode.json` (racine du dépôt), sans toucher au reste du fichier :

1. Bascule `"disabled"` du bloc `mcp.servers.hub` à `false` via python3 (clé réelle de la
   configuration du méta ; seul le nécessaire est réécrit, le reste du fichier est conservé tel
   quel) :

```bash
python3 - <<'EOF'
import json
p = "opencode.json"
raw = open(p, encoding="utf-8", newline="").read()
after = json.loads(raw)                      # cible : seul « disabled » change, le reste est recopié
after.setdefault("mcp", {}).setdefault("servers", {}).setdefault("hub", {})["disabled"] = False
dec, ws = json.JSONDecoder(), " \t\r\n"
def skp(s, i):                               # saute les blancs
    while s[i] in ws: i += 1
    return i
def members(s, i):                           # objet dont « { » est en s[i] : (clé, début clé, début valeur, fin valeur), indice de « } »
    out, i = [], skp(s, i + 1)
    while s[i] != "}":
        h = i
        k, i = dec.raw_decode(s, i)
        j = skp(s, skp(s, i) + 1)
        out.append((k, h, j, dec.raw_decode(s, j)[1]))
        i = skp(s, out[-1][3])
        i = skp(s, i + 1) if s[i] == "," else i
    return out, i
def add(s, s0, end, mems, text):             # « text » en dernier membre de l'objet s[s0:end], indentation reprise
    if mems:
        return s[:mems[-1][3]] + "," + (s[s0 + 1:mems[0][1]] or " ") + text + s[mems[-1][3]:]
    inner = s[s0 + 1:end]
    return s[:s0 + 1] + (text if not inner.strip() else inner + "  " + text + inner) + s[end:]
path = ("mcp", "servers", "hub")
val = json.dumps(after["mcp"]["servers"]["hub"]["disabled"])
s0 = skp(raw, 0)
for n, key in enumerate(path):
    mems, end = members(raw, s0)
    hit = next((m for m in mems if m[0] == key), None)
    if hit is None:                          # niveau absent : créé ici, avec les niveaux imbriqués suivants
        text = '"disabled": ' + val
        for k in reversed(path[n:]): text = '"%s": {%s}' % (k, text)
        new = add(raw, s0, end, mems, text)
        break
    s0 = hit[2]
else:                                        # bloc « hub » atteint
    mems, end = members(raw, s0)
    hit = next((m for m in mems if m[0] == "disabled"), None)
    if hit:                                  # la clé existe : seule sa valeur est remplacée
        new = raw[:hit[2]] + val + raw[hit[3]:]
    else:                                    # sinon elle est ajoutée au bloc
        new = add(raw, s0, end, mems, '"disabled": ' + val)
if json.loads(new) != after:
    raise SystemExit("opencode.json inchangé : le résultat diffère de la cible")
if new != raw:
    open(p, "w", encoding="utf-8", newline="").write(new)
print("mcp.servers.hub.disabled =", after["mcp"]["servers"]["hub"]["disabled"])
EOF
```

2. Vérifie le résultat : `grep -n '"disabled"' opencode.json` (la ligne du bloc `hub`
   affiche `false`).
3. Rappelle à l'utilisateur : **quitter et relancer opencode** pour charger le MCP (la
   config n'est pas hot-reloadable). D'ici là, les opérations Hub passent par `hubctl`
   ou les scripts bash.
4. Si l'utilisateur veut revenir en arrière : commande `/hub-off`.
