extends Node

const SAVE_PATH = "user://savegame.data"

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data_simpanan = {
			"quest_aktif": QuestManager.quest_aktif,
			"jumlah_kill": QuestManager.jumlah_kill,
			"quest_selesai": QuestManager.quest_selesai
		}
		file.store_var(data_simpanan)
		file.close()
		print("💾 GAME BERHASIL DISIMPAN VIA MENU!")

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("❌ Tidak ada data simpanan ditemukan!")
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data_simpanan = file.get_var()
		file.close()

		QuestManager.quest_aktif = data_simpanan.get("quest_aktif", false)
		QuestManager.jumlah_kill = data_simpanan.get("jumlah_kill", 0)
		QuestManager.quest_selesai = data_simpanan.get("quest_selesai", false)
		
		print("📂 GAME BERHASIL DIMUAT VIA MENU!")
		
		# Pastikan game tidak membeku saat scene dimuat ulang
		get_tree().paused = false
		get_tree().reload_current_scene()
