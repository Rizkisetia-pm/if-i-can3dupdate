extends Node

# Uang/Gold milik Elso
var gold: int = 100 
var inventory: Array[String] = []

func tambah_item(nama_item: String) -> void:
	inventory.append(nama_item)
	print("Item masuk tas: ", nama_item)
	print("Isi tas sekarang: ", inventory)

func tambah_gold(jumlah: int) -> void:
	gold += jumlah
	print("Gold bertambah! Total sekarang: ", gold)

func kurangi_gold(jumlah: int) -> bool:
	if gold >= jumlah:
		gold -= jumlah
		print("Transaksi berhasil! Sisa gold: ", gold)
		return true # Uang cukup, kembalikan 'true'
	else:
		print("Uang tidak cukup!")
		return false # Uang kurang, kembalikan 'false'

# Fungsi untuk memproses penggunaan item
# Fungsi untuk memproses penggunaan item
func gunakan_item(nama_item: String) -> void:
	if inventory.has(nama_item):
		# Cari node Player di dalam Map secara aman
		var player_node = get_tree().root.find_child("CharacterBody3D", true, false) 
		# Catatan: Jika nama node Player Anda di scene menggunakan nama lain (misal "Elso"), ganti tulisan "Player" di atas.

		# Skenario 1: Jika itemnya adalah Potion
		if nama_item == "Potion Kesehatan":
			if player_node:
				# Cek apakah Player sudah mati, kalau sudah mati jangan buang potion
				if player_node.is_dead:
					print("Elso sudah gugur, Potion tidak ada efeknya!")
					return
				
				# Cek apakah HP Player sudah penuh (5)
				if player_node.hp >= 5:
					print("HP Elso sudah penuh! Potion disimpan kembali.")
					return # Keluar dari fungsi, item tidak jadi dihapus
				
				# Panggil fungsi heal milik Player secara langsung!
				player_node.heal(2) # Menyembuhkan 2 HP (sesuaikan angkanya)
			else:
				print("Player tidak ditemukan di map!")
				return

		# 1. Hapus 1 item dari array tas HANYA jika berhasil digunakan
		inventory.erase(nama_item)
		print("Menggunakan item: ", nama_item)
		print("Sisa tas: ", inventory)
			
		# 3. Minta HUD gambar ulang tas
		var semua_canvas = get_tree().get_nodes_in_group("hud_group")
		for node in semua_canvas:
			if node.has_method("update_tampilan_tas"):
				node.update_tampilan_tas()
				return
