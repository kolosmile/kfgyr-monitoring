# KFGyR telepítése Coolifyban

1. Hozz létre egy Coolify-projektet, és ugyanazon a szerveren két **Docker Compose Empty** resource-t. A backendbe másold a [compose.backend.yaml](compose.backend.yaml), a frontendbe a [compose.frontend.yaml](compose.frontend.yaml) tartalmát.
2. Mindkét resource-ban töltsd ki a Coolify **Environment Variables** alatt a kötelező mezőket.

   | Változó | Backend | Frontend |
   | --- | --- | --- |
   | `POSTGRES_PASSWORD` | Kötelező | — |
   | `GF_SECURITY_ADMIN_PASSWORD` | — | Kötelező |
   | `GRAFANA_DB_PASSWORD` | Kötelező | Ugyanaz az érték |
   | `KFGYR_RUNNER_API_TOKEN` | Legalább 32 karakter | Ugyanaz az érték |

3. A két Compose a Coolify által létrehozott `coolify` hálózatot használja. Ha elkülönített hálózatra van szükség, hozd létre Coolify **Destination**-ként, és mindkét resource-nál add meg a nevét `KFGYR_DATA_NETWORK` értékként. A DB és a relay alapértelmezett hálózati aliasa `kfgyr-db`, illetve `kfgyr-relay`. Ugyanazon a szerveren párhuzamos telepítésekhez használj külön hálózatot.
4. A Grafana komponenshez adj meg HTTPS-domaint a Coolify felületén. Indítsd el a backendet. Miután a `database-init` sikeresen lefutott és a relay API elindult, indítsd el a frontendet. Üres telepítésnél a relay konténer állapotellenőrzése az első agentkonfiguráció alkalmazásáig hibás állapotot jelez, mert az adatgyűjtő folyamat még nem fut. Az egyszer futó `monitoring-assets` előkészíti a fájlokat, a `grafana-management` pedig létrehozza a kezelői csapatot. Az init szolgáltatások sikeres futás után leállnak.
5. Nyisd meg a Grafanát. Ellenőrizd, hogy betöltődik a KFGyR kezdőlap, az adatforrás eléri a TimescaleDB-t, és az **Agentek és gépek** oldal eléri a relayt.

A GitHubon kiadott installer image tartalmazza a repóban karbantartott provisioning YAML-okat és a DB inicializáló SQL-t. A `monitoring-assets` a Grafana plugin ZIP-et és a kezelt dashboardokat a GitHubról tölti le, és névvel ellátott Docker-kötetben adja át a Grafanának. A `KFGYR_PLUGIN_RELEASE` alapértelmezetten `latest`. Az installer és a runner képét a `KFGYR_INSTALLER_IMAGE`, illetve a `KFGYR_RELAY_RUNNER_IMAGE` változóval lehet felülírni. Ha ezek a változók még nem látszanak, add hozzá őket az **Environment Variables** oldalon.

Magánhálózati MTConnect agenthez add meg a szükséges címtartományt a backend `KFGYR_AGENT_ALLOWED_NETWORKS` változójában. IPv4 felderítéshez az engedélyezett tartományokat a `KFGYR_DISCOVERY_NETWORKS` változóban állíthatod be. Az alapértelmezett nyilvános agent host a `demo.mtconnect.org`.

A `GF_SECURITY_ADMIN_PASSWORD` új Grafana-adatbázisnál állítja be a kezdőjelszót. Ha a Grafanában megváltoztatod, a következő deploy előtt a Coolifyban is frissítsd, mert a kezelői csapatot beállító szolgáltatás ezzel hitelesít.

Meglévő telepítés átvételekor a három tartós kötet nevét és a meglévő titkokat ellenőrizd az átállás előtt. A `database-init` a Coolifyban megadott `GRAFANA_DB_PASSWORD` értékét alkalmazza az olvasói szerepre. A friss telepítés lépései új, üres kötetekre vonatkoznak.
