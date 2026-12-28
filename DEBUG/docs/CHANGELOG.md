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
- Plan je dostupan u [docs/story-mode-plan.md](c1/story-mode-plan.md), a prijedlog podataka o poglavljima u [docs/story-chapters.json](c1/story-chapters.json). Implementacija načina priče predviđena je za sljedeću razvojnu fazu.

## 25. prosinca 2026. — Pouzdanije spremanje i ispravci

- Profil se zapisuje u privremenu datoteku i tek zatim zamjenjuje postojeći. Prethodna potpuna verzija čuva se kao `progress.cfg.bak` i automatski se učitava ako je glavna datoteka oštećena ili nedostaje.
- Isti seed sada uvijek gradi istu beskonačnu rutu, neovisno o točnom položaju igrača. Rute dnevnih izazova nisu promijenjene.
- Poruka PHASE +1 prikazuje se samo kada igrač doista dobije Phase ćeliju.
- Promjena kontrole zadržava fokus na odabranoj naredbi.
- Dnevne medalje prikazuju bodove završenog pokušaja umjesto boljeg rezultata neuspješnog pokušaja.
- Povijest nagrada za izazove ograničena je na posljednjih 600 zapisa.
- Crtanje, spremanje, skupine stanja i dimenzije lika izdvojeni su iz `runner.gd` u zasebne skripte.
- Automatizirani testovi izvode se paralelno, a dodano je i pokretanje putem GitHub Actionsa.

### Način Story

- Dodan je način Story sa sedam poglavlja, uvodnim i završnim scenama te radijskim porukama tijekom trčanja.
- Pet izvornih trkača bez vidljivog lica (Vesper, Tether, Hush, Cinder i Parity) izmjenjuje se po poglavljima, a svaki ima vlastitu sposobnost i potpun skup animacija.
- Svako od sedam poglavlja ima vlastitu četvrt s tri dionice i kontrolnim točkama, sedam predmeta za prikupljanje, novim izvornim crtežima i završnim protivnikom.
- Napredak se sprema nakon svakog poglavlja. Završena poglavlja mogu se ponoviti, a Story ne mijenja rekorde i napredak u drugim načinima igre.
- Četvrti i protivnici: The Lowline (TRACE), The Span (GANTRY), Signal Ward (REGISTRAR), The Foundry (CRUCIBLE), The Archive (REDACTOR), Skybridge (WARDEN) i Blackout (H.E.X.A).
- U završnom poglavlju Switch se pretvara u svakog trkača, borba protiv H.E.X.A ima dvije faze, a priča završava kod vrata.
- H.E.X.A u prvoj fazi napada sa svojih šest strana. Zatim se raspada i ustaje u drugom obliku, s maskom umjesto glave i dvjema rukama, novim napadima i vlastitom trakom oklopa. Druga faza ima svoju kontrolnu točku.
- Finalni protivnik se sada piše H.E.X.A. Prije borbe četiri riječi njegova imena (Heap of Ethereal Xenogeneic Algorithms) udaraju u ekran i spajaju se u ime. Nakon poraza uvod se ne ponavlja.
- Novi završni udarac: nakon glasanja svaki od šest udaraca trkača i Dispatcha te skok Switcha traže po jedan pritisak tipke, a zatim slijedi velika eksplozija. Dodana su četiri nova vlastita zvuka.
- Velika slova u borbi su pikselizirana i lagano trepere.
- Switch ima vlastiti lik sa svim pokretima. U Blackoutu se prikazuje s glitch efektom, a na kraju je jasno da upravo Switch ostaje iza vrata.
- Uvodne i završne scene sada su animirane: likovi trče, skaču i predaju paket u samoj četvrti, kamera ih prati, a glasovi s radija prikazuju se kao projekcija. Scene se mogu preskočiti, a automatski nastavak isključiti.
- Paket ima novi izgled: uska šesterokutna kutija s ručkom i jantarnim pečatom, koja se u Arhivu razdvaja i otvara.
- Cinder puca narančastim mecima.
- U prazninama između krovova diže se dim u boji svake četvrti.
- Dispatch ima novi izvorni portret bez lica. Switch se prikazuje kao animirani šum u signalu, isprva bez imena, a predstavlja se na kraju četvrtog poglavlja.
- Trčanje je brže animirano, s nagibom prema naprijed i višim koljenima. Klizanje je ponovno nacrtano: oslonac je na podlaktici, a prednja noga klizi na peti. Dugo klizanje baca iskre.
- Svi dronovi su ponovno nacrtani kao H.E.X.A strojevi, svaki s vlastitim obrisom. Ciljna linija uvijek izlazi iz cijevi, i kada je igrač u zraku.
- Vesper zamjenjuje Signal u svim načinima igre, na glavnom izborniku i u prikazu duha rute. Signal i pripadajući kadrovi uklonjeni su iz igre.

### Samo Story i Run

