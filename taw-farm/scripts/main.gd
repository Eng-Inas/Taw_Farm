extends Control
## Taw-Farm - واجهة اللعبة كلها مبنية بالكود (placeholders بالإيموجي لحد ما الرسومات تجهز)

const LETTERS := [
    {"l": "أ", "w": "أرنب", "e": "🐰"}, {"l": "ب", "w": "بطة", "e": "🦆"},
    {"l": "ت", "w": "تفاحة", "e": "🍎"}, {"l": "ج", "w": "جمل", "e": "🐪"},
    {"l": "ح", "w": "حصان", "e": "🐴"}, {"l": "د", "w": "دجاجة", "e": "🐔"},
    {"l": "ف", "w": "فيل", "e": "🐘"}, {"l": "ق", "w": "قطة", "e": "🐱"},
]
const FREE_LETTERS := 3
const SHOP := [
    {"id": "flower", "e": "🌻", "price": 5}, {"id": "tree", "e": "🌳", "price": 10},
    {"id": "house", "e": "🏠", "price": 20}, {"id": "cow", "e": "🐄", "price": 30},
]

var content: VBoxContainer
var coins_label: Label
var limit_shown := false

func _ready() -> void:
    var bg := ColorRect.new()
    bg.color = Color("#CDEFB2")
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    for s in ["left", "right", "top", "bottom"]:
        margin.add_theme_constant_override("margin_" + s, 32)
    add_child(margin)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 24)
    margin.add_child(col)
    var top := HBoxContainer.new()
    col.add_child(top)
    coins_label = _label("", 44)
    coins_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(coins_label)
    top.add_child(_button("👨‍👩‍👧 للأهل", func(): _gate(_show_parent), 32, 80))
    content = VBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 24)
    col.add_child(content)
    _show_home()

func _process(_d: float) -> void:
    coins_label.text = "🪙 %d" % GameState.coins
    if GameState.time_up() and not limit_shown:
        limit_shown = true
        _show_limit()

# ---------- helpers ----------
func _clear() -> void:
    for c in content.get_children():
        content.remove_child(c)
        c.queue_free()

func _label(text: String, size := 40) -> Label:
    var l := Label.new()
    l.text = text
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", Color("#2B3A1F"))
    return l

func _button(text: String, cb: Callable, size := 40, height := 120) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(0, height)
    b.add_theme_font_size_override("font_size", size)
    b.pressed.connect(cb)
    return b

func _feedback(msg: String, next: Callable) -> void:
    _clear()
    content.add_child(_label(msg, 56))
    content.add_child(_button("▶️ كمّل", next, 44))

func _back() -> void:
    content.add_child(_button("⬅️ رجوع", _show_home, 32, 80))

# ---------- screens ----------
func _show_home() -> void:
    _clear()
    content.add_child(_label("🐥 Taw-Farm", 72))
    content.add_child(_button("🌾 أطعم زيزو بالحروف", _show_letters, 44))
    content.add_child(_button("🥚 العب بالأرقام", _show_numbers, 44))
    content.add_child(_button("🏡 مزرعتي", _show_farm, 44))

func _show_letters() -> void:
    _clear()
    var pool: Array = LETTERS if GameState.is_premium else LETTERS.slice(0, FREE_LETTERS)
    var item: Dictionary = pool.pick_random()
    content.add_child(_label("زيزو جعان! 🐥", 52))
    content.add_child(_label(item.e, 160))
    content.add_child(_label("%s ... بيبدأ بحرف إيه؟" % item.w, 40))
    var options: Array = [item.l]
    while options.size() < 3:
        var l: String = LETTERS.pick_random().l
        if not options.has(l):
            options.append(l)
    options.shuffle()
    for o in options:
        content.add_child(_button(o, _answer_letter.bind(o, item), 64))
    _back()

func _answer_letter(chosen: String, item: Dictionary) -> void:
    if chosen == item.l:
        GameState.add_coins(5)
        GameState.learn(item.l)
        _feedback("🎉 برافو! +5 عملات", _show_letters)
    else:
        _feedback("حاول تاني 💪", _show_letters)

func _show_numbers() -> void:
    _clear()
    var n := randi_range(1, 5)
    content.add_child(_label("عدّ البيض 🥚", 52))
    content.add_child(_label("🥚".repeat(n), 100))
    var options: Array = [n]
    while options.size() < 3:
        var x := randi_range(1, 6)
        if not options.has(x):
            options.append(x)
    options.shuffle()
    for o in options:
        content.add_child(_button(str(o), _answer_number.bind(o, n), 64))
    _back()

func _answer_number(chosen: int, correct: int) -> void:
    if chosen == correct:
        GameState.add_coins(5)
        _feedback("🎉 برافو! +5 عملات", _show_numbers)
    else:
        _feedback("حاول تاني 💪", _show_numbers)

func _show_farm() -> void:
    _clear()
    content.add_child(_label("🏡 مزرعتي", 56))
    var owned := ""
    for it in SHOP:
        if GameState.owned_items.has(it.id):
            owned += it.e + " "
    content.add_child(_label(owned if owned != "" else "المزرعة فاضية.. اشتري حاجة!", 72))
    for it in SHOP:
        if not GameState.owned_items.has(it.id):
            content.add_child(_button("%s   🪙 %d" % [it.e, it.price], _buy.bind(it), 40, 100))
    _back()

func _buy(it: Dictionary) -> void:
    if GameState.spend(it.price):
        GameState.owned_items.append(it.id)
        GameState.save_game()
        _show_farm()
    else:
        _feedback("محتاج عملات أكتر.. العب شوية! 🌾", _show_home)

# ---------- حد اللعب اليومي ----------
func _show_limit() -> void:
    _clear()
    content.add_child(_label("كفاية لعب النهاردة 🌙\nزيزو نام.. نشوفك بكرة!", 56))

# ---------- بوابة الأهل ----------
func _gate(on_pass: Callable) -> void:
    _clear()
    var a := randi_range(6, 9)
    var b := randi_range(6, 9)
    content.add_child(_label("👨‍👩‍👧 للأهل فقط\nكم ناتج %d × %d ؟" % [a, b], 44))
    var input := LineEdit.new()
    input.custom_minimum_size = Vector2(0, 100)
    input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
    input.add_theme_font_size_override("font_size", 48)
    content.add_child(input)
    var check := func():
        if input.text.strip_edges() == str(a * b):
            on_pass.call()
        else:
            _show_home()
    content.add_child(_button("تأكيد", check, 40))
    _back()

func _show_parent() -> void:
    _clear()
    content.add_child(_label("📊 لوحة الأهل", 52))
    content.add_child(_label("الحروف اللي اتعلمها: %d من %d\nالعملات: %d" % [
        GameState.letters_learned.size(), LETTERS.size(), GameState.coins], 40))
    content.add_child(_label("الاشتراك: مفعّل ✅" if GameState.is_premium else "النسخة المجانية (3 حروف)", 40))
    if not GameState.is_premium:
        content.add_child(_button("⭐ اشترك (تجريبي)", _subscribe, 40))
    content.add_child(_button("➕ 5 دقايق لعب إضافية", _extend, 36, 100))
    _back()

func _subscribe() -> void:
    # TODO: استبدلي ده بالشراء الحقيقي (RevenueCat) قبل النشر - شوفي README
    GameState.is_premium = true
    GameState.save_game()
    _show_parent()

func _extend() -> void:
    GameState.play_seconds_today = maxf(0.0, GameState.play_seconds_today - GameState.DAILY_LIMIT_SEC)
    limit_shown = false
    _show_home()
