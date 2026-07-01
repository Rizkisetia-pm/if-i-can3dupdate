extends NpcDasar

# Pastikan ID di Inspector nanti disesuaikan menjadi "misi_awal" atau sesuai database QuestManager
@export var daftar_quest: Array[String] = ["misi_awal"]

var sudah_victory: bool = false 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and player_di_dekat_npc and not DialogManager.sedang_aktif:
		putar_suara_vokal()
		
		# Ambil ID quest pertama dari daftar untuk mempermudah percabangan dialog awal
		var id_quest = daftar_quest[0] 
		var status_saat_ini = QuestManager.cek_status_quest(id_quest)
		
		# KONDISI 1: Pemain belum pernah mengambil misi ini sama sekali
		if status_saat_ini == "belum_diambil":
			var data_quest = QuestManager.get_quest_data(id_quest)
			if data_quest:
				# Tampilkan dialog awal dari database QuestManager
				DialogManager.tampilkan_dialog(nama_npc, data_quest["dialog_awal"])
				# Daftarkan misi ke dalam sistem agar aktif dan muncul di HUD
				QuestManager.mulai_quest(id_quest)
		
		# KONDISI 2: Misi sedang berjalan tapi belum kelar semua
		elif status_saat_ini == "aktif":
			if not cek_semua_quest_selesai():
				var data_quest = QuestManager.get_quest_data(id_quest)
				DialogManager.tampilkan_dialog(nama_npc, data_quest["dialog_progres"])
			else:
				# Antrean pengaman jika quest_state selesai tapi trigger_victory belum jalan
				trigger_victory()
				
		# KONDISI 3: Semua misi terdeteksi sudah selesai
		elif status_saat_ini == "selesai":
			if not sudah_victory:
				trigger_victory()
			else:
				DialogManager.tampilkan_dialog(nama_npc, ["Terima kasih pahlawan, desa ini aman berkatmu!"])
		
		get_viewport().set_input_as_handled()

# Fungsi untuk mengecek semua quest (Tetap sama)
func cek_semua_quest_selesai() -> bool:
	for id in daftar_quest:
		if QuestManager.cek_status_quest(id) != "selesai":
			return false
	return true

# Fungsi Pemicu Victory (Tetap sama)
func trigger_victory() -> void:
	sudah_victory = true
	var id_quest = daftar_quest[0]
	var data_quest = QuestManager.get_quest_data(id_quest)
	
	# Ambil ucapan terima kasih dari database jika ada
	if data_quest:
		DialogManager.tampilkan_dialog(nama_npc, data_quest["dialog_selesai"])
	else:
		DialogManager.tampilkan_dialog(nama_npc, ["Luar biasa! Semua tugas selesai!"])
	
	await get_tree().create_timer(2.0).timeout
	if HUD.has_method("tampilkan_victory_sebentar"):
		HUD.tampilkan_victory_sebentar() 
	
	for id in daftar_quest:
		QuestManager.reset_quest(id)
