extends NpcDasar # ⬅️ Kunci rahasianya: mewarisi sifat NpcDasar!

@export var dialog_santai: Array[String] = [
	"Halo ksatria!",
	"Kudengar cuaca di luar benteng sedang tidak bersahabat.",
	"Hati-hatilah dalam perjalananmu."
]

func _unhandled_input(event: InputEvent) -> void:
	# Cek apakah Elso menekan E, ada di dekat NPC, dan dialog sedang tidak aktif
	if event.is_action_pressed("interact") and player_di_dekat_npc and not DialogManager.sedang_aktif:
		
		# Panggil fungsi yang ada di NpcDasar
		putar_suara_vokal() 
		
		# Panggil UI Dialog
		DialogManager.tampilkan_dialog(nama_npc, dialog_santai)
		get_viewport().set_input_as_handled()
