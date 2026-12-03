# Uspávání Wi-Fi (Wi-Fi Sleep) – plugin pro KOReader

Plugin krátce po uspání čtečky **vypne Wi-Fi** a po probuzení ji **zase zapne**.

Napsaný je pro jailbreaknutý **Kindle** (Oasis) s KOReaderem. KOReader na Kindlu Wi-Fi při uspání sám nevypíná,
na rozdíl od Koba. Měl by fungovat i na dalších zařízeních, kde KOReader umí Wi-Fi zapínat a vypínat.

## Co přesně dělá

1. **Při uspání** (stisk tlačítka, zavření obalu, automatické uspání) si zapamatuje, jestli byla Wi-Fi zapnutá.
2. **Po 15 sekundách** Wi-Fi vypne.
   - Prodleva dá čas pluginům, které při uspání synchronizují (např. synchronizace pozice / KOSync).
   - Kindle přejde do hlubokého spánku zhruba minutu po zobrazení spořiče, takže 15 s se do té doby vejde.
   - Když čtečku probudíš do 15 s, Wi-Fi se vůbec nevypne.
3. **Po probuzení** Wi-Fi zapne podle zvoleného režimu:
   - **jen pokud byla zapnutá** (výchozí): když byla Wi-Fi při uspání vypnutá, zůstane vypnutá,
   - **vždy**: zapne ji po každém probuzení.

Zapnutí probíhá potichu na pozadí, stejně jako vestavěná obnova Wi-Fi v KOReaderu. Připojí se ke známé síti.
Když se do ~45 s nepřipojí (např. mimo dosah), KOReader Wi-Fi zase vypne.

## Instalace

1. Kindle připoj USB kabelem k počítači. Objeví se jako disk.
2. Složku **`wifisleep.koplugin`** zkopíruj do složky **`koreader\plugins\`** na Kindlu.
   Na samotném Kindlu je to `/mnt/us/koreader/plugins/`.
3. Kindle bezpečně odpoj a **restartuj KOReader**.
4. Zkontroluj, že je plugin zapnutý: Nastavení (ozubené kolo) → **Síť** → **Uspávání Wi-Fi**.

Plugin jde vypnout i ve Správě pluginů, kde se jmenuje „Uspávání Wi-Fi“.

## Nastavení

Nastavení (ozubené kolo) → Síť → **Uspávání Wi-Fi**:

| Položka | Význam |
|---|---|
| ☑ Vypínat Wi-Fi ve spánku | Hlavní vypínač pluginu (výchozí: zapnuto). |
| ◉ Po probuzení zapnout, jen pokud byla zapnutá | Výchozí režim. |
| ○ Po probuzení zapnout vždy | Wi-Fi se zapne po každém probuzení. |

Dlouhým podržením položky se zobrazí nápověda.

Texty se řídí jazykem KOReaderu. Zatím je k dispozici čeština a angličtina, pro ostatní jazyky angličtina.

### Vztah k vestavěným volbám KOReaderu (menu Síť)

- **Obnova Wi-Fi po probuzení** (anglicky *Restore Wi-Fi connection on resume*): může být zapnutá současně
  s pluginem. Wi-Fi se pak po probuzení obnoví jen jednou, plugin pozná, že to už dělá KOReader.
  Plugin vypíná Wi-Fi tak, aby tuhle volbu nerozbil.
- **Při neaktivitě zakázat připojení Wi-Fi**: s pluginem nesouvisí. Hlídá jen dobu, kdy čtečku používáš.
  Na Kindlu navíc podle nápovědy KOReaderu nejspíš nefunguje spolehlivě.

## Jak ověřit, že funguje

Plugin zapisuje do souboru **`koreader/crash.log`** na Kindlu. Tyhle řádky se zapisují i bez zapnutého ladicího logu:

```
WifiSleep: turning Wi-Fi off during sleep      ← 15 s po uspání
WifiSleep: restoring Wi-Fi after wake-up        ← po probuzení
```

Doporučený postup:
1. Zapni Wi-Fi a uspi čtečku. Počkej aspoň 30 s a probuď ji.
   V logu musí být oba řádky a do pár sekund má být Wi-Fi připojená (Síť → Informace o síti).
2. Uspi a do 10 s probuď. Wi-Fi se nemá vypnout ani znovu připojovat.
3. Vypni Wi-Fi, uspi a probuď.
   - V režimu „jen pokud byla zapnutá“ musí zůstat vypnutá.
   - V režimu „vždy“ se musí zapnout.

Podrobnější průběh (proč plugin něco neudělal) uvidíš po zapnutí ladicího logu:
Nástroje → Další nástroje → Developer options → *Enable debug logging*. Řádky začínají `WifiSleep:`.

Úsporu baterie můžeš porovnat ve vestavěném pluginu **Battery statistics** (menu Nástroje).
Sleduj spotřebu ve spánku (%/h) s pluginem a bez něj.

## Úprava

- **Prodleva před vypnutím:** konstanta `OFF_DELAY_S` v `wifisleep.koplugin/main.lua` (výchozí 15 s).
  Nedávej víc než asi 45 s. Kindle by mezitím mohl usnout dřív, než se Wi-Fi vypne.
- **Další jazyk:** do `wifisleep.koplugin/wifisleep_l10n.lua` přidej tabulku s kódem jazyka (např. `de`)
  se stejnými anglickými klíči jako u `cs`.

## Stav

Plugin je napsaný podle zdrojového kódu KOReaderu (master, prosinec 2026). Na reálném Kindlu zatím **nebyl
vyzkoušený**. Pokud se něco nebude chovat podle popisu, přilož `koreader/crash.log` se zapnutým ladicím logem.
