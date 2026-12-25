# BREAKLINE — Changelog

Retrospektivni pregled razvoja igre. Datumi početnih razvojnih faza okvirno su raspoređeni od 4. do 19. prosinca 2026., a ne prema pojedinim Git commitovima. Naknadne promjene bilježe se prema datumu izrade.

## 4. prosinca 2026. — Prototip, generiranje i izgled igre

### Početni prototip

- Postavljen Godot projekt i osnovna struktura GDScript skripti.
- Implementirani automatsko trčanje, skakanje, klizanje i sudaranje s preprekama.
- Dodani krovovi, praznine, sanduci, viseće prepreke i završetak početne rute.
- Uvedeni tolerancija skoka uz rub krova i pamćenje kratko prerano pritisnute tipke za skok.
- Dodani progonitelj, gubitak prednosti nakon pogreške, pad, hvatanje i ponovno pokretanje.

### Generiranje ruta i težine

- Dodano nasumično generiranje duljine krovova, razmaka i rasporeda prepreka.
- Razvijene beskonačne rute sa stvaranjem terena ispred igrača i uklanjanjem starih objekata.
- Ranije kratke razine zamijenjene težinama Easy, Normal i Hunted za beskonačnu potjeru.
- Podešeni pritisak progonitelja, kazne za pogreške i vraćanje prednosti nakon čistih prolazaka.
- Dodani odvojeni rekordi udaljenosti, osnovni izbornici, pauza i rezultati.

### Cyberpunk izgled i zvuk

- Uključeni Ansimuzovi Warped City likovi, dronovi, platforme i gradske pozadine.
- Dodani paralaksa, neonski detalji, kiša i animacije glavnog lika.
- Uključeni Rajdhani font i Kenney zvučni efekti koraka, skoka, doskoka, sudara i izbornika.
- Dodani glazba Pascala Belislea / thetoadz, kontrole zvuka i prilagođena ikona igre.
- Uređeni Credits i popis izvora i licenci korištenih resursa.

## 7. prosinca 2026. — Parkour, napredovanje i borba

### Parkour i Phase

- Dodane neobavezne gornje rute, preskakanje sanduka, trčanje uz zid i odskok od zida.
- Uvedeni kolut pri doskoku i različite visine gornjih platformi.
- Raniji EMP zamijenjen sposobnošću Phase: jedna spremljena energija omogućuje pet sekundi prolaska kroz prepreke i projektile.
- Ograničena učestalost Phase ćelija i spriječeno nepravedno primanje udarca pri isteku sposobnosti unutar prepreke.
- U Hunted načinu dodani najavljeni visoki i niski projektili s različitim pravilima izbjegavanja.

### Flow, izazovi i profil

- Dodani bodovi za čiste prolaze, parkour, izbjegavanje projektila i bliske promašaje.
- Implementiran Flow lanac s množiteljem do x5 i prekidom nakon primljenog udarca.
- Dodani odvojeni bodovni rekordi, tri izazova po pokušaju i trajno otključavanje kozmetičkih tragova.
- Izrađen profil s odabirom izgleda i pregledom napretka.
- Dodani iskre, tragovi brzine, efekti doskoka i opcija smanjenog kretanja sučelja.
- Prošireno lokalno spremanje uz podršku za starije profile.

### Combat način

- Dodan Combat / Arm Up, beskonačna borbena ruta s tri segmenta oklopa.
- Implementirani pucanje tipkom F ili klikom miša, projektili i uništavanje dronova.
- Oružje podešeno na šest metaka, razmak pucanja od 0,32 sekunde i punjenje od 1,5 sekundi.
- Dodani ručno i automatsko punjenje, prikaz streljiva i kratka zaštita nakon udarca.
- Uvedeni izviđački, oklopljeni i teški dronovi, zasebni rekordi i borbeni izazovi.
- Dodane nagrade za napade tijekom parkour poteza i prekidanje neprijateljskih napada.

