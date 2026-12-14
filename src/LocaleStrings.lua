--[[ string constants ]] --
--[[ put all the strings that might require translation in ]] --
--[[ one location for easier access ]] --

import "Turbine";
import "Turbine.Gameplay";
import "Turbine.UI";
import "Turbine.UI.Lotro";

Turbine.Language.Russian = 0x10000007 -- officially removed in Update 22 and again in Update 34
Turbine.Language.Spanish = 0x10000008 -- fabricated

function Turbine.Engine.GetLanguage()
    local language = ({
        ["Mushroom"] = Turbine.Language.English,
        ["Pilz"] = Turbine.Language.German,
        ["Champignon"] = Turbine.Language.French,
        ["Hongo"] = Turbine.Language.Spanish,
        ["Гриб"] = Turbine.Language.Russian,
        })[Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Item,
            "0x0,0x700005C5"):GetItem():GetItemInfo():GetName()] or Turbine.Language.English
    return language
end

GLocale = Turbine.Engine.GetLanguage()

local Locale = {
    [Turbine.Language.English] = {},
    [Turbine.Language.German] = {},
    [Turbine.Language.French] = {},
    [Turbine.Language.Spanish] = {},
    [Turbine.Language.Russian] = {}
}
LC = Locale[GLocale]
local LC_EN = Locale[Turbine.Language.English]
local LC_DE = Locale[Turbine.Language.German]
local LC_FR = Locale[Turbine.Language.French]
local LC_ES = Locale[Turbine.Language.Spanish]
local LC_RU = Locale[Turbine.Language.Russian]


LC_EN.help = "Travel Window II:\n" ..
" trav show: Display the Travel Window\n" ..
" trav hide: Hides the Travel Window\n" ..
" trav toggle: Toggle the Travel Window\n" ..
" trav update: Show the update notification window\n"
LC_DE.help = "Travel Window II:\n" ..
" trav show: Zeigt das Travel-Fenster an\n" ..
" trav hide: Versteckt das Travel-Fenster\n" ..
" trav toggle: Schaltet das Travel-Fenster um\n" ..
" trav update: Update-Fenster anzeigen\n"
LC_FR.help = "Travel Window II:\n" ..
" trav show: Afficher Travel Window\n" ..
" trav hide: Masquer Travel Window\n" ..
" trav toggle: Basculer Travel Window\n" ..
" trav update: Afficher la fenêtre de mise à jour\n"
LC_ES.help = "Travel Window II:\n" ..
" trav show: Mostrar la Ventana de Viaje\n" ..
" trav hide: Ocultar la Ventana de Viaje\n" ..
" trav toggle: Alternar la Ventana de Viaje\n" ..
" trav update: Mostrar la ventana de notificación de actualización\n"
LC_RU.help = "Travel Window II:\n" ..
" trav show: Показать Travel Window\n" ..
" trav hide: Спрятать Travel Window\n" ..
" trav toggle: Переключить показ Travel Window\n" ..
" trav update: Показать окно Обновление\n"

-- window title strings
LC_EN.mainTitle = "Travel"
LC_DE.mainTitle = "Travel"
LC_FR.mainTitle = "Travel"
LC_ES.mainTitle = "Travel"
LC_RU.mainTitle = "Travel"

LC_EN.mainShortTitle = "TW"
LC_DE.mainShortTitle = "TW"
LC_FR.mainShortTitle = "TW"
LC_ES.mainShortTitle = "TW"
LC_RU.mainShortTitle = "TW"

LC_EN.miniTitle = "Travel Window II"
LC_DE.miniTitle = "Travel Window II"
LC_FR.miniTitle = "Travel Window II"
LC_ES.miniTitle = "Travel Window II"
LC_RU.miniTitle = "Travel Window II"

LC_EN.optionsTitle = "Travel Options"
LC_DE.optionsTitle = "Travel-Einstellungen"
LC_FR.optionsTitle = "Options de Travel"
LC_ES.optionsTitle = "Opciones de Viaje"
LC_RU.optionsTitle = "Настройки Travel"

LC_EN.skillNotTrained = "Skills not trained: "
LC_DE.skillNotTrained = "Nicht erlernte Fertigkeiten: "
LC_FR.skillNotTrained = "Compétences non apprises : "
LC_ES.skillNotTrained = "Habilidades no aprendidas: "
LC_RU.skillNotTrained = "Навыки не изучены: "

-- options window strings
LC_EN.generalTab = "General"
LC_DE.generalTab = "Allgemein"
LC_FR.generalTab = "Général"
LC_ES.generalTab = "General"
LC_RU.generalTab = "Общие"

LC_EN.selectTab = "Enable"
LC_DE.selectTab = "Auswahl"
LC_FR.selectTab = "Sélection"
LC_ES.selectTab = "Habilitar"
LC_RU.selectTab = "Включение в список"

LC_EN.sortTab = "Sort"
LC_DE.sortTab = "Sortierung"
LC_FR.sortTab = "Tri"
LC_ES.sortTab = "Ordenar"
LC_RU.sortTab = "Сортировка"

LC_EN.hide = "Hide Travel Window at startup"
LC_DE.hide = "Beim Start ausblenden"
LC_FR.hide = "Masquer Travel Window au démarrage"
LC_ES.hide = "Ocultar la Ventana de Viaje al inicio"
LC_RU.hide = "Убрать Travel Window при старте"

LC_EN.findTab = "Find Skills"
LC_DE.findTab = "Fertigkeiten finden"
LC_FR.findTab = "Trouver des compétences"
LC_ES.findTab = "Buscar Habilidades"
LC_RU.findTab = "Поиск навыков"

LC_EN.hideOnStart = "Hide Travel Window at startup"
LC_DE.hideOnStart = "Beim Start ausblenden"
LC_FR.hideOnStart = "Masquer Travel Window au démarrage"
LC_ES.hideOnStart = "Ocultar la Ventana de Viaje al inicio"
LC_RU.hideOnStart = "Убрать окно Travel при старте"

LC_EN.showButton = "Show Travel Button"
LC_DE.showButton = "Travel-Knopf anzeigen"
LC_FR.showButton = "Afficher le bouton Travel"
LC_ES.showButton = "Mostrar el Botón de Viaje"
LC_RU.showButton = "Показать кнопку Travel"

LC_EN.buttonIcon = "Travel Button Icon"
LC_DE.buttonIcon = "Symbol des Travel-Knopfs"
LC_FR.buttonIcon = "Icône du bouton Travel"
LC_ES.buttonIcon = "Icono del Botón de Viaje"
LC_RU.buttonIcon = "Travel Button icon"

LC_EN.buttonSize = "Travel Button size"
LC_DE.buttonSize = "Größe des Travel-Knopfs"
LC_FR.buttonSize = "Taille du bouton Travel"
LC_ES.buttonSize = "Tamaño del Botón de Viaje"
LC_RU.buttonSize = "Travel Button size"

LC_EN.buttonSize100 = "100%"
LC_DE.buttonSize100 = "100%"
LC_FR.buttonSize100 = "100%"
LC_ES.buttonSize100 = "100%"
LC_RU.buttonSize100 = "100%"

