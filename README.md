# KFGyR Monitoring

A KFGyR Monitoring CNC-gépek állapotát, termelési adatait és idősorait jeleníti meg Grafanában. A Ladder99 Relay MTConnect agentektől gyűjti a méréseket, a TimescaleDB tárolja őket. A bővíthető magyar jelkatalógus gépsémákon keresztül kapcsolja össze a panelek jelentését a gépek tényleges adatpontjaival. A kezelők a Grafana felületéről állíthatják be a gépeket és a monitoringnézeteket.

## Telepítés Coolifyban

1. Hozz létre egy projektet és ugyanazon a szerveren két **Docker Compose Empty** resource-t. Másold be a [backend Compose-t](deploy/coolify/compose.backend.yaml) és a [frontend Compose-t](deploy/coolify/compose.frontend.yaml).
2. Az **Environment Variables** oldalon töltsd ki a kötelező mezőket. A `POSTGRES_PASSWORD` a backendhez, a `GF_SECURITY_ADMIN_PASSWORD` a frontendhez tartozik. A `GRAFANA_DB_PASSWORD` és a legalább 32 karakteres `KFGYR_RUNNER_API_TOKEN` értéke legyen azonos a két resource-ban.
3. A két resource alapból a Coolify `coolify` hálózatát használja. A Grafana komponenshez adj meg HTTPS-domaint. Ha külön Docker-hálózatot használsz, állítsd be ugyanazt a `KFGYR_DATA_NETWORK` értéket mindkét resource-ban.
4. Indítsd el először a backendet, majd a relay API indulása után a frontendet. A telepítő előkészíti az adatbázis olvasói szerepét, a Grafana plugint és dashboardokat, valamint a **KFGyR kezelők** csapatot.
5. Jelentkezz be a Grafanába, és az **Agentek és gépek** oldalon add hozzá az első MTConnect agentet. A **Dashboard szerkesztőben** állítsd össze a gép monitoringnézetét.

A telepítési beállításokat a Coolify kezeli. A [részletes telepítési útmutató](deploy/coolify/README.md) ismerteti a hálózati beállításokat, az adminjelszó cseréjét és a meglévő telepítés átvételét.

## Működés

- **Grafana app és panel pluginok:** a `kfgyr-monitoring-app` csomag adja az alkalmazásoldalakat (**Agentek és gépek**, **Dashboard szerkesztő**, **Jelkatalógus**, **Adatexport**, **Használati útmutató**, **Jogosultságkezelés**) és két beágyazott panel plugint: a szerepkör-tudatos **KFGyR navigáció** (`kfgyr-navigation-panel`) és a **KFGyR gépáttekintő** (`kfgyr-fleet-panel`) panelt.
- **Háromszintű jogosultságmodell:**
  - *Viewer / névtelen látogató:* elérheti a **Kezdőlap**, **Géppark** és **KFGyR · Monitoring** dashboardokat, az **Adatexport** oldalt, valamint a szerepköréhez igazodó **Használati útmutató** oldalt.
  - *KFGyR kezelők:* a konfigurált Grafana csapat (alapértelmezetten `KFGyR kezelők`) aktív `Viewer` tagjai. Kezelhetik az agenteket, a jelkatalógust, a sémákat és a gépek monitoringdashboardjait. A Dashboardok listájában csillaggal választhatják ki, melyik nézetet használja a Géppark alapértelmezettként. Grafana-szerepük `Viewer` marad. A Go backend a csapattagságot olvasási módban ellenőrzi a Grafana SQLite adatbázisából.
  - *Grafana Admin:* teljes jogosultság, beleértve a **Jogosultságkezelés** oldalt és a plugin kapcsolatbeállításait.
- **Tartós konfiguráció és adatbázis-sémák:** a relay verziózott YAML-konfigurációja külön Docker-kötetben tárolódik. A közös magyar jelkatalógust, a gép-/gépcsalád-sémákat, a megjelenítési egységeket és a gépenkénti több dashboardot a PostgreSQL `kfgyr.*` táblái tárolják.
- **Hitelesített runner API:** a Grafana Go backendje Bearer tokennel védett HTTP API-n kapcsolódik, megosztott konfigurációs kötet nélkül.
- **Hálózati keresés:** a runner felismeri saját LAN-ját (`/proc/1/net/route`), és megszakítható aszinkron feladatként keres MTConnect agenteket.
- **Relay indítóprogram:** a jóváhagyott agentkonfiguráció alkalmazása a relay gyermekfolyamatának szabályos újraindításával történik. A jelkatalógus, a sémák és a dashboardok szerkesztése nem indítja újra a relayt.
- **Plugin és dashboardok telepítése:** a Grafana Compose `monitoring-assets` init konténere (`install-monitoring-assets.py`) tölti le a GitHub Release ZIP-et, ellenőrzi annak SHA-256 összegét (alapértelmezetten a legfrissebb kiadást, `KFGYR_PLUGIN_RELEASE` változóval tagre rögzíthetően), és kicsomagolja a plugin könyvtárba. A Grafana és a plugin külön verziózható.

A konfiguráció alkalmazásával járó relay-újraindítás átmeneti adatgyűjtési kiesést okozhat. A teljes eseménytörténet pótlását külön kell megoldani, ha az üzemi követelmény.

A backend resource futtatja az adatgyűjtőt és a TimescaleDB-t. A frontend resource a hivatalos Grafana OSS image-et futtatja a KFGyR pluginnal, az olvasási célú `timescaledb` adatforrással és a kezelt dashboardokkal (**Kezdőlap**, **Géppark**, **KFGyR · Monitoring**). A Grafana és a plugin külön verziózható a relaytől.

## Dokumentáció

- [Jelkatalógus, sémák, megjelenítési egységek és kezelt dashboardok](docs/signal-catalog-and-dashboards.md)
- [A Használati útmutató tervezési elvei és forrásai](docs/user-guide-design.md)
- [Gépadatok CSV-exportja a Grafana appból](docs/data-export.md)
- [A dashboardok, profilok és telepítés architekturális döntései](docs/monitoring-decisions.md)
- [A Grafana app plugin felépítése és telepítése](docs/grafana-app.md)
- [Agentek és gépek kezelése a Grafana felületén](docs/agent-management-ui.md)
- [Windowsos pluginfejlesztés és a hivatalos projektváz eredete](docs/windows-development.md)
- [A repository szerkezete és a komponensek kiadása](docs/repository-layout.md)
- [Runner API és hálózati felderítés](docs/runner-api.md)
- [Coolify telepítés és frissítés](deploy/coolify/README.md)
- [Nyilvános MTConnect példa konfiguráció](examples/setup.example.yaml)

## Licenc

A projekt saját forráskódja és dokumentációja az [MIT licenc](LICENSE) alatt érhető el. A Grafana plugin projektvázával átvett fájlokhoz az [Apache 2.0 licenc](plugins/kfgyr-monitoring-app/LICENSE) tartozik. A külső komponensekre és függőségekre a saját licencük vonatkozik.
