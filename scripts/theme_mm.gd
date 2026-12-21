class_name ThemeMM
## Palette Maths Monde - heroic fantasy, tombee de la nuit.
## Couleurs, polices et reglages partages de la chaine Maths Monde.

const VIOLET_NUIT := Color("#1e1b4b")
const VIOLET := Color("#4c1d95")
const VIOLET_MOIEN := Color("#7c3aed")
const VIOLET_CLAIR := Color("#a855f7")
const VIOLET_PALE := Color("#c4b5fd")
const ROSE_NUIT := Color("#9d174d")
const ROSE := Color("#e11d48")
const ORANGE := Color("#f97316")
const OR := Color("#fbbf24")
const LUNE := Color("#fdba74")
const CYAN := Color("#67e8f9")
const CYAN_FONCE := Color("#0891b2")
const CYAN_PALE := Color("#ecfeff")
const CAPE := Color("#dc2626")
const CAPE_FONCE := Color("#7f1d1d")
const SILHOUETTE := Color("#0f0a1e")
const SOL := Color("#1a0a2a")
const BLANC := Color("#ffffff")
const GRIS := Color("#94a3b8")
const ROUGE_VIE := Color("#f472b6")
const PEAU := Color("#fcd9b8")
const CHEVEUX := Color("#78350f")
const ARMURE := Color("#475569")
const ARMURE_FONCE := Color("#1e293b")

const FONT_TITRE: Font = preload("res://assets/fonts/PirataOne-Regular.ttf")
const FONT_UI: Font = preload("res://assets/fonts/UncialAntiqua-Regular.ttf")

const VIEW_W := 1280.0
const VIEW_H := 720.0
const GROUND_Y := 600.0

const NIVEAUX := [
	{
		"nom": "Niveau 1 - Initiation",
		"min": 1, "max": 5,
		"speed": 280.0, "spawn": 2.6, "questions": 8, "lives": 3, "diamond_speed": 220.0,
	},
	{
		"nom": "Niveau 2 - Aventure",
		"min": 1, "max": 8,
		"speed": 330.0, "spawn": 2.3, "questions": 10, "lives": 3, "diamond_speed": 250.0,
	},
	{
		"nom": "Niveau 3 - Chevalier",
		"min": 1, "max": 10,
		"speed": 380.0, "spawn": 2.0, "questions": 12, "lives": 3, "diamond_speed": 280.0,
	},
	{
		"nom": "Niveau 4 - Legendaire",
		"min": 1, "max": 10,
		"speed": 440.0, "spawn": 1.7, "questions": 15, "lives": 2, "diamond_speed": 320.0,
	},
]
