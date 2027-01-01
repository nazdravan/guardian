# Colectarea lucrărilor prin rețeaua locală

**Scop:** consola copiază direct de pe calculatoarele unei săli (Linux și Windows) folderul Documente al elevului, fără Google, rclone sau internet. Google Drive rămâne ca opțiune.

## Cum se folosește
- În sală: **Collect works** → alegi folderul → **Collect to this computer**.
- Fișierele ajung în `folder/sală/calculator/utilizator/`.
- O fereastră arată pentru fiecare calculator câte fișiere au venit sau de ce nu a răspuns.
- Merge și cu serverul încorporat, și când serverul nu răspunde.

## Protocol și agent
- Cereri noi în `local.proto`: lista de fișiere, apoi citirea pe bucăți, prin canalul criptat existent (portul 11500).
- Se acceptă și când agentul e conectat la server; comutarea locală a profilului rămâne doar offline.
- Condiții: consolă înregistrată și utilizator cu drept asupra sălii calculatorului.
- Consola cere fișierele după numărul din listă, nu după cale, deci nu poate cere altceva.
- Linux: fără legături simbolice, numai fișiere ale elevului.
- Windows: folderul Documente real, citit cu drepturile elevului, nu cu cele ale sistemului.
- Fiecare colectare intră în jurnalul de acțiuni.

## Consola
- Verifică numele primite, ca un calculator să nu poată scrie în afara folderului ales.
- Copiază doar ce e nou sau mai nou; nu șterge nimic și nu suprascrie o copie modificată mai târziu de profesor.
- Limite: 200 MB pe fișier, 5000 de fișiere și 2 GB pe calculator; ce se sare este raportat.
- Un administrator înregistrează consola automat; un profesor are nevoie o dată de un cod.

## Verificare
- Teste pentru reguli, agent, consolă și interfață, plus o colectare reală între programe pe Linux.
- Windows: verificare de compilare local; testele reale rulează în CI, după push.
- Actualizez `specs/`, `AGENTS.md`, `README.md`, `CHANGELOG.md` și pagina de confidențialitate.
- Nu fac push și nu public versiune nouă fără acordul tău.
