extends Node
## حالة اللعبة والحفظ المحلي (Autoload باسم GameState)

const SAVE_PATH := "user://taw_save.json"
const DAILY_LIMIT_SEC := 300.0  # ٥ دقايق لعب في اليوم

var coins := 0
var letters_learned: Array = []
var owned_items: Array = []
var is_premium := false
var play_seconds_today := 0.0
var last_day := ""

func _ready() -> void:
    load_game()

func _process(delta: float) -> void:
    play_seconds_today += delta

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        save_game()

func time_up() -> bool:
    return play_seconds_today >= DAILY_LIMIT_SEC

func add_coins(n: int) -> void:
    coins += n
    save_game()

func spend(n: int) -> bool:
    if coins < n:
        return false
    coins -= n
    save_game()
    return true

func learn(letter: String) -> void:
    if not letters_learned.has(letter):
        letters_learned.append(letter)
        save_game()

func save_game() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f == null:
        return
    f.store_string(JSON.stringify({
        "coins": coins, "letters_learned": letters_learned,
        "owned_items": owned_items, "is_premium": is_premium,
        "play_seconds": play_seconds_today,
        "last_day": Time.get_date_string_from_system(),
    }))

func load_game() -> void:
    last_day = Time.get_date_string_from_system()
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    var d = JSON.parse_string(f.get_as_text())
    if typeof(d) != TYPE_DICTIONARY:
        return
    coins = int(d.get("coins", 0))
    letters_learned = d.get("letters_learned", [])
    owned_items = d.get("owned_items", [])
    is_premium = bool(d.get("is_premium", false))
    if d.get("last_day", "") == last_day:
        play_seconds_today = float(d.get("play_seconds", 0))
