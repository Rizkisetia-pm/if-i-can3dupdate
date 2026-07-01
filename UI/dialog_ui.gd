extends CanvasLayer

@onready var panel = $Panel 
@onready var nama_npc = $Panel/NamaNPC
@onready var teks_dialog = $Panel/TeksDialog

var daftar_kalimat: Array = []
var index_sekarang: int = 0
var sedang_aktif: bool = false

func _ready() -> void:
	panel.hide()

func tampilkan_dialog(nama: String, kalimat: Array) -> void:
	if kalimat.is_empty():
		return
		
	nama_npc.text = nama
	daftar_kalimat = kalimat
	index_sekarang = 0
	teks_dialog.text = daftar_kalimat[index_sekarang]
	
	panel.show()
	sedang_aktif = true # Menandakan dialog sedang berjalan

func _unhandled_input(event: InputEvent) -> void:
	# Jika dialog sedang aktif dan tombol Enter ditekan, lanjut ke kalimat berikutnya
	if event.is_action_pressed("interact") and sedang_aktif:
		lanjutkan_dialog()

func lanjutkan_dialog() -> void:
	index_sekarang += 1 # Maju ke kalimat selanjutnya
	
	# Cek apakah masih ada kalimat tersisa
	if index_sekarang < daftar_kalimat.size():
		teks_dialog.text = daftar_kalimat[index_sekarang]
	else:
		# Kalau kalimat sudah habis, tutup dialog
		tutup_dialog()

func tutup_dialog() -> void:
	panel.hide()
	sedang_aktif = false
	daftar_kalimat.clear()
