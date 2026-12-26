# BREAKLINE na Linuxu

Dokumentacija **v1.0.0**. Build iz videa, Git commit `55cd0c8`.

## Pokretanje

Preuzmi paket `BREAKLINE-linux-x86_64.tar.gz` i raspakiraj ga u mapu u koju imaš pravo pisanja. Build je za **64-bitni Linux na x86_64**. Godot Editor nije potreban.

```bash
tar -xzf BREAKLINE-linux-x86_64.tar.gz
cd BREAKLINE-linux-x86_64
./BREAKLINE.x86_64
```

Igra koristi **GL Compatibility renderer**. Potrebni su grafička radna površina i ispravan OpenGL driver za GPU. Tipkovnica i miš rade sa zadanim postavkama. Controller postavke nalaze se pod **Settings → Controls**.

## Spremanje

Igra sprema napredak u `user://progress.cfg`. Na Linuxu je to u pravilu `~/.local/share/godot/app_userdata/BREAKLINE — Rooftop Pursuit/progress.cfg`, odnosno ispod vrijednosti `XDG_DATA_HOME` ako je postavljena. Za backup kopiraj datoteku dok je igra zatvorena.

## Ako se igra ne pokrene

- **Permission denied.** Izvrši `chmod +x BREAKLINE.x86_64`. Ako je mapa na particiji montiranoj s opcijom `noexec`, raspakiraj paket u svoju home mapu.
- **Exec format error.** Provjeri arhitekturu naredbom `uname -m`. Ovaj build zahtijeva `x86_64`.
- **Greška s prikazom ili OpenGL-om.** Pokreni igru iz terminala unutar grafičke sesije i provjeri izvještaj o rendereru. Ako koristiš Wayland, a driver ima problem s prikazom, probaj X11 sesiju.

## Otvaranje izvornog projekta

Za razvoj koristi Godot 4.7.2 i učitaj `rooftop-pursuit/project.godot` u Editoru. Za ponovljivu izgradnju ove verzije koristi izvorni kod iz commita `55cd0c8`. Repozitorijski `Play.cmd`, `Edit.cmd` i `scripts/run-godot.py` predviđeni su za Windows.