- Glavni izbornik sada ima samo Story, Run i Settings. Uklonjeni su Operation Map, Combat, Quick Run, Practice, First Delivery, Challenges + Style i Daily Run, zajedno s pripadajućim kodom i testovima.
- Na zaslonu Run biraju se trkač i težina. Vesper je dostupan od početka, a Tether, Hush, Cinder i Parity otključavaju se prelaskom svojeg poglavlja. Završna scena poglavlja javlja tko se pridružio.
- Switch se još ne može odabrati izvan priče.
- Odabrani trkač sprema se i prikazuje na glavnom izborniku i u duhu rute, a trag i oznaka Flowa imaju njegovu boju. Ponovni početak priče ne zaključava trkače.
- Zapisi uklonjenih načina ostaju u datoteci profila, ali se više ne koriste.

### Raznolikost poglavlja, šefovi i upute

- Svako poglavlje ima vlastitu sekvencu umjesto ponovljenih prepreka: poplava na krovu, rušenje mosta, dugo skeniranje, teretno dizalo bez kočnica, promjena kolosijeka, leteći nosači i nestanak svjetla (`set_pieces.gd`).
- Poglavlja 2–7 počinju različitim rasporedom prepreka.
- Šefovi svaki potez objasne nekoliko puta, a zatim igrač čita animacije i upozorenja. Kasniji šefovi objašnjavaju manje. Pogodak jednom vraća uputu.
- Skok, trčanje uz zid i nove sekvence dobili su pokazatelj trenutka kao kuka (`move_cues.gd`).
- Dodan test `set_pieces`.

### Entanglement i poplava u Lowlineu

- Phase je preimenovan u Entanglement i ima ga samo Hush: traje 2 sekunde, a zatim se odmara 12 sekundi. Phase ćelije, spremljena energija i nadogradnja Phase Extender uklonjene su. Traka na vrhu pokazuje preostalo vrijeme i odmor.
- Hush na početku Signal Warda objašnjava sposobnost: dio nje je izbrisan, pa može biti u superpoziciji i istodobno postojati i ne postojati. Dok traje, vide se oba stanja.
- Zatvorena vrata ostala su samo u Hushinim dijelovima, s dovoljno razmaka za odmor. Dubinsko skeniranje čeka da Entanglement bude blizu spremnosti.
- Na zaslonu nadogradnji Sure Footing zamjenjuje Phase Extender: posrtanje traje trećinu kraće.
- Poplava u Lowlineu ima izvor: rasječen spremnik za vodu. Voda je u bojama sumraka, slijeva se niz zid i preko ruba krova te nosi robu s tržnice. Najavljuju je Vesper i Dispatch.

### REDACTOR bez uputa

- REDACTOR igraču više ne govori što treba učiniti: u borbi nema uputa, natpisa SLIDE i JUMP ni strelica. Svaki red pokaže jednom, sličicama i stvarnim preprekama, a redoslijed više nije uvijek isti.
- Crne trake zamijenila je fascikla s pečatom REDACTED (`redaction.gd`). Ista je za svaku prepreku, a otvori se kada je trkač prođe. Koristi je i H.E.X.A.

### H.E.X.A pamti sve četvrti

- Prije svake runde druge faze H.E.X.A oko trkača izgradi četvrti iz kojih ih je uzela: poplavu Lowlinea i urušavanje Spana, teretno dizalo Foundryja, dugo skeniranje Signal Warda, leteće nosače Skybridgea i kolosijeke Archivea. Svaka dolazi sa svojim krajolikom, krovom i trkačem.
- Pad u tim dijelovima stoji jedno posrtanje i vraća trkača na krov. Promašena prilika ne ponavlja četvrt.
- Na radiju se u završnoj borbi smetnje raziđu i Switch se napokon vidi kao lik.

### Glasovi i raspoloženja

- Svi dijalozi su ponovno napisani tako da svaki lik govori drugačije: Vesper brzo i bez zadnje točke, Tether kratko i grubo, Hush malim slovima i s pauzama, Cinder glasno, Parity savršeno točno, Dispatch uredno dok se ne uzruja, a Switch zapinje kroz smetnje. Radnja je ista.
- Nakon sloma H.E.X.A Hush prvi put govori velikim slovima i točkama, jer je opet cijel lik. U zadnjoj borbi Switch prestaje zapinjati.
- Svaki lik ima portret u pet raspoloženja: mirno, ljuto, tužno, iznenađeno i u panici. Lica i dalje nema: raspoloženje pokazuju držanje, crta na viziru, boja iza lika i mali znak.
- Portreti su sada uz tekst u scenama, veći su na radiju, a znak raspoloženja nakratko se pojavi iznad glave lika koji govori.

### Živi grad, prava poplava i kraj prvog poglavlja

