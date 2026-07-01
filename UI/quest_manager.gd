extends Node

signal quest_updated

# Database Quest (Bisa diisi banyak quest)
var database_quest = {
	"misi_awal": {
		"title": "Membasmi Hama",
		"target": 3,
		"dialog_awal": ["Tolong basmi 3 hama di ladang!", "Desa ini terancam kelaparan."],
		"dialog_progres": ["Bagaimana? Apa hama sudah dibasmi?"],
		"dialog_selesai": ["Terima kasih ksatria, ini imbalanmu!"]
	},
	"misi_raja": {
		"title": "Pengiriman Penting",
		"target": 1,
		"dialog_awal": ["Bisa antarkan surat ini ke kota?"],
		"dialog_progres": ["Apakah suratnya sudah sampai?"],
		"dialog_selesai": ["Kerja bagus!"]
	}
}

# Status quest yang sedang berjalan (dikunci per ID)
var quest_state = {} 

# Fungsi ini dipanggil HUD untuk tahu misi apa yang lagi aktif sekarang
func get_misi_aktif() -> String:
	for id in quest_state.keys():
		if not quest_state[id]["selesai"]:
			var data = get_quest_data(id)
			var progress = quest_state[id]["jumlah"]
			var target = data["target"]
			return data["title"] + " (" + str(progress) + "/" + str(target) + ")"
	
	return "- Belum ada misi -"

func get_quest_data(id: String):
	return database_quest.get(id)

func cek_status_quest(id: String) -> String:
	# Kalau belum ada di dictionary, berarti belum diambil
	if not quest_state.has(id):
		return "belum_diambil"
	
	var state = quest_state[id]
	if state["selesai"]:
		return "selesai"
	else:
		return "aktif"

func mulai_quest(id: String):
	quest_state[id] = {"jumlah": 0, "selesai": false}
	print("Quest ", id, " dimulai!")
	quest_updated.emit()

func tambah_kill(id: String):
	if quest_state.has(id) and not quest_state[id]["selesai"]:
		quest_state[id]["jumlah"] += 1
		if quest_state[id]["jumlah"] >= database_quest[id]["target"]:
			quest_state[id]["selesai"] = true
			print("Quest ", id, " Selesai!")
		quest_updated.emit()

func reset_quest(id: String):
	if quest_state.has(id):
		quest_state.erase(id) # Menghapus data quest spesifik
		print("Quest ", id, " telah direset.")
		quest_updated.emit()
