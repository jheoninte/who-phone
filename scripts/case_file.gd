class_name CaseFile
extends RefCounted
## One stranger's phone: who owns it, what is on it, and how it can end. Cases live in scripts/cases/.

## The case whose phone is open. Screens read everything about the owner from here.
static var current: CaseFile

const STORY_IDS := {"addressee": "c1", "lost": "c2", "room": "c3", "dorm": "c4", "taxi": "c5"}

var id := ""
var save_name := ""
var edition_id := "kr"
var pilot_story := {}
var locale_id := "ko"
var photo_assets := {}
var title := ""
## The short name the shop and the list know it by, when it differs from the title.
var subtitle := ""
var blurb := ""
## Shown before opening, for subjects some players would rather avoid.
var notice := ""
## Catalog line on the case list: genre, difficulty, and short tags.
var genre := ""
var level := ""
var tags: Array = []
var price := ""
## Pages shown once, before a fresh phone. Empty means the lock screen comes first.
var prologue: Array = []

## Day, hour, minute, battery. Days count from 1 December 2026, so 0 and below fall in November.
var clock: Array = [1, 0, 0, 50]
var morning_clock: Array = [2, 7, 0, 20]
## Optional fixed story battery readings, each [day, hour, minute, percent].
var battery_timeline: Array = []
var wallpaper := ""
var device_visual := {}
## The home screen's own picture. Empty means the same one as the lock screen.
var home_wallpaper := ""
## [title, when it was set] for the lock screen and the home screen, shown in the settings.
var wall_notes: Array = []
## Darkens the wallpaper behind the home screen so icon names stay readable on a bright photo.
var home_dim := 0.0

var owner := ""
var owner_short := ""
var age := ""
var birthday := ""
var passcode := ""
var passcode_hint := ""
var medical_memo := ""
var emergency_name := ""
var emergency_detail := ""
## Names without a saved contact, drawn as a blank portrait.
var strangers: Array = []
## Each opens either a message thread or its own rows.
var contacts: Array = []
## What the screen says when nobody answers, by name. Anyone else simply does not pick up.
var call_results := {}

var first_thread := ""
var first_text := ""
var caller := ""
var caller_id := ""
var call_lines: Array = []
## thread, accepted, declined
var followup := {}
var missed := 0
var read_mail: Array = []

## "night" and "morning": thread, question and replies. Replies carry the ending they lead to.
var moments := {}
## The night ending that goes on to the morning.
var continues := ""
## "night" and "morning": thread and steps. Someone asks what the records mean, and the player answers
## with a reply and then with the record that proves it. The story question waits until every step is solved.
## A step has ask, choices, proof (record ids that prove it), done, weak and hint, and may have:
## lead (lines sent first), near (record id -> a closer reply than weak), and prompt (asks for the record).
var inquiry := {}
## Shown once after a last ending, to point at the next case: title, body, ending (always shown after it), next, and case (the case the list then puts forward).
var epilogue := {}
## A nameplate the player may put a name on after one ending: ending, scene and at (the blank plate, in photo pixels).
var plate := {}


## What arrives once every ending has been seen: title, from, and body with a blank line between paragraphs.
## What reaches this phone long after its case, once the endings in "needs" are seen. See AfterScreen.
func after() -> Dictionary:
	return {}


## name is what the player put on the nameplate, or nothing. Empty when the case has no letter.
func letter(_name: String) -> Dictionary:
	return {}

var continue_label := "다음 날 아침"
var morning_photo_id := ""
var morning_messages: Array = []
## Other notifications waiting on the morning lock screen.
var morning_notices: Array = []
## One notice about a reserved app, shown once in a calm minute.
var promo := {}

var mail_passcode := ""
var mail_home := ""
var mail_sealed := ""
var mail_prompt := ""
## A wrong mail code that should say more than the usual retry line. Empty means every miss uses the same line.
var mail_decoy := ""
var mail_decoy_hint := ""
## Empty means the album and the locked note use the phone passcode.
var album_passcode := ""
var album_prompt := ""
var note_passcode := ""
var note_prompt := ""
var note_decoy := ""
var note_decoy_hint := ""
var cloud_passcode := ""
var cloud_question := ""
var cloud_status := ""
## Why the locked backup cannot be opened during the night. Empty means it always can.
var cloud_wait := ""
## Wrong codes worth an answer of their own: "lock", "mail" or "cloud", then code -> line.
var decoys := {}
## The clock stops showing later than this during the night, as [day, hour, minute]. Empty means it never stops.
var night_until: Array = []
## Same limit for the next morning, when a case needs one.
var morning_until: Array = []
## Room sound under the phone: [night, morning]. Empty means silence.
var air: Array = []