LC_EN.buttonSize150 = "150%"
LC_DE.buttonSize150 = "150%"
LC_FR.buttonSize150 = "150%"
LC_ES.buttonSize150 = "150%"
LC_RU.buttonSize150 = "150%"

LC_EN.buttonSize200 = "200%"
LC_DE.buttonSize200 = "200%"
LC_FR.buttonSize200 = "200%"
LC_ES.buttonSize200 = "200%"
LC_RU.buttonSize200 = "200%"

LC_EN.buttonIconDefault = "Default"
LC_DE.buttonIconDefault = "Standard"
LC_FR.buttonIconDefault = "Défaut"
LC_ES.buttonIconDefault = "Por defecto"
LC_RU.buttonIconDefault = "По умолчанию"

LC_EN.buttonIconBoots = "Boots"
LC_DE.buttonIconBoots = "Stiefel"
LC_FR.buttonIconBoots = "Bottes"
LC_ES.buttonIconBoots = "Botas"
LC_RU.buttonIconBoots = "Ботинки"

LC_EN.buttonIconBackpack = "Backpack"
LC_DE.buttonIconBackpack = "Rucksack"
LC_FR.buttonIconBackpack = "Sac"
LC_ES.buttonIconBackpack = "Mochila"
LC_RU.buttonIconBackpack = "Рюкзак"

LC_EN.buttonIconHorse = "Horse"
LC_DE.buttonIconHorse = "Pferd"
LC_FR.buttonIconHorse = "Cheval"
LC_ES.buttonIconHorse = "Caballo"
LC_RU.buttonIconHorse = "Лошадь"

LC_EN.hideSkill = "Hide skill"
LC_DE.hideSkill = "Fertigkeit ausblenden"
LC_FR.hideSkill = "Masquer la compétence"
LC_ES.hideSkill = "Ocultar Habilidad"
LC_RU.hideSkill = "Скрыть навык"

LC_EN.pulldownTravel = "Travel when pulldown skill selected"
LC_DE.pulldownTravel = "Bei Fertigkeitsauswahl reisen"
LC_FR.pulldownTravel = "Voyager lors de la sélection"
LC_ES.pulldownTravel = "Viajar al seleccionar habilidad en el menú desplegable"
LC_RU.pulldownTravel = "Путешествуйте по выбранному навыку"

LC_EN.hideOnTravel = "Hide main window on travel"
LC_DE.hideOnTravel = "Beim Reisen ausblenden"
LC_FR.hideOnTravel = "Masquer la fenêtre pendant le voyage"
LC_ES.hideOnTravel = "Ocultar ventana principal al viajar"
LC_RU.hideOnTravel = "Убрать основное окно во время путешествия"

LC_EN.hideOnCombat = "Hide main window when entering combat"
LC_DE.hideOnCombat = "Bei Kampfbeginn ausblenden"
LC_FR.hideOnCombat = "Masquer la fenêtre en combat"
LC_ES.hideOnCombat = "Ocultar ventana principal al entrar en combate"
LC_RU.hideOnCombat = "Убрать основное окно во время боя"

LC_EN.showUpdateWindow = "Show update window"
LC_DE.showUpdateWindow = "Update-Fenster anzeigen"
LC_FR.showUpdateWindow = "Afficher la fenêtre de mise à jour"
LC_ES.showUpdateWindow = "Ventana de actualización de mostrar"
LC_RU.showUpdateWindow = "Окно обновления показа"

LC_EN.genericLabel = "Generic Skills"
LC_DE.genericLabel = "Allgemeine Fertigkeiten"
LC_FR.genericLabel = "Compétences générales"
LC_ES.genericLabel = "Habilidades Genéricas"
LC_RU.genericLabel = "Общие навыки"

LC_EN.racialLabel = "Racial Skills"
LC_DE.racialLabel = "Rassenfertigkeiten"
LC_FR.racialLabel = "Compétences raciales"
LC_ES.racialLabel = "Habilidades Raciales"
LC_RU.racialLabel = "Расовые навыки"

LC_EN.classLabel = "Class Skills"
LC_DE.classLabel = "Klassenfertigkeiten"
LC_FR.classLabel = "Compétences de classe"
LC_ES.classLabel = "Habilidades de Clase"
LC_RU.classLabel = "Классовые навыки"

LC_EN.repLabel = "Reputation Skills"
LC_DE.repLabel = "Ruf-Fertigkeiten"
LC_FR.repLabel = "Compétences de réputation"
LC_ES.repLabel = "Habilidades de Reputación"
LC_RU.repLabel = "Навыки за репутацию"

LC_EN.moveUp = "Move Up"
LC_DE.moveUp = "Nach oben"
LC_FR.moveUp = "Vers le haut"
LC_ES.moveUp = "Mover Arriba"
LC_RU.moveUp = "Вверх"

LC_EN.moveDown = "Move Down"
LC_DE.moveDown = "Nach unten"
LC_FR.moveDown = "Vers le bas"
LC_ES.moveDown = "Mover Abajo"
LC_RU.moveDown = "Вниз"

LC_EN.moveUpChunk = "Move Up 10"
LC_DE.moveUpChunk = "Um 10 nach oben"
LC_FR.moveUpChunk = "Monter de 10"
LC_ES.moveUpChunk = "Mover Arriba 10"
LC_RU.moveUpChunk = "Вверх на 10"

LC_EN.moveDownChunk = "Move Down 10"
LC_DE.moveDownChunk = "Um 10 nach unten"
LC_FR.moveDownChunk = "Descendre de 10"
LC_ES.moveDownChunk = "Mover Abajo 10"
LC_RU.moveDownChunk = "Вниз на 10"

LC_EN.moveTop = "Move To Top"
LC_DE.moveTop = "Zum Anfang"
LC_FR.moveTop = "Tout en haut"
LC_ES.moveTop = "Mover al Principio"
LC_RU.moveTop = "В начало списка"

LC_EN.moveBottom = "Move To Bottom"
LC_DE.moveBottom = "Zum Ende"
LC_FR.moveBottom = "Tout en bas"
LC_ES.moveBottom = "Mover al Final"
LC_RU.moveBottom = "В конец списка"

LC_EN.toggleSliders = "Travel Button Opacity"
LC_DE.toggleSliders = "Knopftransparenz"
LC_FR.toggleSliders = "Opacité du bouton Travel"
LC_ES.toggleSliders = "Opacidad del Botón de Viaje"
LC_RU.toggleSliders = "Прозрачность кнопки"

LC_EN.mainSliders = "Travel Window Opacity"
LC_DE.mainSliders = "Fenstertransparenz"
LC_FR.mainSliders = "Opacité de Travel Window"
LC_ES.mainSliders = "Opacidad de la Ventana de Viaje"
LC_RU.mainSliders = "Прозрачность основного Travel Window"

LC_EN.min = "Min: "
LC_DE.min = "Min: "
LC_FR.min = "Min: "
LC_ES.min = "Mín: "
LC_RU.min = "Мин: "

LC_EN.max = "Max: "
LC_DE.max = "Max: "
LC_FR.max = "Max: "
LC_ES.max = "Máx: "
LC_RU.max = "Макс: "