## 11. prosinca 2026. — Distrikti i Blackout Operation

### Distrikti i ponovno igranje

- Dodani Signal Ward, The Foundry, Skybridge i Blackout, s različitim ritmom i izgledom.
- Uveden odabir privremenih nadogradnji između distrikata, do četiri po pokušaju.
- Proširene gornje rute sigurnijom donjom putanjom i bonusom za čisti prolazak.
- Dodan Retry This Route za ponavljanje iste rute i ponovljiv izbor nadogradnji.
- Rezultati prošireni informacijama o Flowu, čistoj dionici, sljedećem cilju, seedu i nadogradnjama.
- Dodane posebne kozmetičke nagrade i zaštita od ponavljanog skupljanja nagrada na istoj ruti.

### Blackout Operation

- Dodana konačna operacija s tri autorski složena distrikta.
- Signal Ward dobio povezivanje triju uplinkova uz izbor gornjih krovova ili barikada na donjoj ruti.
- The Foundry dobio tri energetske jedinice povezane s laserima i prešama.
- Skybridge dobio ključeve na gornjim rutama, stražarske jedinice i rjeđe susrete s dronovima.
- Dodani nadogradnje između etapa, kontrolne točke i spremanje napretka operacije.
- Odvojeni rekordi operacije i uređena pravila za ponovljene pokušaje.

### Warden MK-IV

- Dodan animirani završni protivnik s 32 boda zdravlja i dvjema fazama borbe.
- Implementirani topovski rafali, udarni valovi, stropni impulsi i udarci reaktora.
- Dodani zaštićena transformacija na polovici zdravlja i prozori za napad tijekom hlađenja.
- Uređene animacije pripreme, trzaja, primanja štete, promjene faze i završnog gašenja.
- Uklonjeno izbjegavanje tipkom Ctrl i borba podešena oko skoka, klizanja, punjenja i Phasea.
- Dodani Bronze, Silver i Gold rezultati te nagrada WARDEN BLUE.

## 16. prosinca 2026. — Likovi, nove misije i kontrole

### Likovi i animacije

- Razrađen Runner Roster s animiranim prikazima i spremanjem odabranog lika.
- Isprobani dodatni modeli, zatim zamijenjeni vitkijim Ansimuzovim likovima radi usklađivanja s izvornim kurirom.
- Konačni izbor sveden na Signala i Novu, koja se otključava pobjedom u utrci na krovovima.
- Dodani Signalovi kadrovi za preskakanje, kolut i odskok od zida te podešeno trajanje animacija.
- Dodani portreti, borbeni efekti i jasniji prikaz pripreme napada i udara u štit.
- Osigurano prebacivanje starih odabira uklonjenih likova na Signal uz očuvanje ostalog napretka.

### Nove misije i atmosfera

- Dodan First Delivery kao igrivi uvod u kretanje i svijet igre.
- Implementiran Freightline Rush, druga operacija izgrađena oko oklopljenog transporta.
- Dodani izbor operacije i ugovori za završetak bez štete, bez Phasea ili uz ograničenu potrošnju metaka.
- Uključeni uništivi objekti, nove borbene situacije i razgranate putanje.
- Dodane radijske poruke na početku i završetku misija.
- Razrađeni ambijenti distrikata i prilagodba glazbenog miksa pritisku potjere i Flowu.

### Kontrole, pristupačnost i vježbe

- Dodana promjena kontrola za tipkovnicu, miš i kontroler.
- Visina skoka povezana s trajanjem držanja tipke.
- Dodani interaktivni panoi, urušavajući krovovi, pomične platforme dizalica i Phase prečaci.
- Proširen Practice način vježbama skokova, klizanja, gornjih ruta i novih prepreka, uz poruke nakon pogreške.
- Dodani zasebne glasnoće, veličina HUD teksta, postavke bljeska i podrhtavanja, kontrastni obrubi i klizanje držanjem ili pritiskom.
- Ujednačeni izbornici, profil, pauza i rezultati te poboljšana navigacija tipkovnicom.

