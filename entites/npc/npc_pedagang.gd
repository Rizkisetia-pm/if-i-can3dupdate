extends NpcDasar

# Kita buat "kabel" untuk menyambungkan NPC ini ke UI Toko di Inspector
@export var shop_ui: CanvasLayer 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and player_di_dekat_npc:
		
		# Cek apakah kabel shop_ui sudah tersambung dan toko sedang tutup
		if shop_ui != null and not shop_ui.visible:
			putar_suara_vokal() # Sapaan ramah dari pedagang
			
			# Buka toko dan munculkan kursor mouse
			shop_ui.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
			get_viewport().set_input_as_handled()