- Prepreka iznad nosača na Skybridgeu dobila je vlastiti model: inspekcijski luk s okom H.E.X.A-e, pričvršćen za platformu.
- Nakon zadnje scene priče dolazi završni ekran "CHAPTER 1 DONE": osvijetljeni grad, pet trkača i lampa pod kojom nema nikoga.
- Upute govore istinu. U dugom skeniranju u Signal Wardu piše "Stay down until the light ends", a "Now!" se pojavi tek kad je skok siguran, i to za cijelo vrijeme dok skok radi. Poplava i nosači više ne govore "skoči" kad treba klizati. Test prolazi sve staze i traži upute koje govore krivi potez.
- Poplava u Lowlineu ima čelni val, tri sloja valova, pjenu, prskanje oko prepreka i nogu, slap na rubu krova i robu s tržnice koja pluta.
- Pozadine su žive: ljudi na krovovima, letjelice, promet i građevine koje se ruše dok trkač prolazi. Svaki kvart ima svoje, a u Blackoutu ljudi izađu tek kad se upale svjetla. Pozadina ne utječe na trčanje, a u načinu visokog kontrasta je isključena.

### Treći zadatak u svakom kvartu

- Kvart više ne završava s glavnim protivnikom: skupi, pobijedi, pa odradi treći zadatak. Svaki ima svoju mehaniku i vlastitu kontrolnu točku. Pad s krova u njemu košta jedan spoticaj.
  - Lowline: pobjegni svjetlu patrole. Span: priveži most kablovima. Signal Ward: izvedi izbrisane, koji se vide samo tijekom Entanglementa. Foundry: ispusti tlak iz peći. Skybridge: oslobodi kurire koji zatim ponavljaju svaki potez. Blackout: posljednja štafeta do vrata.
  - Archive: REDACTOR tijekom borbe zacrni spašene dosjee, a zatim ih u crnom dosjeu vraćaš slovo po slovo.
- Sedam razina sada se zove District 1 do 7, a cijela priča je Chapter 1.
- Sljedeći kvart otvara se tek kad je prethodni u potpunosti završen. Priča završena u starijoj verziji kreće ispočetka, ali otključani trkači ostaju.
- Pauza pokazuje sva tri zadatka kvarta.

### Dorada nakon igranja cijele priče

- Tržnica na kraju Lowlinea sada je prava pixel-art zgrada: štandovi, prodavači, tenda i natpis. Rolete se spuste iza trkača i zaustave svjetlo.
- Druga poplava u Lowlineu ulijeva se u rupu na krovu. Krov ispred rupe ostaje suh.
- Prepreke koje vise sada vise s nosača koji stoje na krovu; svaki kvart ima svoj. Ventili u Foundryju i ćelije na Skybridgeu vise sa zajedničke cijevi, odnosno tračnice.
- Nakon trećeg zadatka pojavi se DISTRICT CLEAR, slika se zatamni i tek tada počinje završna scena. Trčanje se nakon uvodne scene također postupno pojavi.
- Hush prirodnije objašnjava zašto može proći kroz predmete.
- H.E.X.A se u cijeloj igri zove The H.E.X.A.

### Obrnuta potjera s TRACE-om, vodopad i Black File

- U borbi s TRACE-om Vesper trči na desnoj strani ekrana, gdje inače stoje šefovi, a TRACE lovi s lijeve i ostaje u kadru. Prepreke koje dolaze najavljuje oznaka na desnom rubu.
- Poplava se prelijeva preko ruba krova: prvi val se prevrne u rupu, a voda iza njega pada u povezanom mlazu.
- Tlak u Foundryju na početku raste sporije, pa se i tri promašena ventila mogu nadoknaditi.
- U Archiveu svako vraćeno ime dobiva kratku priču. Tko spasi svih sedam dosjea, dobiva dodatni razgovor na kraju i trajnu oznaku BLACK FILE 7 / 7.
- Uputa na mostu koji se ruši u Spanu više ne spominje sidra.

### Čist gornji rub ekrana

- Gornja traka je uklonjena, zajedno s metrima i prednošću. Grad, zrake, okno i oluja sada sežu do vrha ekrana.
- Bossovi imaju traku zdravlja na vrhu: ime, boja bossa i jedan segment po pogotku. Izgubljeni dio kratko zasvijetli.
- Dolje lijevo su preostala spoticanja i municija (ili Entanglement za Hush), a dolje desno cilj. U modu Run dolje lijevo su bodovi i Flow.
- Naziv dionice pojavi se velikim pikselnim slovima kad u nju uđeš, pa nestane.

### Novi pečati na fasciklima

- Uz REDACTED fascikli sada nose i CONFIDENTIAL, CENSORED i ENCRYPTED, svaki sa svojim okvirom i nagibom. Isti pečat ne dolazi dvaput zaredom, a riječ ne otkriva što je unutra.

### Manje uputa, više igre

- Tijekom trčanja više nema savjeta, natpisa JUMP/SLIDE/WAIT/HOLD, najava ni oznaka u kutovima. Ostaju strelice, trake na rubu i boje.
- Tipka se pokaže samo prvi put kad zatreba i nestane čim je pritisneš. Tko je kvart već prošao, ne vidi je uopće.
- Kod hvataljke se oko ruke puni krug; kad zasvijetli, pusti. Linije dubinskog skeniranja pozelene kad je pravi trenutak za Entanglement.
- Zaslon nakon neuspjeha više ne dijeli savjete. Tko zapne, savjet nalazi u pauzi.