LC_EN.resetSettings = "Reset to Default"
LC_DE.resetSettings = "Rücksetzen auf Standard"
LC_FR.resetSettings = "Réinitialiser"
LC_ES.resetSettings = "Restablecer a por defecto"
LC_RU.resetSettings = "Сброс настроек"

LC_EN.saveGlobalDefaults = "Save Global Defaults"
LC_DE.saveGlobalDefaults = "Globale Standardwerte speichern"
LC_FR.saveGlobalDefaults = "Enregistrer les valeurs par défaut"
LC_ES.saveGlobalDefaults = "Guardar valores por defecto globales"
LC_RU.saveGlobalDefaults = "Сохранить настройки"

LC_EN.loadGlobalDefaults = "Load Global Defaults"
LC_DE.loadGlobalDefaults = "Globale Standardwerte laden"
LC_FR.loadGlobalDefaults = "Charger les valeurs par défaut"
LC_ES.loadGlobalDefaults = "Cargar valores por defecto globales"
LC_RU.loadGlobalDefaults = "Загрузить настройки"

LC_EN.defaultSort = "Reset to Default"
LC_DE.defaultSort = "Rücksetzen auf Standard"
LC_FR.defaultSort = "Réinitialiser"
LC_ES.defaultSort = "Restablecer a por defecto"
LC_RU.defaultSort = "Сброс"

LC_EN.sortName = "Sort by Name"
LC_DE.sortName = "Nach Namen sortieren"
LC_FR.sortName = "Trier par nom"
LC_ES.sortName = "Ordenar por Nombre"
LC_RU.sortName = "По имени"

LC_EN.sortLabel = "Sort by Label"
LC_DE.sortLabel = "Nach Bezeichnung sortieren"
LC_FR.sortLabel = "Trier par étiquette"
LC_ES.sortLabel = "Ordenar por Etiqueta"
LC_RU.sortLabel = "По метке"

LC_EN.sortLevel = "Sort by Level"
LC_DE.sortLevel = "Nach Stufe sortieren"
LC_FR.sortLevel = "Trier par niveau"
LC_ES.sortLevel = "Ordenar por Nivel"
LC_RU.sortLevel = "По уровню"

LC_EN.enableRepSkills = "Enable Overlapping"
LC_DE.enableRepSkills = "Überlappungen aktivieren"
LC_FR.enableRepSkills = "Activer les chevauchements"
LC_ES.enableRepSkills = "Habilitar Superposición"
LC_RU.enableRepSkills = "Разрешить дубликаты"

LC_EN.disableRepSkills = "Disable Overlapping"
LC_DE.disableRepSkills = "Überlappungen deaktivieren"
LC_FR.disableRepSkills = "Désactiver les chevauchements"
LC_ES.disableRepSkills = "Deshabilitar Superposición"
LC_RU.disableRepSkills = "Убрать дубликаты"

LC_EN.enableAll = "Enable All"
LC_DE.enableAll = "Alle aktivieren"
LC_FR.enableAll = "Activer tout"
LC_ES.enableAll = "Habilitar Todo"
LC_RU.enableAll = "Включить всё"

LC_EN.disableAll = "Disable All"
LC_DE.disableAll = "Alle deaktivieren"
LC_FR.disableAll = "Désactiver tout"
LC_ES.disableAll = "Deshabilitar Todo"
LC_RU.disableAll = "Выключить всё"

LC_EN.lockUI = "Lock UI"
LC_DE.lockUI = "Benutzeroberfläche sperren"
LC_FR.lockUI = "Verrouiller l’interface utilisateur"
LC_ES.lockUI = "Bloquear UI"
LC_RU.lockUI = "Зафиксировать интерфейс"

LC_EN.useZoneNames = "Use zone names"
LC_DE.useZoneNames = "Zonennamen anzeigen"
LC_FR.useZoneNames = "Afficher les noms de zone"
LC_ES.useZoneNames = "Usar nombres de Zona"
LC_RU.useZoneNames = "Использовать название зон"

LC_EN.useSkillNames = "Use skill names"
LC_DE.useSkillNames = "Fertigkeitsnamen anzeigen"
LC_FR.useSkillNames = "Afficher les noms de compétences"
LC_ES.useSkillNames = "Usar nombres de Habilidad"
LC_RU.useSkillNames = "Использовать названия навыков"

LC_EN.useTagInListTab = "Use skill tag in text layout"
LC_DE.useTagInListTab = "Fertigkeits-Tag verwenden"
LC_FR.useTagInListTab = "Utiliser le tag de compétence"
LC_ES.useTagInListTab = "Usar etiqueta de Habilidad en el diseño de Texto"
LC_RU.useTagInListTab = "Использование тега навыка в макете текста"

LC_EN.showLearnedMapBorders = "Show learned skill borders on map"
LC_DE.showLearnedMapBorders = "Rahmen gelernter Fertigkeiten"
LC_FR.showLearnedMapBorders = "Bordures des compétences apprises"
LC_ES.showLearnedMapBorders = "Mostrar bordes de habilidades aprendidas en el mapa"
LC_RU.showLearnedMapBorders = "Показывать рамки изученных навыков на карте"

LC_EN.showUnlearnedMapBorders = "Show unlearned skill borders on map"
LC_DE.showUnlearnedMapBorders = "Rahmen ungelernter Fertigkeiten"
LC_FR.showUnlearnedMapBorders = "Bordures des compétences non apprises"
LC_ES.showUnlearnedMapBorders = "Mostrar bordes de habilidades no aprendidas en el mapa"
LC_RU.showUnlearnedMapBorders = "Показывать рамки неизученных навыков на карте"

LC_EN.shortcutLabelFontSize = "Skill Label Font Size"
LC_DE.shortcutLabelFontSize = "Schriftgröße der Fertigkeitsnamen"
LC_FR.shortcutLabelFontSize = "Taille des libellés de compétences"
LC_ES.shortcutLabelFontSize = "Tamaño de fuente de la etiqueta de Habilidad"
LC_RU.shortcutLabelFontSize = "Размер шрифта меток быстрого доступа"

LC_EN.fontSizeSmall = "Small"
LC_DE.fontSizeSmall = "Klein"
LC_FR.fontSizeSmall = "Petit"
LC_ES.fontSizeSmall = "Pequeño"
LC_RU.fontSizeSmall = "Малый"

LC_EN.fontSizeMedium = "Medium"
LC_DE.fontSizeMedium = "Mittel"
LC_FR.fontSizeMedium = "Moyen"
LC_ES.fontSizeMedium = "Mediano"
LC_RU.fontSizeMedium = "Средний"

LC_EN.fontSizeLarge = "Large"
LC_DE.fontSizeLarge = "Groß"
LC_FR.fontSizeLarge = "Grand"
LC_ES.fontSizeLarge = "Grande"
LC_RU.fontSizeLarge = "Большой"

LC_EN.unlockKeyPress = "Hold Shift to unlock"
LC_DE.unlockKeyPress = "Umschalttaste zum Entsperren"
LC_FR.unlockKeyPress = "Maintenir Maj pour déverrouiller"
LC_ES.unlockKeyPress = "Mantener Shift para desbloquear"
LC_RU.unlockKeyPress = "Передвигать с нажатым Shift"