## 19. prosinca 2026. — Dnevni izazovi, provjera i dokumentacija

### Daily Run i Route Ghost

- Dodan Daily Run s rutom zadanom datumom, lokalnim medaljama i zasebnim rekordima.
- Dodani Signal tragovi za skupljanje na gornjim platformama i iznad praznina, s bonusom za cijelu skupinu.
- Implementiran Route Ghost, prozirni prikaz najboljeg pokušaja na istoj ruti.
- Snimke razdvojene prema seedu, načinu i težini te ograničene na osam posljednjih ruta unutar sesije.
- Dodani mogućnost skrivanja snimke i mirna poza uz Reduced Motion.

### Vrijeme i osobni rekordi

- Dodan mjerač vremena dnevnog izazova koji ne uračunava pauze.
- Implementirana kumulativna prolazna vremena na 300, 600 i 900 metara.
- Dodano spremanje najbržeg uspješnog završetka za svaki datum s odgovarajućim prolazima.
- Omogućena usporedba s osobnim rekordom koji je vrijedio na početku pokušaja.
- Osigurano da sporiji i neuspješni pokušaji ne zamjenjuju najbrže vrijeme te da bodovne medalje ostaju odvojene.
- Dodana podrška za starije profile bez vremenskih podataka i zanemarivanje neispravnih spremljenih prolaza.

### Povratne informacije i provjera

- Route Ghost proširen prikazom prednosti ili zaostatka u metrima, izjednačenja i završetka snimke.
- Prošireni testovi prolaznih vremena, pauze, ponavljanja rute, spremanja rekorda i usporedbe sa snimkom.
- Prema izvještaju provjere uspješno prošao svih 31 skup automatiziranih testova.
- Pregledan zaslon rezultata dnevnog izazova i uklonjeno prodiranje HUD teksta iza rezultata.
- Dopunjeni testovi kretanja, generiranja, borbe, operacija, likova i navigacije te skripte za snimke zaslona i pregledni video.
- Zabilježeno ograničenje: Route Ghost bira pokušaj prema najvećoj udaljenosti, a ne prema najbržem završetku.

### Dokumentacija i razvojni alati

- Objedinjen pregled svih razvojnih faza u ovom changelogu.
- Obuhvaćena tehnička dokumentacija v1.0.0 na hrvatskom za build iz commita `55cd0c8`, s uputama za Windows i Linux x86_64.
- Dokumentirani lokalno spremanje i rješavanje čestih problema na Linuxu.
- Ažurirani README, popis resursa, izvori i licence te razvojne bilješke i izvještaji provjere.
- Uveden i dorađen `scripts/run-godot.py` za držanje razvojnih spremanja, logova i privremenih datoteka unutar `artifacts/runtime`.
- Pripremljene skripte za pokretanje, uređivanje, provjeru igre i izvoz preglednog videa.

## 22. prosinca 2026. — Utrka protiv najbržeg dnevnog pokušaja

- Route Ghost u Daily Runu sada prikazuje najbrži uspješno završeni pokušaj iz trenutačne sesije.
- Prvi završeni pokušaj ima prednost pred neuspješnom snimkom, čak i ako je ona zabilježila veću udaljenost.
- Sporiji, izjednačeni i neuspješni pokušaji čuvaju postojeću snimku; brži završetak postaje nova referenca za sljedeći pokušaj.
- Odabir koristi interpolirano vrijeme prolaska kroz cilj, jednako vremenskom rekordu, umjesto vremena posljednjeg snimljenog kadra.
- Do prvog uspješnog završetka koristi se snimka s najvećom udaljenošću. Snimke ostaju odvojene po datumima i dostupne samo unutar sesije.
- Dodano deset provjera odabira dnevne snimke i njezine usklađenosti s vremenskim rekordom te dopunjene upute u README-u.
- Svih 31 skup automatiziranih testova prošao je bez prijavljenih pogrešaka izvođenja.