### Četvrta recenzija

- U potjeri s TRACE-om okvir na rubu sada pokazuje sličicu onoga što dolazi, a ne strelicu. Tako se više ne miješa s napadom na koji treba odmah reagirati.
- U Black Fileu se ime broji čim je cijelo, dok se njegova priča još čita. Sedam priča može se ponovno pročitati klikom na BLACK FILE 7 / 7 u izborniku priče.
- U modu Run zastavica tvog rekorda pojavi se na rubu nekoliko sekundi prije nego što do njega stigneš.

### Ocjene kvartova

- Svaki završeni kvart dobiva ocjenu: D, C, B, A, S ili zlatni P za savršen prolaz. Broje se skupljeni predmeti, spoticanja i ponovni pokušaji; vrijeme se ne broji jer trkač sam određuje tempo.
- Nastavak s kontrolne točke broji se kao ponovni pokušaj, i nakon izlaska iz igre. Ponovno pokretanje kvarta počinje ispočetka.
- Najbolja ocjena stoji uz kvart u izborniku priče i ostaje i kad se priča počne ispočetka. U Blackoutu ocjena dolazi na samom kraju, da ne prekida završetak.

### Naslov na kraju i scena na krovu

- Nakon zadnje scene na zaslonu piše samo CHAPTER 1 COMPLETED. Naslov sam prelazi dalje; pritisak ga ubrzava.
- Zatim Cinder, Tether, Vesper, Hush i Parity sjede na rubu krova iznad Blackouta i pričaju o Switchu. Mjesto ispod lampe ostavili su prazno.
- Svi trkači imaju novu animaciju sjedenja, svatko u svom stilu.

### Prvi playtest build

- Igra se može prebaciti na cijeli zaslon u postavkama, tipkom F11 ili Alt + Enter. Izbor se pamti.
- Trčanje se samo pauzira kad se prebaciš na drugi prozor ili kad se kontroler isključi. Cutscene tada pričeka.
- Nakon pauze grad miruje još 0,9 sekundi, da se stigneš snaći.
- Glavni izbornik ima QUIT i oznaku verzije. Pokazivač miša skriven je dok trčiš.
- Postavke pokazuju i tipku za hvataljku, a popis autora pomiče se strelicama.
- `scripts/export-playtest.py` slaže zip za Windows s igrom, kratkim uputama i licencama.

### Nova scena s vratima

- Vesper kao zadnja osoba stane na vrata, okrene se i pruži ruku. Dok netko stoji na njima, vrata se ne mogu zatvoriti.
- Switch stane, digne ruku i kaže da ostaje. Svjetlo uličnih lampi oteče u vrata, nježno odgurne Vesper i tek ih tada Switch zatvori.
- S druge strane čuju se tri udarca i još jedan, pa tišina.
- The H.E.X.A se pri eksploziji nakratko raspadne na šest dijelova, svaki u boji jednog Governora. Njezine pločice na kraju proguta pukotina u tlu.
- Tri nove radio poruke u Blackoutu, a na nižim krovovima sada uvijek netko stoji.
- Nove animacije za sve trkače: pružena i podignuta ruka.
- Na kraju zadnje štafete Parity preda paket, a Switch odmah nastavi trčati. Ekipa čeka na istom mjestu i krene zajedno, svatko svojim tempom.
- U završnoj sceni sada stoje ista vrata kao u igri.

### Priča je jasnija

- Predaja paketa u Signal Wardu više nije prijateljska. Hush spusti paket na krov i ode, a Cinder ga podigne bez ičije pomoći.
- U Archiveu Dispatch i Switch objasne glasanje: zašto su ljudi izbrisani i zašto Governori moraju biti jednoglasni.
- Prije Skybridgea cijela ekipa prvi put sjedi zajedno, uz tortu i Switchevu šalu. Zatim Tether pita Dispatch o potpisanim brisanjima.
- Tether, Hush i Cinder vide se na rubu mosta kada se pojavi The H.E.X.A.
- The H.E.X.A u Blackoutu sada jasno kaže da će nadglasati grad. Na krovu, ispod lampe, čeka komad torte.
- Četiri imena u The Black Fileu zamijenjena su: Mabel, Edith, Toby i Naomi.
- Trkači i Switch imaju nove portrete u stilu Dispatch: svatko ima svoj kvart u pozadini, svoj predmet i detalj koji se stalno miče.

### Novi izgled cijele ekipe