LC_EN.escapeToClose = "Escape closes Travel Window"
LC_DE.escapeToClose = "Escape schließt das Travel-Fenster"
LC_FR.escapeToClose = "Escape ferme Travel Window"
LC_ES.escapeToClose = "ESC cierra la Ventana de Viaje"
LC_RU.escapeToClose = "ESC закрывает главное окно"

LC_EN.useMinWindow = "Use minimal UI"
LC_DE.useMinWindow = "Minimale Benutzeroberfläche verwenden"
LC_FR.useMinWindow = "Utiliser la mini-UI"
LC_ES.useMinWindow = "Usar UI mínima"
LC_RU.useMinWindow = "Использовать мини-окно"

LC_EN.fadeOutSteps = "Fade Window speed"
LC_DE.fadeOutSteps = "Ausblendgeschwindigkeit"
LC_FR.fadeOutSteps = "Vitesse d'estompage"
LC_ES.fadeOutSteps = "Velocidad de desvanecimiento de ventana"
LC_RU.fadeOutSteps = "Fade Window Speed"

LC_EN.fadeOutDelay = "Fade Window delay"
LC_DE.fadeOutDelay = "Ausblendverzögerung"
LC_FR.fadeOutDelay = "Délai d'estompage"
LC_ES.fadeOutDelay = "Retraso de desvanecimiento de ventana"
LC_RU.fadeOutDelay = "Fade Window Delay"

-- menu strings
LC_EN.menuFilters = "Filters"
LC_DE.menuFilters = "Filter"
LC_FR.menuFilters = "Filtres"
LC_ES.menuFilters = "Filtros"
LC_RU.menuFilters = "Фильтры"

LC_EN.menuGen = "Show Generic Travels"
LC_DE.menuGen = "Allgemeine Fertigkeiten anzeigen"
LC_FR.menuGen = "Afficher les compétences générales"
LC_ES.menuGen = "Mostrar Viajes Genéricos"
LC_RU.menuGen = "Показать общие путешествия"

LC_EN.menuRace = "Show Racial Travels"
LC_DE.menuRace = "Rassenfertigkeiten anzeigen"
LC_FR.menuRace = "Afficher les compétences raciales"
LC_ES.menuRace = "Mostrar Viajes Raciales"
LC_RU.menuRace = "Показать расовые путешествия"

LC_EN.menuRep = "Show Reputation Travels"
LC_DE.menuRep = "Ruf-Fertigkeiten anzeigen"
LC_FR.menuRep = "Afficher les compétences de réputation"
LC_ES.menuRep = "Mostrar Viajes de Reputación"
LC_RU.menuRep = "Показать путешествия за репутацию"

LC_EN.menuClass = "Show Class Travels"
LC_DE.menuClass = "Klassenfertigkeiten anzeigen"
LC_FR.menuClass = "Afficher les compétences de classe"
LC_ES.menuClass = "Mostrar Viajes de Clase"
LC_RU.menuClass = "Показать классовые путешествия"

LC_EN.menuMode = "Mode"
LC_DE.menuMode = "Modus"
LC_FR.menuMode = "Mode"
LC_ES.menuMode = "Modo"
LC_RU.menuMode = "Режим"

LC_EN.menuText = "Text List"
LC_DE.menuText = "Textliste"
LC_FR.menuText = "Liste textuelle"
LC_ES.menuText = "Lista de Texto"
LC_RU.menuText = "Список текстом"

LC_EN.menuIcon = "Icon Grid"
LC_DE.menuIcon = "Symbolraster"
LC_FR.menuIcon = "Grille d'icônes"
LC_ES.menuIcon = "Cuadrícula de Iconos"
LC_RU.menuIcon = "Сетка иконок"

LC_EN.menuCaro = "Carousel"
LC_DE.menuCaro = "Karussell"
LC_FR.menuCaro = "Carrousel"
LC_ES.menuCaro = "Carrusel"
LC_RU.menuCaro = "Карусель"

LC_EN.menuPull = "Pulldown"
LC_DE.menuPull = "Pulldown-Liste"
LC_FR.menuPull = "Liste déroulante"
LC_ES.menuPull = "Desplegar"
LC_RU.menuPull = "Выпадающий"

LC_EN.menuMap = "Map View"
LC_DE.menuMap = "Kartenansicht"
LC_FR.menuMap = "Vue de carte"
LC_ES.menuMap = "Vista de Mapa"
LC_RU.menuMap = "Вид карты"

LC_EN.menuOptions = "Options"
LC_DE.menuOptions = "Optionen"
LC_FR.menuOptions = "Options"
LC_ES.menuOptions = "Opciones"
LC_RU.menuOptions = "Настройки"

LC_EN.menuButton = "Button"
LC_DE.menuButton = "Knopf"
LC_FR.menuButton = "Bouton"
LC_ES.menuButton = "Botón"
LC_RU.menuButton = "Button"

LC_EN.menuButtonIcon = "Icon"
LC_DE.menuButtonIcon = "Symbol"
LC_FR.menuButtonIcon = "Icône"
LC_ES.menuButtonIcon = "Icono"
LC_RU.menuButtonIcon = "Icon"

LC_EN.menuButtonSize = "Button Size"
LC_DE.menuButtonSize = "Knopfgröße"
LC_FR.menuButtonSize = "Taille du bouton"
LC_ES.menuButtonSize = "Tamaño del Botón"
LC_RU.menuButtonSize = "Button size"

LC_EN.moorMapName = "Ettenmoors"
LC_DE.moorMapName = "Die Ettenöden"
LC_FR.moorMapName = "Les Landes d'Etten"
LC_ES.moorMapName = "Ettenmoors"
LC_RU.moorMapName = "Эттенские высоты"

LC_EN.eriadorMapName = "Eriador"
LC_DE.eriadorMapName = "Eriador"
LC_FR.eriadorMapName = "Eriador"
LC_ES.eriadorMapName = "Eriador"
LC_RU.eriadorMapName = "Эриадора"

LC_EN.rhovanionMapName = "Rhovanion"
LC_DE.rhovanionMapName = "Rhovanion"
LC_FR.rhovanionMapName = "Rhovanion"
LC_ES.rhovanionMapName = "Rhovanion"
LC_RU.rhovanionMapName = "Рованиона"

LC_EN.rohanMapName = "Rohan"
LC_DE.rohanMapName = "Rohan"
LC_FR.rohanMapName = "Rohan"
LC_ES.rohanMapName = "Rohan"
LC_RU.rohanMapName = "Рохана"

LC_EN.gondorMapName = "Gondor"
LC_DE.gondorMapName = "Gondor"
LC_FR.gondorMapName = "Gondor"
LC_ES.gondorMapName = "Gondor"
LC_RU.gondorMapName = "Гондор"

LC_EN.mordorMapName = "Mordor"
LC_DE.mordorMapName = "Mordor"
LC_FR.mordorMapName = "Mordor"
LC_ES.mordorMapName = "Mordor"
LC_RU.mordorMapName = "Мордор"

LC_EN.haradwaithMapName = "Haradwaith"
LC_DE.haradwaithMapName = "Haradwaith"
LC_FR.haradwaithMapName = "Haradwaith"
LC_ES.haradwaithMapName = "Haradwaith"
LC_RU.haradwaithMapName = "Харадвайта"

