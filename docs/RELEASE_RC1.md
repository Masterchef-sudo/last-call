# Last Call 2.1 RC1: laidiena atskaite (28.12.2026.)

Zars `godot-mcp`. `v2` un `main` nav mainīti. Nekas nav apvienots.

## Eksporta filtrs (`tools/export_presets.cfg`)
- `exclude_filter` tagad: `addons/*,tools/*,docs/*,test.*,override.cfg,*.md`
- Exe nosaukums, versija 2.1.0.0, ikona un autors (`modify_resources=true`). Pirms tam Windows rādīja "Godot Engine".

## Licences
- `LICENSE`: spēle, visas tiesības aizsargātas. **Autora vārdu pārbaudi pats** (tagad: Masterchef-sudo).
- `THIRD_PARTY_LICENSES.txt`: Godot, fonti (OFL, Apache), GodotPrompter (MIT). Atjaunot: `godot --headless --path . -s res://tools/licenses.gd`
- `CREDITS.txt`: modeļi, mūzika, skaņas (CC BY 4.0, CC0, MIT). Visi trīs faili iet zip blakus exe.
- `addons/godot_mcp`: autora repozitorijā licences nav. Exe failā tā nav, bet zarā `godot-mcp` ir. Ja repozitorijs ir publisks, addonu pirms laidiena izņemt vai palūgt autoram licenci.

## Versija
- `project.godot`: `2.1 RC1`, redzama iestatījumos.

## Pārbaude
- `python3 tools/check_build.py "Last Call_v2.1_RC1.exe"`