- Vesper, Tether, Hush, Cinder, Parity, Switch i Dispatch potpuno su preoblikovani, s puno više detalja i pravim sjenama. I dalje nitko nema lice.
- Sve kretnje napravljene su ispočetka za svih sedmero. Trčanje sada ima 12 sličica, a šalovi, plaštevi i kaputi prate svaki pokret.
- Switch umjesto glave ima uličnu svjetiljku i nosi štap lampaša. Dispatch ima svoje kretnje, ali se u igri i dalje vidi samo kao tamna silueta.
- Portreti u razgovorima, izbornik, pauza i scene koriste novi izgled. Raspoloženje se vidi po držanju glave i svjetlu na viziru.
- Bljesak pištolja, uže i paket sada stoje točno u ruci.
- Hush opet ima šiljastu kapuljaču. Sada je tamniji lik, gotovo bez ružičaste, a široki plašt s ovratnikom prepoznaje se u svakoj kretnji.

### Predstavljanje likova

- Kad se netko prvi put pojavi u priči, scena stane i pokaže veliku sliku tog lika s imenom, u njegovu prostoru: Vesper na krovovima u sumrak, Tether na nedovršenom mostu, Hush u dvorani zaslona, Cinder pred peći, Parity u oluji i Switch među svjetiljkama. Dispatch se još ne predstavlja.
- Svatko ulazi na svoj način: Vesper dotrči i zakoči, Tether se sastavi kao most: od poda naraste čelična rešetka, dijelovi dolete i sjednu na nju, a zatim kroz ruke prođe lanac i na kraj sjedne kuka, Hush se sastavi od kvadratića, Cinder izroni iz iskri, Parity se pojavi uz udar munje, a za Switch se svjetiljke pale jedna po jedna.
- Slika traje oko pet sekundi i sama nestaje. Pritisak je ubrzava, a replika iza nje počinje tek kad slika ode.
- Uz smanjeno kretanje slika miruje. Potresanje i bljeskovi poštuju postavke.

Tehnička dokumentacija: [BREAKLINE — tehnička dokumentacija](global/BREAKLINE%20-%20Tehnicka%20dokumentacija.docx). Upute za Linux: [docs/LINUX.md](global/LINUX.md).

### Prozor i početni ekran

- Igra se pokreće preko cijelog zaslona. Tko radije igra u prozoru, može ga uključiti u postavkama ili tipkom F11, i izbor se pamti.
- Prozor ima vlastitu naslovnu traku s gumbima za smanjivanje, cijeli zaslon i zatvaranje. Preko cijelog zaslona traka se u izbornicima pojavi kad miš dotakne gornji rub.
- Dok se igra učitava, Vesper trči po crti svjetla. Zatim se otvara grad s naslovom, a bilo koja tipka vodi u izbornik.
- Skriveni pokazivač tijekom trčanja više ne može pritisnuti gumbe naslovne trake. F11 radi i dok se igra učitava.

### Dorada prvog poglavlja

- Upute u pauzi prate postavku klizanja i trenutačni položaj trkača.
- Sljedeća tenda je označena dok je netko prvi put ne iskoristi. TRACE ostane zaglavljen u onome što udari, a pri svakom sudaru otpadne mu jedna ploča.
- Kuka ima čeljusti koje se zatvore i kliknu kada je vrijeme za puštanje. Tether na pojasu nosi vitlo, a isto vrijedi i za Switch u Tetherovu obliku.
- Na GANTRYJEVOJ dizalici vide se četiri vijka. Dobro puštanje izvuče vijak dopola, a čist doskok izbaci ga do kraja. Krak se svaki put objesi sve niže.
- Nakon pogreške sljedeća kuka pokaže samo ono što nije uspjelo: hvatanje, puštanje ili doskok.
- Switch na vrijeme objasni da The H.E.X.A pamti zadnji potez, i nakon ponovnog pokušaja. Crveni duh pokazuje koji potez očekuje.
- Skok koji The H.E.X.A očekuje više ne može preskočiti njezin udar.
- Opis QUICK FEET sada točno kaže da vrijedi za prepreke.
- REGISTRAROVE kopije iscrtane su u crtama s prazninama, a samo pravi lik ostavlja trag na krovu. U okviru iznad njega vidi se poza koju je skener uzeo.
- Traka za Entanglement jasno razlikuje spremno, aktivno i punjenje. Pronađeni ljudi na trenutak stanu, a zatim odšeću.
- CRUCIBLE se vidljivo raspada: prvo pukne cijev, zatim se savije oklop, na kraju se vidi vatra. Tri brave drže vrata peći, a izbijena brava više se ne vraća dok su vrata zatvorena.
- Hici se od željeza odbijaju, a pun spremnik ima svoj znak i zvuk. Mjerač tlaka pokaže koliko je ventil skinuo ili promašaj dodao.
- REDACTOR nakon pogreške pokaže koje je mjesto bilo krivo, ali ne i što je ondje stajalo.
- Parityjev oklop vidljivo se rasprsne pri prvom udarcu. WARDENOV štit troši se ploču po ploču.
- Naredba COME HOME sada je crta koja vuče Parity prema WARDENU. Pukne samo ako nikoga nije uhvatila, inače Parity odvuče bliže.
- U štafeti nitko više ne može naslijediti uže ili uključeno klizanje.
- Prvo poglavlje je zamrznuto za probno igranje. Do prvih igrača popravljaju se samo stvarne greške. Provjereno je da postavke kretanja, bljeska, potresanja i kontrasta ostaju iste nakon ponovnog pokušaja i ponovnog pokretanja.