LC_EN.acquired = "You have acquired the (.*) skill%."
LC_DE.acquired = "Ihr habt Euch die Fertigkeit (.*) angeeignet%."
LC_FR.acquired = "Vous avez acquis la compétence (.*)%."
LC_ES.acquired = "Has adquirido la habilidad (.*)%."
LC_RU.acquired = "Вы приобрели умение <(.*)>%."

LC_EN.store = "LOTRO Store"
LC_DE.store = "LOTRO-Shop"
LC_FR.store = "LOTRO Boutique"
LC_ES.store = "LOTRO Store"
LC_RU.store = "LOTRO Store"

LC_EN.quest = "Quest: "
LC_DE.quest = "Aufgabe: "
LC_FR.quest = "Quête: "
LC_ES.quest = "Misión: "
LC_RU.quest = "Задание: "

LC_EN.deed = "Deed: "
LC_DE.deed = "Tat: "
LC_FR.deed = "Acte: "
LC_ES.deed = "Hazaña: "
LC_RU.deed = "Деяние: "

LC_EN.source = "Source: "
LC_DE.source = "Quelle: "
LC_FR.source = "Source: "
LC_ES.source = "Fuente: "
LC_RU.source = "Источник: "

LC_EN.cost = "Cost: "
LC_DE.cost = "Kosten: "
LC_FR.cost = "Coût: "
LC_ES.cost = "Coste: "
LC_RU.cost = "Стоимость: "

LC_EN.requires = "Requires: "
LC_DE.requires = "Benötigt: "
LC_FR.requires = "Exige: "
LC_ES.requires = "Requiere: "
LC_RU.requires = "Требуется: "

LC_EN.allegiance = "Allegiance: "
LC_DE.allegiance = "Bündnis: "
LC_FR.allegiance = "Allégeance: "
LC_ES.allegiance = "Lealtad: "
LC_RU.allegiance = "Альянс: "

LC_EN.rank = "Rank: "
LC_DE.rank = "Rang: "
LC_FR.rank = "Rang: "
LC_ES.rank = "Rango: "
LC_RU.rank = "Ранг: "

LC_EN.with = " with "
LC_DE.with = " bei "
LC_FR.with = " avec "
LC_ES.with = " con "
LC_RU.with = " с "

LC_EN.minLevel = "Minimum Level "
LC_DE.minLevel = "Mindeststufe "
LC_FR.minLevel = "Niveau minimum "
LC_ES.minLevel = "Nivel Mínimo "
LC_RU.minLevel = "Минимальный уровень "

LC_EN.updateTitle = "Travel Window II Update"
LC_DE.updateTitle = "Travel Window II-Aktualisierung"
LC_FR.updateTitle = "Mise à jour de Travel Window II"
LC_ES.updateTitle = "Travel Window II Update"
LC_RU.updateTitle = "Travel Window II Обновление"

LC_EN.updateClose = "Close"
LC_DE.updateClose = "Schließen"
LC_FR.updateClose = "Fermer"
LC_ES.updateClose = "Cerrar"
LC_RU.updateClose = "Закрыть"

LC_EN.updateRemindLater = "Show Again Later"
LC_DE.updateRemindLater = "Später wieder anzeigen"
LC_FR.updateRemindLater = "Afficher plus tard"
LC_ES.updateRemindLater = "Mostrar más tarde"
LC_RU.updateRemindLater = "Показать позже"

LC_EN.updateDefaultMessage = "Travel Window II has been updated to"
LC_DE.updateDefaultMessage = "Travel Window II wurde aktualisiert auf"
LC_FR.updateDefaultMessage = "Travel Window II a été mis à jour vers la version"
LC_ES.updateDefaultMessage = "Travel Window II se ha actualizado a"
LC_RU.updateDefaultMessage = "Travel Window II обновлён до"

LC_EN.hideCheck = "Hide update notifications"
LC_DE.hideCheck = "Update-Hinweise ausblenden"
LC_FR.hideCheck = "Masquer les notifications de mise à jour"
LC_ES.hideCheck = "Ocultar notificaciones de actualización"
LC_RU.hideCheck = "Скрыть уведомления об обновлениях"

-- milestone identification and saved bindings
LC_EN.milestoneTitle = "Milestone bindings"
LC_DE.milestoneTitle = "Marksteinbindungen"
LC_FR.milestoneTitle = "Jalons de voyage"
LC_ES.milestoneTitle = "Vínculos de hitos"
LC_RU.milestoneTitle = "Привязки путевых камней"

LC_EN.milestoneChoose = "Which milestone skill did you bind?"
LC_DE.milestoneChoose = "Welche Markstein-Fertigkeit hast du gebunden?"
LC_FR.milestoneChoose = "Quelle compétence de jalon avez-vous liée ?"
LC_ES.milestoneChoose = "¿Qué habilidad de hito acabas de vincular?"
LC_RU.milestoneChoose = "Какую способность путевого камня вы привязали?"

LC_EN.milestoneManage = "Choose a milestone skill to review."
LC_DE.milestoneManage = "Wähle eine Markstein-Fertigkeit aus."
LC_FR.milestoneManage = "Choisissez une compétence de jalon."
LC_ES.milestoneManage = "Elige una habilidad de hito para revisarla."
LC_RU.milestoneManage = "Выберите способность путевого камня для просмотра."

LC_EN.milestoneSlot = "Milestone %d"
LC_DE.milestoneSlot = "Markstein %d"
LC_FR.milestoneSlot = "Jalon %d"
LC_ES.milestoneSlot = "Hito %d"
LC_RU.milestoneSlot = "Путевой камень %d"

LC_EN.milestoneLabel = "%s · Milestone %d"
LC_DE.milestoneLabel = "%s · Markstein %d"
LC_FR.milestoneLabel = "%s · Jalon %d"
LC_ES.milestoneLabel = "%s · Hito %d"
LC_RU.milestoneLabel = "%s · Путевой камень %d"

LC_EN.milestoneNearShort = "Near %s"
LC_DE.milestoneNearShort = "Bei %s"
LC_FR.milestoneNearShort = "Près de %s"
LC_ES.milestoneNearShort = "Cerca de %s"
LC_RU.milestoneNearShort = "Рядом с %s"

LC_EN.milestoneNear = "Near %s (%s)"
LC_DE.milestoneNear = "Bei %s (%s)"
LC_FR.milestoneNear = "Près de %s (%s)"
LC_ES.milestoneNear = "Cerca de %s (%s)"
LC_RU.milestoneNear = "Рядом с %s (%s)"

LC_EN.milestoneUnknown = "Destination #%s"
LC_DE.milestoneUnknown = "Ziel Nr. %s"
LC_FR.milestoneUnknown = "Destination nº %s"
LC_ES.milestoneUnknown = "Destino n.º %s"
LC_RU.milestoneUnknown = "Место назначения № %s"

LC_EN.milestoneNone = "Unidentified"
LC_DE.milestoneNone = "Unbekannt"
LC_FR.milestoneNone = "Non identifié"
LC_ES.milestoneNone = "Sin identificar"
LC_RU.milestoneNone = "Не определено"

