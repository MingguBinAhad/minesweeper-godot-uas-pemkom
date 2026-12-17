extends Control

const UKURAN_BARIS: int = 8
const UKURAN_KOLOM: int = 8
const JUMLAH_BOM: int = 10
const KODE_BOM: int = -1

var matriks_papan: Array = []

@onready var input_nama: LineEdit = $VBoxContainer/HBoxContainer/InputNama
@onready var tombol_mulai: Button = $VBoxContainer/HBoxContainer/TombolMulai
@onready var daftar_riwayat: ItemList = $VBoxContainer/DaftarRiwayat
@onready var grid: GridContainer = $VBoxContainer/GridContainer
@onready var label_status: Label = $VBoxContainer/LabelStatus

var matriks_tombol: Array = []
var matriks_terbuka: Array = []
var matriks_bendera: Array = []

var game_over: bool = false
var sel_terbuka: int = 0
var sisa_bendera: int = JUMLAH_BOM

var nama_pemain: String = "ANONIM"
var riwayat_skor: Array[String] = []
var jumlah_ronde: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	tombol_mulai.pressed.connect(mulai_permainan)
	mulai_permainan()

func mulai_permainan() -> void:
	var teks_input: String = input_nama.text.strip_edges()
	if teks_input.is_empty():
		nama_pemain = "ANONIM"
	else:
		nama_pemain = teks_input.to_upper().left(12)
		
	game_over = false
	sel_terbuka = 0
	sisa_bendera = JUMLAH_BOM
	jumlah_ronde += 1
	
	buat_matriks_kosong()
	sebar_bom()
	hitung_angka_tetangga()
	#cetak_matriks_debug()
	buat_papan_ui()
	perbarui_status()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func buat_matriks_kosong() -> void:
	matriks_papan.clear()
	for r in range(UKURAN_BARIS):
		var baris: Array =[]
		for c in range(UKURAN_KOLOM):
			baris.append(0)
		matriks_papan.append(baris)
		
func sebar_bom() -> void:
	var bom_terpasang: int = 0
	while bom_terpasang < JUMLAH_BOM:
		var r: int = randi() % UKURAN_BARIS
		var c: int = randi() % UKURAN_KOLOM
		if matriks_papan[r][c] != KODE_BOM:
			matriks_papan[r][c] = KODE_BOM
			bom_terpasang += 1
			
func hitung_angka_tetangga() -> void:
	for r in range(UKURAN_BARIS):
		for c in range(UKURAN_KOLOM):
			if matriks_papan[r][c] == KODE_BOM:
				continue
				
			var total_bom: int = 0
			for dr in range(-1, 2):
				for dc in range (-1, 2):
					if dr == 0 and dc == 0:
						continue
						
					var nr: int = r + dr
					var nc: int = c + dc
					
					if nr >= 0 and nr < UKURAN_BARIS and nc >= 0 and nc < UKURAN_KOLOM:
						if matriks_papan[nr][nc] == KODE_BOM:
							total_bom += 1
							
			matriks_papan[r][c] = total_bom
			
#func cetak_matriks_debug() -> void:
	pass
	'''print("=== PAPAN MINESWEEPER (DEBUG) ===")
	for r in range(UKURAN_BARIS):
		var teks_baris: String = ""
		for c in range(UKURAN_KOLOM):
			if matriks_papan[r][c] == KODE_BOM:
				teks_baris += " * "
			else:
				teks_baris += " " + str(matriks_papan[r][c]) + " "
				
		print(teks_baris)'''

func buat_papan_ui() -> void:
	for anak in grid.get_children():
		anak.queue_free()
		
	grid.columns = UKURAN_KOLOM
	matriks_tombol.clear()
	matriks_terbuka.clear()
	matriks_bendera.clear()
	
	for r in range(UKURAN_BARIS):
		var baris_tombol: Array = []
		var baris_terbuka: Array = []
		var baris_bendera: Array = []
		
		for c in range(UKURAN_KOLOM):
			var btn: Button = Button.new()
			btn.custom_minimum_size = Vector2(45, 45)
			btn.gui_input.connect(_saat_tombol_diklik.bind(r, c))
			grid.add_child(btn)
			
			baris_tombol.append(btn)
			baris_terbuka.append(false)
			baris_bendera.append(false)
			
		matriks_tombol.append(baris_tombol)
		matriks_terbuka.append(baris_terbuka)
		matriks_bendera.append(baris_bendera)
		
func _saat_tombol_diklik(event: InputEvent, r: int, c: int) -> void:
	if game_over:
		return
		
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			buka_sel(r, c)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_bendera(r, c)
			
func toggle_bendera(r: int, c: int) -> void:
	if matriks_terbuka[r][c]:
		return
	var btn: Button = matriks_tombol[r][c]
	if matriks_bendera[r][c]:
		matriks_bendera[r][c] = false
		btn.text = ""
		sisa_bendera += 1
	else:
		matriks_bendera[r][c] = true
		btn.text = "🚩"
		sisa_bendera -= 1
		
	perbarui_status()

func buka_sel(r: int, c: int) -> void:
	if r < 0 or r >= UKURAN_BARIS or c < 0 or c >= UKURAN_KOLOM:
		return
	if matriks_terbuka[r][c] or matriks_bendera[r][c]:
		return
	
	matriks_terbuka[r][c] = true
	var btn: Button = matriks_tombol[r][c]
	btn.disabled = true
	
	var nilai: int = matriks_papan[r][c]
	
	if nilai == KODE_BOM:
		btn.text = "💣"
		kalah()
		return
	
	sel_terbuka += 1
	if nilai > 0:
		btn.text = str(nilai)
	else:
		btn.text = ""
		for dr in range(-1, 2):
			for dc in range(-1, 2):
				if dr != 0 or dc != 0:
					buka_sel(r + dr, c + dc)
					
	cek_menang()
	
func cek_menang() -> void:
		var target_sel_aman: int = (UKURAN_BARIS * UKURAN_KOLOM) - JUMLAH_BOM
		if sel_terbuka == target_sel_aman:
			game_over = true
			label_status.text = "MENANG! Semua area aman terbuka."
			simpan_riwayat("MENANG")

func kalah() -> void:
	game_over = true
	label_status.text = "GAME OVER! Kamu terkena bom."
	
	for r in range(UKURAN_BARIS):
		for c in range(UKURAN_KOLOM):
			if matriks_papan[r][c] == KODE_BOM:
				matriks_tombol[r][c].text = "💣"
				
	simpan_riwayat("KALAH")

func perbarui_status() -> void:
	if not game_over:
		label_status.text = "Pemain: " + nama_pemain + " | Sisa Bendera: " + str(sisa_bendera)
		
func simpan_riwayat(hasil: String) -> void:
	var catatan: String = "Ronde %d | %s - %s (%d sel aman)" % [jumlah_ronde, nama_pemain, hasil, sel_terbuka]
	riwayat_skor.append(catatan)
	
	daftar_riwayat.clear()
	for item in riwayat_skor:
		daftar_riwayat.add_item(item)