### Uređenje projekta

- Igra, crteži i dokumenti razvrstani su u četiri mape: `global`, `c1`, `c2` i `c3`. Igra se pritom nije promijenila, a spremljeni napredak ostaje isti.

### Novi potezi šefova i popravci priče

- GANTRY u drugom naletu spušta čelični zid i prsten na istom užetu. Kad se Tether primi za prsten, zid se digne. Ako na vrijeme pusti, zid padne na GANTRYJEV krak i kuka s vijkom dolazi ranije. Tko promaši prsten, može proklizati ispod zida.
- REGISTRAR postavlja prolaz za jednu prijavljenu osobu. Kopija Hush u pravoj pozi poništi kartu, otvori prolaz i zaglavi pisače. U krivoj pozi ostane samo jedna prepreka, i to na označenoj visini.
- CRUCIBLE prije trećeg spremnika udahne. Hitac kroz otvoreni ventil vrati eksploziju u stroj i odmah izbaci spremnik. Prerani hitac zaglavi ventil, pa staro željezo dođe kao nizak val.
- WARDEN iz Parityjevih zapisa izvuče kurira i za njim pošalje lisice. Hitac u bravu vrati lisice na WARDENOV top, a kurir upali svoju lampu.
- Nijedan novi potez sam ne skida oklop. Promašaj košta samo prečac ili najviše jedno spoticanje.
- Zidovi na razdvojenim tračnicama u Archiveu sada su crveni pokretni ormari s ladicama i kotačem, a ne prugasti pravokutnici.
- Hush sada kaže da su izbrisani također u stanju vjerojatnosti.
- Nakon vrata Vesper prvo pita "Switch?", a zatim nitko ništa ne govori. Rečenica o rukama je izbačena.
- Vesper na krovu priznaje da je držao vrata i mislio da je to dovoljno.
- Dispatch se u Signal Wardu na trenutak oda kad kaže tko je potpisao brisanja. U Archiveu priznaje da je neka potpisao sam.
- Svjetiljka u zoru trepne samo jednom, pa dva treptaja ostaju za krov.
- Izbačena je rečenica da je The H.E.X.A čekala Vespera.
- Treptaji svjetiljke više se ne mogu preskočiti brzim pritiskom na Dalje, a vide se i uz smanjeno kretanje.
- Dok je igra pauzirana, iskre se više ne gomilaju.
- Crta učitavanja više nema praznina, jer su izgledale kao greška.
- Alat za testove sada pročita rezultat svakog testa. Prije je mogao preskočiti onaj koji završi u krivom trenutku.
- Određeno je tko je kojeg roda: Vesper, Tether i Dispatch su muški, Cinder i Hush ženski, a Parity i Switch su konstrukti bez roda. Dijalozi i dokumenti su usklađeni.

### Popravci nakon prvog cijelog prolaska

- Tri spoticanja vrijede za cijeli distrikt. Ništa ih više ne vraća, ni novi odsjek ni pogodak u šefa. Novi pokušaj opet počinje s tri.
- Esc uvijek radi iz prve, a na glavnom izborniku više ga ne učitava ponovno.
- Glave trkača u klizanju više ne prolaze kroz prepreke. Sve što visi i svi visoki napadi šefova podignuti su, a pravila sudara ostala su ista.
- Cinder ima vatrenu sačmaricu: četiri patrone, plamen iz cijevi, užarena zrna i vlastiti zvuk.
- GANTRY na užetu zamahne cijelim stanom. Nizak prolaz se preskače, visoki se prokliže, a na kraju stan udari u GANTRYJEVU kabinu i oslobodi kuku.
- CRUCIBLE lijeva ploče pred Cinder. Dok se žare, hitac ih vrati u peć i zagrije je, a kad se stvrdnu, treba ih izbjeći. Pregrijan mora izvaditi spremnik.
- WARDEN spusti ćeliju oko Parityja i vuče je za sobom dok se stražnji zid približava. Brave se gađaju iz klizanja, trka i skoka, a zadnja pošalje vrata u WARDENA.
- Sva trojica imaju nove animacije za svaki potez i vidljivo se troše.
- Dizala u Foundryju su otvorene platforme na lancima. Strelice pokazuju smjer, a kreću tek kad netko stane na njih.
- Dim iz CRUCIBLEA iscrtan je ispočetka i više nema odrezanih rubova.
- Platforme na Skybridgeu drže se u zraku na pravim plamenicima.
- Kuriri koje Parity spašava imaju vlastite likove: dostavljač s kacigom, starija osoba sa šeširom za kišu i dijete u jakni.
- Ulične svjetiljke u Blackoutu, spomen-svjetiljke i male svjetiljke na mostu ponovno su nacrtane.
- U Blackoutu više nema tamnog sloja preko zaslona.
- Komadići The H.E.X.A sada su prave ploče koje se u zraku okreću, a na tlu trče na šest nogu.
- Drugi oblik The H.E.X.A sastavlja se pred igračem: prvo jezgra, zatim ploča po ploča, a na kraju maska.
- Distrikti kojih se The H.E.X.A sjeća pojavljuju se u šesterokutnim komadima koji se okreću jedan za drugim, počevši od nje same.
- Ispravljen je krov u Cinderinu dijelu druge faze, koji se znao iscrtati na krivom mjestu.
- Switchova rečenica prije kraja više se ne kosi s vratima na kraju poglavlja.