LC_EN.milestoneCapture = "Use my location"
LC_DE.milestoneCapture = "Standort verwenden"
LC_FR.milestoneCapture = "Utiliser ma position"
LC_ES.milestoneCapture = "Usar mi ubicación"
LC_RU.milestoneCapture = "Использовать моё местоположение"

LC_EN.milestoneGuide = "At the bound stone, use your location. You can also search for a destination."
LC_DE.milestoneGuide = "Nutze am gebundenen Stein deinen Standort oder suche ein Ziel."
LC_FR.milestoneGuide = "Au jalon lié, utilisez votre position ou recherchez une destination."
LC_ES.milestoneGuide = "Junto al hito vinculado, usa tu ubicación. También puedes buscar un destino."
LC_RU.milestoneGuide = "Рядом с привязанным камнем используйте своё местоположение. Также можно найти место назначения в каталоге."

LC_EN.milestoneSearch = "Search catalogue"
LC_DE.milestoneSearch = "Katalog durchsuchen"
LC_FR.milestoneSearch = "Rechercher"
LC_ES.milestoneSearch = "Buscar en el catálogo"
LC_RU.milestoneSearch = "Поиск в каталоге"

LC_EN.milestoneConfirm = "Confirm"
LC_DE.milestoneConfirm = "Bestätigen"
LC_FR.milestoneConfirm = "Confirmer"
LC_ES.milestoneConfirm = "Confirmar"
LC_RU.milestoneConfirm = "Подтвердить"

LC_EN.milestoneCancel = "Cancel"
LC_DE.milestoneCancel = "Abbrechen"
LC_FR.milestoneCancel = "Annuler"
LC_ES.milestoneCancel = "Cancelar"
LC_RU.milestoneCancel = "Отмена"

LC_EN.milestoneLater = "Later"
LC_DE.milestoneLater = "Später"
LC_FR.milestoneLater = "Plus tard"
LC_ES.milestoneLater = "Más tarde"
LC_RU.milestoneLater = "Позже"

LC_EN.milestoneBack = "Back"
LC_DE.milestoneBack = "Zurück"
LC_FR.milestoneBack = "Retour"
LC_ES.milestoneBack = "Atrás"
LC_RU.milestoneBack = "Назад"

LC_EN.milestonePrevious = "Previous"
LC_DE.milestonePrevious = "Zurück"
LC_FR.milestonePrevious = "Précédent"
LC_ES.milestonePrevious = "Anterior"
LC_RU.milestonePrevious = "Предыдущая"

LC_EN.milestoneNext = "Next"
LC_DE.milestoneNext = "Weiter"
LC_FR.milestoneNext = "Suivant"
LC_ES.milestoneNext = "Siguiente"
LC_RU.milestoneNext = "Следующая"

LC_EN.milestoneNoMatch = "No single named destination found. Select the stone in the catalogue."
LC_DE.milestoneNoMatch = "Kein eindeutiges Ziel gefunden. Wähle den Stein im Katalog."
LC_FR.milestoneNoMatch = "Destination incertaine. Choisissez le jalon dans le catalogue."
LC_ES.milestoneNoMatch = "No se ha encontrado un destino con nombre inequívoco. Selecciona el hito en el catálogo."
LC_RU.milestoneNoMatch = "Однозначно определить место назначения не удалось. Выберите камень в каталоге."

LC_EN.milestoneEmpty = "No matching destinations."
LC_DE.milestoneEmpty = "Keine passenden Ziele."
LC_FR.milestoneEmpty = "Aucune destination trouvée."
LC_ES.milestoneEmpty = "No hay destinos coincidentes."
LC_RU.milestoneEmpty = "Подходящих мест назначения нет."

LC_EN.milestoneReview = "%s\nCurrent: %s\nRecord: %s"
LC_DE.milestoneReview = "%s\nBisher: %s\nEintragen: %s"
LC_FR.milestoneReview = "%s\nActuel : %s\nEnregistrer : %s"
LC_ES.milestoneReview = "%s\nActual: %s\nGuardar: %s"
LC_RU.milestoneReview = "%s\nСейчас: %s\nЗаписать: %s"

LC_EN.milestoneStale = "This binding changed. Select it again to review the latest value."
LC_DE.milestoneStale = "Die Bindung hat sich geändert. Wähle sie erneut aus."
LC_FR.milestoneStale = "Ce lien a changé. Sélectionnez-le à nouveau."
LC_ES.milestoneStale = "Este vínculo ha cambiado. Selecciónalo de nuevo para revisar su valor actual."
LC_RU.milestoneStale = "Привязка изменилась. Выберите её снова, чтобы увидеть текущее значение."

LC_EN.milestoneObservedOnly = "Milestone %d led to %s. Select its catalogue entry to save this destination."
LC_DE.milestoneObservedOnly = "Markstein %d führte nach %s. Wähle den Katalogeintrag aus, um das Ziel zu speichern."
LC_FR.milestoneObservedOnly = "Le jalon %d mène à %s. Choisissez son entrée dans le catalogue pour enregistrer la destination."
LC_ES.milestoneObservedOnly = "El hito %d ha llevado a %s. Selecciona su entrada en el catálogo para guardar este destino."
LC_RU.milestoneObservedOnly = "Путевой камень %d привёл в %s. Выберите это место в каталоге, чтобы сохранить его."

LC_EN.milestoneLearned = "Milestone %d now leads to %s."
LC_DE.milestoneLearned = "Markstein %d führt jetzt nach %s."
LC_FR.milestoneLearned = "Le jalon %d mène désormais à %s."
LC_ES.milestoneLearned = "El hito %d ahora lleva a %s."
LC_RU.milestoneLearned = "Путевой камень %d теперь ведёт в %s."

LC_EN.milestoneForget = "Forget binding"
LC_DE.milestoneForget = "Bindung entfernen"
LC_FR.milestoneForget = "Effacer le lien"
LC_ES.milestoneForget = "Olvidar vínculo"
LC_RU.milestoneForget = "Забыть привязку"

LC_EN.milestoneUndo = "Undo last change"
LC_DE.milestoneUndo = "Letzte Änderung zurücknehmen"
LC_FR.milestoneUndo = "Annuler la dernière modification"
LC_ES.milestoneUndo = "Deshacer el último cambio"
LC_RU.milestoneUndo = "Отменить последнее изменение"

LC_EN.milestoneRepair = "Correct skill"
LC_DE.milestoneRepair = "Fertigkeit korrigieren"
LC_FR.milestoneRepair = "Corriger la compétence"
LC_ES.milestoneRepair = "Corregir habilidad"
LC_RU.milestoneRepair = "Исправить способность"

LC_EN.milestoneSwap = "Swap bindings"
LC_DE.milestoneSwap = "Bindungen tauschen"
LC_FR.milestoneSwap = "Échanger les liens"
LC_ES.milestoneSwap = "Intercambiar vínculos"
LC_RU.milestoneSwap = "Поменять привязки местами"

