extends CanvasLayer

# Ambil referensi ke Label Detail Quest (pastikan jalurnya sesuai dengan susunan nodemu)
@onready var label_detail_quest: Label = $MarginContainer/QuestTracker/LabelDetailQuest
@onready var label_gold_hud: Label = $GoldContainer/LabelGoldHUD
@onready var inventory_panel: PanelContainer = $InventoryPanel
@onready var grid_tas: GridContainer = $InventoryPanel/VBoxContainer/GridTas

func _ready() -> void:
	add_to_group("hud_group")
	# Sembunyikan tas saat pertama kali game dimulai
	inventory_panel.hide()
	# Cara aman dan simpel untuk cek apakah QuestManager si Autoload sudah aktif
	if has_node("/root/QuestManager"):
		# Hubungkan signal dari QuestManager ke fungsi di HUD ini
		QuestManager.quest_updated.connect(_on_quest_updated)
		
		# Tampilkan misi aktif saat pertama kali game dibuka
		update_tampilan_quest()
	else:
		print("Peringatan: QuestManager tidak ditemukan di Autoload!")

func update_tampilan_quest() -> void:
	# Ambil teks misi deskripsi saat ini dari QuestManager
	# (Asumsi kita punya fungsi 'get_misi_aktif' di QuestManager)
	if QuestManager.has_method("get_misi_aktif"):
		label_detail_quest.text = QuestManager.get_misi_aktif()
	else:
		label_detail_quest.text = "- Belum ada misi -"

# Fungsi ini akan otomatis berjalan setiap kali QuestManager mengirim sinyal "quest_updated"
func _on_quest_updated() -> void:
	update_tampilan_quest()
	
# Fungsi ini berjalan terus-menerus setiap frame
func _process(_delta: float) -> void:
	# Pastikan GameManager ada sebelum mengambil nilai gold
	if has_node("/root/GameManager"):
		label_gold_hud.text = "Gold: " + str(GameManager.gold)

# === 🚨 LOGIKA DETEKSI TOMBOL "I" UNTUK BUKA/TUTUP TAS ===
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"): # Kita akan daftarkan tombol "I" setelah ini
		if inventory_panel.visible:
			inventory_panel.hide()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED # Kunci mouse lagi
		else:
			update_tampilan_tas()
			inventory_panel.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE # Munculkan mouse agar bisa klik item

# === 🚨 SINKRONISASI ISI TAS DARI GAMEMANAGER ===
func update_tampilan_tas() -> void:
	# 1. Bersihkan sisa visual lama
	for child in grid_tas.get_children():
		child.queue_free()
	
	# 2. Gambar ulang isi tas dari GameManager
	if has_node("/root/GameManager"):
		for item in GameManager.inventory:
			var slot_baru = Button.new()
			slot_baru.text = item
			slot_baru.custom_minimum_size = Vector2(100, 50)
			grid_tas.add_child(slot_baru)
			
			# Sihir Utama: Sambungkan klik tombol langsung ke fungsi pakai item via Lambda
			slot_baru.pressed.connect(func(): 
				GameManager.gunakan_item(item)
			)