### Popravci nakon drugog cijelog prolaska

- Tko tri puta posrne, padne na svoj način, pa se tek onda otvori izbornik. Svaki trkač ima svoju animaciju poraza, a pritisak tipke je preskače.
- Izbornik distrikata nacrtan je ispočetka: sedam visokih prozora, a odabrani se otvori i pokaže grad, trkača i šefa.
- Tetherova ekipa ima vlastite likove: Oren, Ines, Hollis, Greta i Pip.
- Na početku Spana Tether sam dotrči s paketom. Vespera je poslao kući.
- Prepreke su žive: tkanina se njiše, lampe trepere, ventilatori se vrte. Kamenje miruje.
- Parityjev oklop više nije pravokutnik, nego bijela porculanska ploča zakrpana zlatom, koja se razbije u krhotine.
- Uličnih svjetiljki u Blackoutu nema tamo gdje stoje prepreke.
- Switchov štap više nije odrezan u izborniku pauze.
- Kad Switch u Blackoutu kaže da su onda izgubili, trči upravo Switch.
- The H.E.X.A posuđuje nove poteze drugih šefova, a redoslijed više nije uvijek isti. Zna i zavarati.
- Umjesto hrpe koja je trčala za igračem, The H.E.X.A pošalje psa na uzici od vlastitih ploča. Namami ga u trafostanicu i struja se vrati uz uzicu.
- Hush više ne govori o polovici u kojoj ne postoji.
- GANTRY ima dvije trake života: vijke skida uže, a kabinu njegov vlastiti stan. Obje moraju biti prazne.
- REGISTRAR postavlja visoka vrata s dva ili tri lista. Na svakom je poza koju Hush mora pogoditi, a na kraju vrata traže ime i kroz njih prolazi samo Entanglement.
- REDACTOR ima drugu sposobnost: ispiše papirnatu traku preko krova. Doskok na pregib vrati mu zgužvani papir u valjke.
- Imena u crnom spisu sve su teža: nedostaje više slova, brže dolaze i sličnija su jedno drugom. Okolina je ispočetka nacrtana kao grad od papira.
- WARDEN kažnjava onoga tko mu ne razbije jezgru na vrijeme. Zraka iz topa sada seže do ruba zaslona, a umjesto uhićenja kurira baca štit koji se vraća s leđa.
- CRUCIBLE više nema mjerač: dva prozora na trbuhu pune se vatrom, a tri velike brave otpadaju jedna po jedna.
- Tijekom klizanja ispod TRACEA više ne svijetli pravokutnik.
- Svi šefovi su teži i manje predvidljivi: redoslijed napada bira slučaj, upozorenja su kraća, a neki su zamasi varka.
- Svaki šef ima vlastitu animaciju poraza.
- Vlak u Archiveu ima odvojene vagone: svaki ima svoj krov i svoj oblik, a između njih su razmak, spojnica i čelična ploča.
- Crni spis više nikad ne nudi kao pogrešno slovo koje se nalazi u imenu.
- H.E.X.A ima dvanaest sličica po pokretu u oba oblika: zamah, udarac, trzaj i pad. Prsti na rukama se miču.
- Pločice H.E.X.A-e nemaju noge. Za Switch se kotrljaju kao jedan val.
- Switch se zaustavlja ispred vrata, krila se otvaraju glatko, a svjetlo sa svjetiljki ulazi ravno u njih.
- Zatvorena vrata u Signal Wardu sada su skener s ljubičastim poljem i tri zasuna.
- Tether se u uvodu više ne njiše na užetu, nego se sastavi na mjestu poput mosta: rešetka, dijelovi, lanac i kuka.
- CRUCIBLE se u drugoj fazi preobrazi: vrata peći odlete, trbuh se rastvori oko golog srca, a preko njega se sklopi šest čeljusti. Svaki pogodak zauvijek otkine jednu. Prozora, brava i oznake za metu u toj fazi više nema.
- Prepreke su nacrtane plošnije. Šest upravitelja (TRACE, GANTRY, REGISTRAR, CRUCIBLE, REDACTOR i WARDEN) ima puno, zaobljeno sjenčanje i nove animacije.

### Priča se slaže s igrom