LC_EN.milestoneTarget = "Choose the other milestone skill."
LC_DE.milestoneTarget = "Wähle die andere Markstein-Fertigkeit."
LC_FR.milestoneTarget = "Choisissez l’autre compétence de jalon."
LC_ES.milestoneTarget = "Elige la otra habilidad de hito."
LC_RU.milestoneTarget = "Выберите другую способность путевого камня."

LC_EN.milestoneNoSkills = "This character has no learned milestone skills."
LC_DE.milestoneNoSkills = "Dieser Charakter hat keine Markstein-Fertigkeiten erlernt."
LC_FR.milestoneNoSkills = "Ce personnage ne connaît aucune compétence de jalon."
LC_ES.milestoneNoSkills = "Este personaje no ha aprendido ninguna habilidad de hito."
LC_RU.milestoneNoSkills = "Этот персонаж не изучил способности путевых камней."

LC_EN.milestoneLoading = "Waiting for this character’s milestone data."
LC_DE.milestoneLoading = "Warte auf die Marksteindaten dieses Charakters."
LC_FR.milestoneLoading = "Chargement des jalons de ce personnage."
LC_ES.milestoneLoading = "Esperando los datos de hitos de este personaje."
LC_RU.milestoneLoading = "Ожидание данных путевых камней этого персонажа."

LC_EN.milestoneInitialize = "Initialize new store"
LC_DE.milestoneInitialize = "Neuen Speicher anlegen"
LC_FR.milestoneInitialize = "Initialiser le stockage"
LC_ES.milestoneInitialize = "Crear almacenamiento nuevo"
LC_RU.milestoneInitialize = "Создать новое хранилище"

LC_EN.milestoneInitConfirm = "Start an empty milestone store for this character? Use this only on first use. Saving a new binding can replace an existing file that has not finished loading."
LC_DE.milestoneInitConfirm = "Leeren Marksteinspeicher für diesen Charakter anlegen? Nur bei der ersten Nutzung. Beim Speichern kann eine noch nicht geladene Datei ersetzt werden."
LC_FR.milestoneInitConfirm = "Initialiser les jalons de ce personnage ? À réserver à la première utilisation. Un enregistrement peut remplacer un fichier encore en cours de chargement."
LC_ES.milestoneInitConfirm = "¿Crear un almacenamiento de hitos vacío para este personaje? Úsalo solo la primera vez. Al guardar un vínculo nuevo se puede reemplazar un archivo que aún no haya terminado de cargarse."
LC_RU.milestoneInitConfirm = "Создать пустое хранилище путевых камней для этого персонажа? Используйте только при первом запуске. Сохранение новой привязки может перезаписать файл, загрузка которого ещё не завершена."

LC_EN.milestoneInvalid = "The milestone save could not be read. Check the character file and retry."
LC_DE.milestoneInvalid = "Marksteindaten konnten nicht gelesen werden. Prüfe die Charakterdatei und versuche es erneut."
LC_FR.milestoneInvalid = "Lecture des jalons impossible. Vérifiez le fichier du personnage et réessayez."
LC_ES.milestoneInvalid = "No se han podido leer los datos de hitos. Comprueba el archivo del personaje e inténtalo de nuevo."
LC_RU.milestoneInvalid = "Не удалось прочитать данные путевых камней. Проверьте файл персонажа и повторите попытку."

LC_EN.milestoneUnsaved = "Milestone changes have not been saved. Open Milestone bindings to retry."
LC_DE.milestoneUnsaved = "Marksteinänderungen sind ungespeichert. Öffne die Marksteinbindungen für einen neuen Versuch."
LC_FR.milestoneUnsaved = "Les jalons ne sont pas enregistrés. Ouvrez les jalons de voyage pour réessayer."
LC_ES.milestoneUnsaved = "Los cambios de hitos no se han guardado. Abre Vínculos de hitos para volver a intentarlo."
LC_RU.milestoneUnsaved = "Изменения путевых камней не сохранены. Откройте «Привязки путевых камней» и повторите попытку."

LC_EN.milestoneUnloadPending = "The plugin unloaded while earlier milestone changes were saving. Review the latest change after reload."
LC_DE.milestoneUnloadPending = "Beim Entladen wurden frühere Marksteinänderungen noch gespeichert. Prüfe die letzte Änderung nach dem Neuladen."
LC_FR.milestoneUnloadPending = "Le plugin a été déchargé pendant un enregistrement. Vérifiez la dernière modification au rechargement."
LC_ES.milestoneUnloadPending = "El complemento se ha descargado mientras se guardaban cambios anteriores de hitos. Revisa el último cambio al volver a cargarlo."
LC_RU.milestoneUnloadPending = "Плагин был выгружен во время сохранения предыдущих изменений путевых камней. После загрузки проверьте последнее изменение."

LC_EN.milestoneRetry = "Retry"
LC_DE.milestoneRetry = "Erneut versuchen"
LC_FR.milestoneRetry = "Réessayer"
LC_ES.milestoneRetry = "Reintentar"
LC_RU.milestoneRetry = "Повторить"

LC_EN.milestoneWriteUnknown = "Milestone save completion is pending. Check the character file before reloading."
LC_DE.milestoneWriteUnknown = "Der Speichervorgang ist unbestätigt. Prüfe die Charakterdatei vor dem Neuladen."
LC_FR.milestoneWriteUnknown = "Enregistrement des jalons en attente. Vérifiez le fichier avant de recharger."
LC_ES.milestoneWriteUnknown = "La confirmación del guardado de hitos está pendiente. Comprueba el archivo del personaje antes de volver a cargar el complemento."
LC_RU.milestoneWriteUnknown = "Ожидается подтверждение сохранения путевых камней. Проверьте файл персонажа перед перезагрузкой плагина."

LC_EN.milestoneSearchHint = "Search by destination or territory."
LC_DE.milestoneSearchHint = "Nach Ziel oder Region suchen."
LC_FR.milestoneSearchHint = "Recherchez une destination ou une région."
LC_ES.milestoneSearchHint = "Busca por destino o región."
LC_RU.milestoneSearchHint = "Поиск по месту назначения или региону."

LC_EN.milestonePlace = "%s (%s)"
LC_DE.milestonePlace = "%s (%s)"
LC_FR.milestonePlace = "%s (%s)"
LC_ES.milestonePlace = "%s (%s)"
LC_RU.milestonePlace = "%s (%s)"

LC_EN.milestoneWest = "W"
LC_DE.milestoneWest = "W"
LC_FR.milestoneWest = "O"
LC_ES.milestoneWest = "O"
LC_RU.milestoneWest = "W"

LC_EN.milestoneEast = "E"
LC_DE.milestoneEast = "O"
LC_FR.milestoneEast = "E"
LC_ES.milestoneEast = "E"
LC_RU.milestoneEast = "E"

LC_EN.milestoneCoordinates = "%s · %.1f%s, %.1f%s"
LC_DE.milestoneCoordinates = "%s · %.1f%s, %.1f%s"
LC_FR.milestoneCoordinates = "%s · %.1f%s, %.1f%s"
LC_ES.milestoneCoordinates = "%s · %.1f%s, %.1f%s"
LC_RU.milestoneCoordinates = "%s · %.1f%s, %.1f%s"

