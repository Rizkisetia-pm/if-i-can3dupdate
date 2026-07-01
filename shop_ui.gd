extends CanvasLayer

@onready var label_gold = $Panel/LabelGold

func _ready() -> void:
	# Toko otomatis disembunyikan saat game baru mulai
	hide()
	
func _process(_delta: float) -> void:
	# Kita hanya update teksnya kalau jendelanya sedang tampil
	if visible:
		label_gold.text = "Saldo: " + str(GameManager.gold) + " Gold"


func _on_button_pressed() -> void:
	hide() # Sembunyikan jendela toko
	
	# Kunci kembali mouse agar Elso bisa memutar kamera lagi
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_btn_potion_pressed() -> void:
	var harga_potion: int = 50
	var nama_barang: String = "Potion Kesehatan"
	
	# Transaksi diproses
	if GameManager.kurangi_gold(harga_potion):
		# Masukkan barang ke tas
		GameManager.tambah_item(nama_barang)
		
		# Kasih pesan sukses di layar (opsional, bisa ditambah Label status)
		print("Berhasil beli: ", nama_barang)
	else:
		print("Uang tidak cukup!")