## 23. prosinca 2026. — Kuka za njihanje i priprema priče

### Kuka za njihanje

- Dodana osvijetljena sidrišta za njihanje i prijenos brzine na gornju platformu u načinima Endless Pursuit i Combat.
- Zadano upravljanje koristi tipku Q, desnu tipku miša ili lijevi okidač LT na kontroleru. Igrač drži naredbu za hvatanje sidrišta i otpušta je kada se pojavi znak za otpuštanje. Dodana je mogućnost promjene tih kontrola.
- Pravodobno ručno otpuštanje kuke i uspješno slijetanje na platformu ulaze u sustav Flow, a kolut pri doskoku može nastaviti niz pokreta. Predugo držanje naredbe automatski otpušta kuku radi sigurnosti.
- Moguće je nastaviti donjom rutom običnim skokom ili izvesti odskok od zida prije sidrišta. Dnevni izazovi i postojeće operacije zadržavaju svoje rute.
- Dodana vježba Grapple s tri uspješna ručna otpuštanja kuke i slijetanja u stvarnom sustavu kretanja te zaseban skup automatiziranih provjera.

### Lik i preglednost tijekom trčanja

- Signal je ponovno jedini igrivi lik u svim načinima igre. Uklonjeni su odabir likova i utrka protiv Nove.
- Postojeći profili prelaze na Signal uz zadržavanje napretka u izazovima, kozmetičkih nagrada, rekorda, napretka operacija i dnevnih izazova te postavki. Izvorni resursi drugih likova i pripadajuće licence čuvaju se u arhivi.
- Pojednostavljen je HUD i smanjena količina teksta uz prepreke i račvanja. Vizualne oznake usmjeravaju igrača prema mogućim rutama, a kratke upute ostaju u vježbama i pri vremenski osjetljivim radnjama, poput otpuštanja kuke.

### Priprema načina Story

- Izrađen prijedlog sedam poglavlja koji povezuje First Delivery, novu vježbu njihanja, postojeće četvrti, Freightline Rush i završnu borbu protiv Wardena.
- Dokumentirani su predloženi tijek priče, način ponovne uporabe misija i radijskih poruka, odvojeno spremanje napretka po poglavljima te redoslijed implementacije i kriteriji provjere.
- Plan je dostupan u [docs/story-mode-plan.md](docs/story-mode-plan.md), a prijedlog podataka o poglavljima u [docs/story-chapters.json](docs/story-chapters.json). Implementacija načina priče predviđena je za sljedeću razvojnu fazu.

## 25. prosinca 2026. — Pouzdanije spremanje i ispravci

- Profil se zapisuje u privremenu datoteku i tek zatim zamjenjuje postojeći. Prethodna potpuna verzija čuva se kao `progress.cfg.bak` i automatski se učitava ako je glavna datoteka oštećena ili nedostaje.
- Isti seed sada uvijek gradi istu beskonačnu rutu, neovisno o točnom položaju igrača. Rute dnevnih izazova nisu promijenjene.
- Poruka PHASE +1 prikazuje se samo kada igrač doista dobije Phase ćeliju.
- Promjena kontrole zadržava fokus na odabranoj naredbi.
- Dnevne medalje prikazuju bodove završenog pokušaja umjesto boljeg rezultata neuspješnog pokušaja.
- Povijest nagrada za izazove ograničena je na posljednjih 600 zapisa.
- Crtanje, spremanje, skupine stanja i dimenzije lika izdvojeni su iz `runner.gd` u zasebne skripte.
- Automatizirani testovi izvode se paralelno, a dodano je i pokretanje putem GitHub Actionsa.

Tehnička dokumentacija: [BREAKLINE — tehnička dokumentacija](docs/BREAKLINE%20-%20Tehnicka%20dokumentacija.docx). Upute za Linux: [docs/LINUX.md](docs/LINUX.md).
