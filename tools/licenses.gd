extends SceneTree
## Writes THIRD_PARTY_LICENSES.txt: the texts that must travel with the game. godot --headless --path . -s res://tools/licenses.gd
func _init() -> void:
	var o := "LAST CALL - licences of the parts made by others\nWho made the models, pictures, sounds and music: see CREDITS.txt.\n"
	var line := "\n" + "=".repeat(78) + "\n"
	o += line + "Godot Engine %s\n\n" % Engine.get_version_info().string + Engine.get_license_text() + "\n"
	o += line + "Fonts\n\nOld Standard TT: Copyright 2011 The Old Standard Project Authors (amkryukov@gmail.com), SIL OFL 1.1\nKalam: Copyright (c) 2014 Indian Type Foundry (info@indiantypefoundry.com), SIL OFL 1.1\nDSEG14: Copyright (c) 2018, keshikan (http://www.keshikan.net), with Reserved Font Name \"DSEG\", SIL OFL 1.1\nUltra: Copyright (c) 2010 by Brian J. Bonislawsky DBA Astigmatic (AOETI), Apache 2.0\n"
	o += line + "Player movement: based on the \"player-controller\" of GodotPrompter, MIT\n\n%s\n" % FileAccess.get_file_as_string("res://tools/godotprompter_license.txt")
	o += line + "Parts inside Godot Engine\n\n"
	for c in Engine.get_copyright_info():
		o += "- %s\n" % c.name
		for p in c.parts:
			for x in p.copyright: o += "    (c) %s\n" % x
			o += "    Licence: %s\n" % p.license
	var i := Engine.get_license_info()
	for k in i:
		o += line + "Licence text: %s\n\n%s\n" % [k, i[k]]
	var f := FileAccess.open("res://THIRD_PARTY_LICENSES.txt", FileAccess.WRITE)
	f.store_string(o)
	f.close()
	print("written ", o.length())
	quit()