var map := {}
var weather := {}
var memory := {}
var note_widget := {}
var agenda := ""
## scene, title and caption of what the camera sees. "dark" is the same room with its light off, "morning" the next day.
var camera := {}
var first_shot := 0
var wifi := {}
var charged := ""
## Unsent words left in a conversation, as {thread: text}.
var drafts := {}
## What a careful reader can find, as {by, title, tease}. The record card counts them after an ending.
## by is "read:<id>" for something opened, or "is:<name>" for something that happened in the run.
var secrets: Array = []
## The low battery alert offers this button when a charger lies beside the phone in the story.
var cable := ""
var location := {}
## Apps this owner installed beyond the shared set. Shown under the shared icons.
var extras: Array = []
## Everyday apps that hold no clue. They fill a third home page of their own.
var everyday: Array = []
## Optional app pages for a case whose home layout differs from the default.
var home_pages: Array = []
## Shown in Settings.
var auto_lock := "30초"
## The alert when the player asks which other devices use this account. Empty leaves the row out.
var other_devices := ""
## The owner's own card on top of the contacts: rows and an optional note. Empty leaves it out.
var my_card := {}
var contacts_footer := ""
## Numbers the owner blocked, as {title, sub}. Shown at the end of the recent calls.
var blocked: Array = []
## Text on the evidence bag at an ending. Empty uses the emergency contact.
var seal_label := ""
## The lock screen keeps the words of a message back, and shows only its two newest notices.
var hide_previews := false
var previews := "잠금 해제 시"
## What the owner called this phone in the settings.
var device_name := ""
## Photos the owner gave to people, as name -> scene. Everyone else gets an initial.
var portraits := {}
var avatar_roles := {"mom": "family", "minjae": "family"}
## Shown after an ending: name, role, text, scene, needs ("any", "morning" or an ending id), and
## later (changes for later endings), tally (adds the player's numbers) and next (a case id).
var people: Array = []
## Short line under the owner's name in Settings.
var account := "계정, 클라우드"
## Shown in Settings, under 이 휴대폰에 관하여.
var storage := "128GB 중 96GB 사용"
## Mundane library photos. They are not story evidence. Those of people ("me_") can still be sent, to hear about them.
var life: Array = []
## Content for each extra app: title and rows of [heading, detail], or [heading, detail, text] when a row opens.
var pockets := {}


## One search, post or voice memo that can be sent on its own. Empty when the id is not one of those.
func pocket_entry(entry_id: String) -> Dictionary:
	for day in pockets.get("browser", {}).get("days", []):
		for entry in day["entries"]:
			if entry["id"] == entry_id and entry.get("shareable", true):
				return entry.merged({"app": "방문 기록", "app_id": "browser", "record": "%s %s 검색\n%s" % [day["day"], entry["time"], entry["hits"][0][0]]})
	for post in pockets.get("feed", {}).get("posts", []):
		if post["id"] == entry_id:
			return post.merged({"app": "피드", "app_id": "feed", "record": "%s\n%s: %s" % [post["text"], post["comments"][0][0], post["comments"][0][1]] if not post["comments"].is_empty() else post["text"]})
	for memo in pockets.get("voice", {}).get("memos", []):
		if memo["id"] == entry_id:
			return memo.merged({"app": "음성 메모", "app_id": "voice", "record": "%s\n%s" % [memo["when"], "\n".join(memo["lines"].map(func(line: Array) -> String: return str(line[1])))]})
	for app_id in pockets:
		var kept: Dictionary = pockets[app_id]
		if kept.get("records", {}).has(entry_id):
			return kept["records"][entry_id].merged({"app": kept["title"], "app_id": app_id})
	return {}


func pocket_entry_ids() -> Array:
	var ids: Array = []
	for day in pockets.get("browser", {}).get("days", []):
		for entry: Dictionary in day["entries"]:
			if entry.get("shareable", true):
				ids.append(entry["id"])
	for kept: Array in [["feed", "posts"], ["voice", "memos"]]:
		ids.append_array(pockets.get(kept[0], {}).get(kept[1], []).map(func(entry: Dictionary) -> String: return entry["id"]))
	for kept: Dictionary in pockets.values():
		ids.append_array(kept.get("records", {}).keys())
	return ids


## The picture on this case's record card: the window or street it began with.
func home_scene() -> String:
	return "window" if id == "addressee" else wallpaper


## What happens on the phone between an answer and its card, as [[seconds before it, what, ...], …].
## StoryDirector._beat() lists what a beat can be. Empty goes straight to the card.
func scene(_ending_id: String) -> Array:
	return []


func new_run() -> CaseRuntime:
	return CaseRuntime.new()


func new_story() -> StoryDirector:
	return StoryDirector.new()


## Notifications already waiting on the lock screen.
func notices() -> Array:
	return []


func threads() -> Array:
	return []


func calls() -> Array:
	return []


func photos() -> Array:
	return []


## Photos other people send. An empty "taken" is filled with the time the photo arrived.
func received_photos() -> Array:
	return []


func deleted_photos() -> Array:
	return []


## A locked album inside Photos. Empty when the case has none.
func hidden_photos() -> Array:
	return []


func notes() -> Array:
	return []


func places() -> Array:
	return []


func mails() -> Array:
	return []


func cloud_files() -> Array:
	return []


## Empty when the morning adds nothing to the library.
func morning_photo() -> Dictionary:
	return {}


func morning_mail() -> Dictionary:
	return {}


func catalog_line() -> String:
	var bits: PackedStringArray = []
	if genre != "":
		bits.append(genre)
	if level != "":
		bits.append(level)
	for tag in tags:
		bits.append(str(tag))
	return " · ".join(bits)


func ending(_ending_id: String) -> Dictionary:
	return {}


func ending_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for moment in ["night", "morning"]:
		for reply in moments[moment]["replies"]:
			ids.append(ending_of(reply))
	return ids


static func localized(key: String, fallback: String) -> String:
	var translated := TranslationServer.translate(key)
	return fallback if translated == key else str(translated)


static func ending_of(reply: Dictionary) -> String:
	return reply.get("ending", reply.get("morning", ""))


## What they write back when the player sends them a record. Empty answer means they do not reply.
## Keys match a reply: answer, and whatever the case's story reads afterwards.
func reaction(_tid: String, _item: String, _run: CaseRuntime, _again: bool) -> Dictionary:
	return {"answer": ""}
