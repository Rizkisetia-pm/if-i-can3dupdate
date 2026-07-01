extends CanvasLayer

@onready var health_bar = $HealtBar # Sesuaikan dengan jalur bar milikmu
@onready var game_over_panel = $GameOverPanel
@onready var victory_panel = $VictoryPanel

# --- NODE BARU UNTUK PAUSE MENU ---
@onready var pause_menu = $PauseMenu
@onready var save_button = $PauseMenu/VBoxContainer/SaveButton
@onready var load_button = $PauseMenu/VBoxContainer/LoadButton
@onready var exit_button = $PauseMenu/VBoxContainer/ExitButton

func _ready() -> void:
	game_over_panel.hide()
	victory_panel.hide()
	pause_menu.hide() # Sembunyikan menu di awal
	
	# Sambungkan tombol menu ke fungsinya masing-masing lewat kode
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	# "ui_cancel" adalah shortcut bawaan Godot untuk tombol ESC
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause() -> void:
	var status_baru = not get_tree().paused
	get_tree().paused = status_baru
	
	if status_baru:
		pause_menu.show()
		# --- BEBASKAN MOUSE agar bisa klik tombol menu ---
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE 
	else:
		pause_menu.hide()
		# --- KUNCI MOUSE KEMBALI agar kamera bisa digerakkan ---
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED 

func setel_hp_maksimal(maks: float):
	health_bar.max_value = maks
	health_bar.value = maks
	game_over_panel.hide()
	victory_panel.hide()
	pause_menu.hide()
	# --- PENTING: Pastikan mouse langsung mengunci saat game pertama dimulai / di-reload ---
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func update_hp(nilai_baru: float):
	health_bar.value = nilai_baru

func munculkan_game_over() -> void:
	game_over_panel.show()

func tampilkan_victory_sebentar() -> void:
	victory_panel.show()
	await get_tree().create_timer(3.0).timeout
	victory_panel.hide()

# --- FUNGSI TOMBOL PAUSE MENU ---
func _on_save_pressed() -> void:
	SaveManager.save_game()
	toggle_pause() # Tutup menu dan lanjutkan game setelah save

func _on_load_pressed() -> void:
	SaveManager.load_game()
	# Fungsi resume sudah ditangani di dalam SaveManager saat load scene selesai

func _on_exit_pressed() -> void:
	get_tree().quit() # Keluar dari game total