LC_EN.milestoneHelp = "/trav milestones — identify or review your milestone skills"
LC_DE.milestoneHelp = "/trav milestones — Marksteinbindungen verwalten"
LC_FR.milestoneHelp = "/trav milestones — identifier ou consulter vos jalons"
LC_ES.milestoneHelp = "/trav milestones — identificar o revisar tus habilidades de hito"
LC_RU.milestoneHelp = "/trav milestones — определить или просмотреть привязки путевых камней"

LC_EN.milestonePickerGuide = "Hover to see the native skill tooltip. Click the same icon twice to identify its destination."
LC_DE.milestonePickerGuide = "Fahre über ein Symbol, um den Spiel-Tooltip zu sehen. Klicke dasselbe Symbol zweimal, um das Ziel zu bestimmen."
LC_FR.milestonePickerGuide = "Survolez une icône pour voir l'infobulle du jeu. Cliquez deux fois sur la même icône pour identifier sa destination."
LC_ES.milestonePickerGuide = "Pasa el cursor sobre un icono para ver la descripción del juego. Haz clic dos veces en el mismo icono para identificar su destino."
LC_RU.milestonePickerGuide = "Наведите курсор на значок, чтобы увидеть подсказку игры. Дважды нажмите на один значок, чтобы определить место назначения."

LC_EN.milestonePickerSelected = "%s · %s\nClick the same icon again to capture your location."
LC_DE.milestonePickerSelected = "%s · %s\nKlicke erneut auf dasselbe Symbol, um deinen Standort zu erfassen."
LC_FR.milestonePickerSelected = "%s · %s\nCliquez à nouveau sur la même icône pour relever votre position."
LC_ES.milestonePickerSelected = "%s · %s\nHaz clic otra vez en el mismo icono para obtener tu ubicación."
LC_RU.milestonePickerSelected = "%s · %s\nНажмите на тот же значок ещё раз, чтобы получить ваше местоположение."

LC_EN.milestoneReviewSelected = "Review selected skill"
LC_DE.milestoneReviewSelected = "Gewählte Fertigkeit bearbeiten"
LC_FR.milestoneReviewSelected = "Examiner la compétence choisie"
LC_ES.milestoneReviewSelected = "Revisar habilidad seleccionada"
LC_RU.milestoneReviewSelected = "Просмотреть выбранную способность"

LC_EN.milestoneNamesUnsaved = "Destination names could not be saved. Open Milestone bindings to retry."
LC_DE.milestoneNamesUnsaved = "Zielnamen konnten nicht gespeichert werden. Öffne die Marksteinbindungen für einen neuen Versuch."
LC_FR.milestoneNamesUnsaved = "Les noms des destinations n'ont pas pu être enregistrés. Ouvrez les jalons de voyage pour réessayer."
LC_ES.milestoneNamesUnsaved = "No se han podido guardar los nombres de destinos. Abre Vínculos de hitos para reintentarlo."
LC_RU.milestoneNamesUnsaved = "Не удалось сохранить названия мест назначения. Откройте «Привязки путевых камней» и повторите попытку."

LC_EN.milestoneNamesPending = "The account's destination names are still loading. New names are waiting to be saved."
LC_DE.milestoneNamesPending = "Die Zielnamen des Kontos werden noch geladen. Neue Namen warten auf das Speichern."
LC_FR.milestoneNamesPending = "Les noms des destinations du compte sont en cours de chargement. Les nouveaux noms attendent leur enregistrement."
LC_ES.milestoneNamesPending = "Los nombres de destinos de la cuenta se están cargando. Los nombres nuevos están pendientes de guardarse."
LC_RU.milestoneNamesPending = "Названия мест назначения учётной записи ещё загружаются. Новые названия ожидают сохранения."

LC_EN.milestoneNamesInvalid = "The account's destination names could not be read. Check the names file and retry."
LC_DE.milestoneNamesInvalid = "Die Zielnamen des Kontos konnten nicht gelesen werden. Prüfe die Namensdatei und versuche es erneut."
LC_FR.milestoneNamesInvalid = "Impossible de lire les noms des destinations du compte. Vérifiez le fichier des noms et réessayez."
LC_ES.milestoneNamesInvalid = "No se han podido leer los nombres de destinos de la cuenta. Comprueba el archivo de nombres y reinténtalo."
LC_RU.milestoneNamesInvalid = "Не удалось прочитать названия мест назначения учётной записи. Проверьте файл названий и повторите попытку."

LC_EN.milestoneNamesInitialize = "Create destination-name collection"
LC_DE.milestoneNamesInitialize = "Zielnamensammlung anlegen"
LC_FR.milestoneNamesInitialize = "Créer la collection de noms"
LC_ES.milestoneNamesInitialize = "Crear colección de nombres"
LC_RU.milestoneNamesInitialize = "Создать коллекцию названий"

LC_EN.milestoneNamesInitConfirm = "Create an empty account-wide collection of destination names? Use this only on first use. Saving can replace an existing collection that has not finished loading."
LC_DE.milestoneNamesInitConfirm = "Leere Zielnamensammlung für das Konto anlegen? Nur bei der ersten Nutzung. Beim Speichern kann eine noch nicht geladene Sammlung ersetzt werden."
LC_FR.milestoneNamesInitConfirm = "Créer une collection vide de noms de destinations pour le compte ? À réserver à la première utilisation. Un enregistrement peut remplacer une collection encore en cours de chargement."
LC_ES.milestoneNamesInitConfirm = "¿Crear una colección vacía de nombres de destinos para la cuenta? Úsalo solo la primera vez. Al guardar se puede reemplazar una colección que aún se esté cargando."
LC_RU.milestoneNamesInitConfirm = "Создать пустую коллекцию названий мест назначения для учётной записи? Используйте только при первом запуске. Сохранение может перезаписать коллекцию, загрузка которой ещё не завершена."

LC_EN.milestoneNamesReview = "Destination-name collection"
LC_DE.milestoneNamesReview = "Zielnamensammlung"
LC_FR.milestoneNamesReview = "Collection de noms de destinations"
LC_ES.milestoneNamesReview = "Colección de nombres de destinos"
LC_RU.milestoneNamesReview = "Коллекция названий мест назначения"

LC_EN.milestoneIndoor = "%s · Indoors"
LC_DE.milestoneIndoor = "%s · Innenraum"
LC_FR.milestoneIndoor = "%s · Intérieur"
LC_ES.milestoneIndoor = "%s · Interior"
LC_RU.milestoneIndoor = "%s · В помещении"

-- Verify matched locale keys
for lang, _ in pairs(Locale) do
    for k, _ in pairs(Locale[lang]) do
        for lang2, _ in pairs(Locale) do
            if lang2 ~= lang then
                if Locale[lang2][k] == nil then
                    Turbine.Shell.WriteLine("WARNING: Translation key missing: " .. k)
                    Locale[lang2][k] = ""
                elseif type(Locale[lang2][k]) == "table" then
                    for k2, _ in pairs(Locale[lang][k]) do
                        if Locale[lang2][k][k2] == nil then
                            Turbine.Shell.WriteLine("WARNING: Translation key missing: " .. k .. ":" .. k2)
                            Locale[lang2][k][k2] = ""
                        end
                    end
                end
            end
        end
    end
end