- Crni spis u završnoj sceni Archivea ovisi samo o tome koliko je spisa skupljeno u tom prolasku. Značka ostaje i kad se distrikt ponovi.
- Novi pokušaj drugog oblika The H.E.X.A više ne ponavlja njezin pozdrav iz prvog.
- Vesper se u Archiveu ljuti zbog spasenih spisa samo ako je koji spasio. Inače se ljuti zbog imena pod crnom bojom.
- Kuriri koji na Skybridgeu padnu ustanu i stignu ostale prije kraja, a nijedna ćelija ne ostane zatvorena.
- Hush spominje Orena i Ines, a Parity zadnju svjetiljku samo ako ih je igrač stvarno pokupio.
- Hush se začudi točno kad se izbrisani prvi put pojave.
- Vesper na kraju Blackouta stigne izgovoriti svoju rečenicu prije nego što mu Switch odgovori.
- Mabel stoji na svom prozoru i maše, a TRACE u prvom distriktu preleti krovove kad ga Dispatch najavi.
- U Lowlineu stvarno nestane struje, i grad ostane mračan do kraja distrikta i u završnoj sceni.
- Kamere koje Switch okrene u Signal Wardu vidljivo gledaju u stranu, a preša koju uspori u Foundryju prvo lupa, a zatim zapne.
- Nad pećima u Foundryju visi traka sa spisima, a na osvijetljenim prozorima Blackouta stoje ljudi.
- U Blackoutu paket ide iz ruke u ruku, a Switch ga na vratima baci Vesperu.
- Parity zaustavlja Vespera na Skybridgeu, a ne u Archiveu.
- Na Spanu se skupljaju pločice s imenima, njih šest: petero iz Tetherove ekipe i on sam.
- Na kraju Skybridgea vidi se kako The H.E.X.A uzima ekipu: svih petero padne pokraj zatvorenih vrata, a Dispatchu se veza prekine usred riječi.
- Nakon Blackouta ekipa se budi na Skybridgeu, točno ondje gdje je pala.
- Hush u Signal Wardu objašnjava što znači biti izbrisan: prvo nestane ime, a onda prva vrata koja ga zatraže uzmu i ostatak. Zato Mabel ne izlazi iz svoje zgrade.

### Trkači, puška i Tetherov most

- Trčanje svih likova ima deset sličica po koraku umjesto dvanaest, pa se bolje slaže s ostatkom igre. Brzina koraka ista je.
- Cinderina sačmarica ima domet: zrna se u letu gase jedno po jedno, a dalje od toga nema ničega. Oznaka na zidu od otpada i na ventilu pojavi se tek kad ih puška može dosegnuti. CRUCIBLE se pri otvaranju nagne bliže.
- Cinder kod zidova od otpada jasnije kaže što treba: po jedan hitac, i to izbliza.
- Spisi u Foundryju padaju na traku iz okna koje dolazi s kata iznad.
- Treći dio Spana potpuno je nov: šest komada mosta visi prenisko, a Tether ih u trku diže vitlom. Pusti uže kad je komad u ravnini i on postane cesta.
- Kuke na Spanu i u Blackoutu vise na užadi koja izlazi iz slike, a ne počinje u zraku.
- Tko na kraju Skybridgea požuri dalje, svejedno čuje kako se Dispatchu prekine veza.

### Cinderine ruke, novi H.E.X.A i Switchov kraj

- Cinder više ne drži sačmaricu: njezina je ruka oružje. Pri pucanju se šaka sklopi, a iz podlaktice izađu dvije cijevi.
- Prvi oblik H.E.X.A-e ima potpuno nov model: gomila punih šesterokutnih blokova sa svjetlom, sjenama i užarenom jezgrom, željeznim ovratnikom i maskom u sredini.
- Laser drugog oblika više nije odrezan: izlazi iz dlana, rebara ili jezgre i ide do ruba slike. Redovi pločica imaju cijele krajeve.
- Drugi oblik ima šest pogodaka umjesto pet. Petero uzme pet, a zadnji pripada Switchu: ostali ga udaraju, ali pogodak padne tek kad Switch prođe kroz jezgru.
- Nakon pobjede posada se razdvoji. Petero jedno za drugim izađe iz Switcha, a Switch zadrži svoje tijelo.
- Na vratima Switch zidom statike zadržava roj dok svi ne izađu i dok se vrata ne zatvore. Tek tada zid popusti, roj zatrpa Switcha i sve nestane u eksploziji.
- Više se ne vidi da Switch odlazi u žice.


### Dva dijela: NECESSARY i DEBUG

- `NECESSARY` je cijela igra i radi bez ičega drugoga. U `NECESSARY/WIP` je ono što još nije u igri: drugo i treće poglavlje, karta grada i velike slike.
- `DEBUG` je sve oko igre: testovi, skripte, crteži i njihove skripte, dokumenti, snimke i preuzeti paketi.
- Skripte iz `global` podijeljene su u mape po poslu, a od preuzetih paketa u igri je ostalo samo 25 datoteka koje stvarno učitava, s licencama.
