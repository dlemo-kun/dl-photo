extends Control

@onready var visor = $Visor
@onready var index: Label = $Index

var lista_imagenes: Array = []
var indice_actual: int = 0
var directorio_actual: String = ""

# Variables para el Zoom
var zoom_step: float = 0.1
var zoom_min: float = 0.1
var zoom_max: float = 5.0

func _ready():
	# Configurar el pivot al centro para que el zoom sea natural
	visor.pivot_offset = get_viewport_rect().size / 2
	
	var args = OS.get_cmdline_args()
	if args.size() > 0:
		preparar_galeria(args[-1])

func preparar_galeria(ruta_archivo: String):	
	directorio_actual = ruta_archivo.get_base_dir()
	var nombre_abierto = ruta_archivo.get_file()
	
	var dir = DirAccess.open(directorio_actual)
	if dir:
		dir.list_dir_begin()
		var file = dir.get_next()
		while file != "":
			if !dir.current_is_dir() and file.get_extension().to_lower() in ["png","jpg","jpeg","webp","svg"]:
				lista_imagenes.append(file)
			file = dir.get_next()
		
		lista_imagenes.sort()
		if !nombre_abierto: nombre_abierto = lista_imagenes[indice_actual]
		indice_actual = lista_imagenes.find(nombre_abierto)
		actualizar_imagen()

func _input(event):
	if event.is_action_pressed("r"):
		cambiar_imagen(1)
	if event.is_action_pressed("l"):
		cambiar_imagen(-1)
	if event.is_action_pressed("u"):
		ajustar_zoom(zoom_step)
	if event.is_action_pressed("d"):
		ajustar_zoom(-zoom_step)
	if event.is_action_pressed("rr"):
		rotate_imagen(1)
	if event.is_action_pressed("lr"):
		rotate_imagen(-1)
	if event.is_action_pressed("fs"):
		toggle_fullscreen()
	if event.is_action_pressed("t"):
		index.visible = !index.visible
		
	if event is InputEventMouseButton:
		if event.is_pressed():
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				ajustar_zoom(zoom_step)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				ajustar_zoom(-zoom_step)
				
		if event is InputEventMouseButton and event.double_click:
			toggle_fullscreen()

func rotate_imagen(dir: int):
	visor.rotation += deg_to_rad(90 * dir)

func ajustar_zoom(delta: float):
	var nuevo_zoom = clamp(visor.scale.x + delta, zoom_min, zoom_max)
	visor.scale = Vector2(nuevo_zoom, nuevo_zoom)

func cambiar_imagen(dir: int):
	if lista_imagenes.size() == 0: return
	indice_actual = (indice_actual + dir + lista_imagenes.size()) % lista_imagenes.size()
	# Resetear zoom al cambiar de imagen
	visor.scale = Vector2.ONE
	actualizar_imagen()

func actualizar_imagen():
	var ruta = directorio_actual + "/" + lista_imagenes[indice_actual]
	var img = Image.load_from_file(ruta)
	if img:
		visor.texture = ImageTexture.create_from_image(img)
		index.text = " [" + str(indice_actual + 1) + "/" + str(lista_imagenes.size()) + "]"
		get_window().title = "dl-photo - " + lista_imagenes[indice_actual]
	else:
		preparar_galeria(ruta)

func toggle_fullscreen():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
