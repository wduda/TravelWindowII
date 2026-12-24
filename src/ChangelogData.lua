-- Changelog data structure for update notifications
-- Versions are ordered newest first
-- From v5.0.0 each change has an English fallback and translations with the same prefix.
-- Earlier versions retain their original English strings.

ChangelogData = {
    {
        version = "v5.0.0",
        changes = {
            {
                EN = "major: track all 11 milestone skills per character and see their destinations in the list and pulldown",
                DE = "major: Für jeden Charakter werden die Ziele aller 11 Markstein-Fertigkeiten in der Textliste und der Pulldown-Liste angezeigt.",
                FR = "major: Retrouvez les destinations des 11 compétences de jalon de chaque personnage dans la liste et le menu déroulant.",
                ES = "major: Consulta los destinos de las 11 habilidades de hito de cada personaje en la lista y en el menú desplegable.",
                RU = "major: В обычном и раскрывающемся списках теперь видны места привязки всех 11 умений путевого камня для каждого персонажа.",
            },
            {
                EN = "feat: open Milestone Bindings with /trav milestones to identify a stone by location, search the catalogue or undo a change",
                DE = "feat: Mit /trav milestones öffnet Ihr die Marksteinbindungen. Dort könnt Ihr einen Markstein anhand Eures Standorts bestimmen, den Katalog durchsuchen oder eine Änderung rückgängig machen.",
                FR = "feat: Ouvrez « Jalons de voyage » avec /trav milestones pour identifier un jalon à partir de votre position, parcourir le catalogue ou annuler une modification.",
                ES = "feat: Abre «Vínculos de hitos» con /trav milestones para identificar un hito por tu ubicación, buscar en el catálogo o deshacer un cambio.",
                RU = "feat: Введите /trav milestones, чтобы открыть окно «Привязки путевых камней». В нём можно определить камень по своему местоположению, найти его в каталоге или отменить изменение.",
            },
            {
                EN = "feat: learn milestone destinations from English, German and French chat messages after successful travel through Travel Window II",
                DE = "feat: Nach einer erfolgreichen Reise über Travel Window II erkennt das Plugin Marksteinziele aus englischen, deutschen und französischen Chatmeldungen.",
                FR = "feat: Après un voyage réussi via Travel Window II, le plugin identifie les destinations des jalons grâce aux messages du canal de discussion en anglais, allemand ou français.",
                ES = "feat: Tras completar un viaje con Travel Window II, el complemento identifica los destinos de los hitos a partir de los mensajes del chat en inglés, alemán o francés.",
                RU = "feat: После успешного путешествия через Travel Window II плагин определяет места привязки по сообщениям чата на английском, немецком и французском языках.",
            },
            {
                EN = "feat: enable Milestone Silent Mode in General options to skip the prompt when binding a stone",
                DE = "feat: Aktiviert unter „Allgemein“ den stillen Modus für Marksteine, um beim Binden eines Marksteins den Dialog zu überspringen.",
                FR = "feat: Dans « Général », activez le mode silencieux des jalons pour éviter que la fenêtre ne s’ouvre quand vous vous liez à un jalon.",
                ES = "feat: Activa el modo silencioso de hitos en «General» para omitir el diálogo al vincularte a un hito.",
                RU = "feat: В разделе «Общие» включите тихий режим путевых камней, чтобы окно не открывалось при привязке к камню.",
            },
            {
                EN = "feat: use identified milestones on all six regional maps and keep them available in the navigation tray",
                DE = "feat: Erkannte Marksteine könnt Ihr auf allen sechs Regionalkarten und weiterhin in der Navigationsleiste nutzen.",
                FR = "feat: Utilisez vos jalons identifiés sur les six cartes régionales et dans la barre de navigation.",
                ES = "feat: Usa los hitos identificados en los seis mapas regionales y en la barra de navegación.",
                RU = "feat: Опознанные путевые камни доступны на всех шести картах регионов и на панели навигации.",
            },
            {
                EN = "feat: Map View is now the default for characters without a saved view",
                DE = "feat: Für Charaktere ohne gespeicherte Ansicht ist die Kartenansicht jetzt voreingestellt.",
                FR = "feat: La carte est désormais la vue par défaut des personnages sans vue enregistrée.",
                ES = "feat: La vista de mapa es ahora la predeterminada para los personajes sin una vista guardada.",
                RU = "feat: Для персонажей без сохранённого вида теперь по умолчанию открывается карта.",
            },
            {
                EN = "feat: read in-game release notes in your language starting with v5.0.0",
                DE = "feat: Ab v5.0.0 könnt Ihr die Versionshinweise im Spiel auf Deutsch lesen.",
                FR = "feat: À partir de la version v5.0.0, les notes de mise à jour sont disponibles en français dans le jeu.",
                ES = "feat: A partir de la versión v5.0.0 puedes leer las notas de actualización en español dentro del juego.",
                RU = "feat: Начиная с версии v5.0.0 описание обновлений можно читать в игре на русском языке.",
            },
            {
                EN = "fix: separated overlapping travel shortcuts at Thorin's Hall and adjusted map exits in Eriador, Rohan and Gondor",
                DE = "fix: Die Reisesymbole bei Thorins Halle überlappen sich nicht mehr. Die Kartenausgänge in Eriador, Rohan und Gondor wurden angepasst.",
                FR = "fix: Les raccourcis de voyage du Palais de Thorin ne se chevauchent plus. Les sorties des cartes de l’Eriador, du Rohan et du Gondor ont été ajustées.",
                ES = "fix: Los accesos directos de viaje en la Mansión de Thorin ya no se superponen. Se han ajustado las salidas de los mapas de Eriador, Rohan y Gondor.",
                RU = "fix: Значки путешествия к Чертогам Торина больше не перекрывают друг друга. Изменены области перехода на картах Эриадора, Рохана и Гондора.",
            },
        }
    },
    {
        version = "v4.13.0",
        changes = {
            "feat: added Mordor as the sixth Map View region, with its button between Gondor and Haradwaith",
            "feat: arranged markers on Gondor and Mordor map view to accurately depict their geographical locations for all classes",
            "fix: Map View hotspots respond immediately after plugin load",
        }
    },
    {
        version = "v4.12.1",
        changes = {
            "feat: updated travel skill data and translations for U50.1",
            "fix: corrected the Warden and Mariner skill assignments for Urotar",
            "fix: completed German and French translations for U50.1 skills and barter data",
            "fix: corrected German translations for Tírith Rhaw maps",
        }
    },
    {
        version = "v4.12.0",
        changes = {
            "feat: added U50 travel skills with translations and map locations",
            "feat: updated travel skill and reputation translations",
            "fix: improved Map View quickslot border drawing",
            "fix: Map View now skips skills whose shortcuts cannot be loaded",
        }
    },
    {
        version = "v4.11.0",
        changes = {
            "feature: Travel Window now supports scaling with the global UI scale - set the checkbox in the ingame plugin manager for this to take effect",
            "fix: Map View background now follows the Travel Window opacity setting",
        }
    },
    {
        version = "v4.10.0",
        changes = {
            "feat: Map View now has an option to include learned and unlearned skill borders",
            "fix: German UI terminology is now more consistent",
            "fix: French UI terminology is now more consistent",
            "fix: Map View travel shortcuts no longer overlap the bottom controls in classic mode",
            "fix: Map View and navigation panel positioning stay correct when switching layouts and resizing",
            "fix: grid and list views now recalculate layout and scroll ranges correctly after resizing or changing skill counts",
        }
    },
    {
        version = "v4.9.0",
        changes = {
            "feat: map-view skills can now be hidden through their context menu",
            "fix: release archives no longer include non-runtime repository folders",
            "fix: disabled racial travel skills no longer appear in map view",
            "fix: corrected map positions for After-battle Osgiliath and Henneth Annun",
            "fix: corrected the Spanish translation for Mark of the Angle",
            "fix: map quickslots now scale correctly with the map",
            "fix: map navigation rows no longer shift after acquiring a travel skill",
        }
    },
    {
        version = "v4.8.0",
        changes = {
            "feat: major ES translation support - all skills and most of the interface should be translated, bug reports welcome",
            "feat: minor RU translation added",
            "feat: minor DE translations added",
            "feat: skills now have a \"Hide Skill\" option in their context menu in Text List and Icon Grid view (more views to get that later)",
            "feat: added option to hide update notification window permanently",
            "feat: changelog window can now be opened from the general settings tab",
            "fix: global settings were being replaced by character settings on close",
        }
    },
    {
        version = "v4.7.0",
        changes = {
            "feat: updated vendor names in the Find Tab and refreshed RU skill and source translations up to U47.1",
            "fix: fixed travel to kinship member's house in FR after unannounced renaming of skill by SSG",
            "fix: sorting of travel skills should now always behave correctly again",
            "fix: plugin now loads again for creep characters when travel skills have no acquisition data",
            "fix: more stable handling of localized skill data under the hood",
        }
    },
    {
        version = "v4.6.0",
        changes = {
            "feat: added choice of previous font (Lucida) to font size options, this font only has one size",
            "feat: map view now supports in-map region navigation hotspots between major regions",
            "feat: this hotspot behavior mimics the ingame map behavior and has refined clickable areas",
            "fix: import of very old plugin settings is now more robust for several settings",
            "fix: adjusted spacing of radio buttons for font option",
        }
    },
    {
        version = "v4.5.0",
        changes = {
            "feat: map view can now be scaled/resized proportionally by dragging the bottom right corner",
            "feat: options are reorganized into clearer groups in the general settings panel",
            "feat: font size for Text List and Pulldown views can now be set to Small, Medium or Large in options",
            "fix: map view will always be hidden on startup as it takes up a lot of space",
            "fix: map mode fade-out no longer triggers unexpectedly when releasing the mouse",
            "fix: map navigation panel alignment improved",
            "fix: deed requirements were corrected for selected Umbar travel skills",
        }
    },
    {
        version = "v4.4.0",
        changes = {
            "feat: Travel Button icon can now be selected from four variants in options and settings menu",
            "feat: Travel Button size can now be set to 100%, 150% or 200%",
            "fix: Main Window, Travel  Button and Map Mode have smarter defaults for on screen position",
        }
    },
    {
        version = "v4.3.1",
        changes = {
            "fix: hiding overlapping skills fixed for Dun Shuma, Galterv and Utug-Bur",
            "fix: navigation panel in map view now has the same transparency as the rest of the window in all scenarios",
        }
    },
    {
        version = "v4.3.0",
        changes = {
            "feat: Shortcuts at the bottom of the Map View can be now sorted through drag and drop, the sort order is saved per character",
            "feat: The \"Gondor\" region name in Map View updated to \"Gondor/Mordor\" for clarity",
            "feat: Several travel destination vendors (Aralath, Lumgâna, Alahamâr, Semanísi) added as alternative purchase sources for relevant skills",
            "feat: Corrected reputation requirements for some teleports to match actual in-game unlock requirements (U46.1 changes)",
            "feat: Navigation panel in Map View height increased from 65px to 68px for better spacing and icon visibility",
            "feat: Removed the filter in the enable tab, allowing all trained shortcuts to appear in the sort list regardless of type",
            "feat: Allegiance skills will now show in the navigation panel of the map view",
            "feat: several changes to underlying code making it more extensible and robust",
            "fix: fixed map location coordinates for West Angmar and East Angmar travel points",
        }
    },
    {
        version = "v4.2.0",
        changes = {
            "major: V4 introduced a map mode view, turn it on through right-click menu or in options",
            "enhance: the main window will now be protected from moving off the screen",
            "enhance: option and notifications windows will follow mini ui preference and behave consistently",
            "enhance: Return To Camp will now be shown for Hunters in the Map View",
            "fix: reputation levels in Find Tab are now correct for Mur Ghala regions",
            "fix: hovering on skills in map view no longer forcibly changes the map opacity",
            "fix: stop options window from snapping back when releasing shift-move",
            "fix: dragging windows when shift-moving should now behave more consistently",
            "fix: dragging the main window in LotRO-skinned mode is now more stable",
        }
    },
    {
        version = "v4.1.1",
        changes = {
            "major: V4 introduced a map mode view, turn it on through right-click menu or in options",
            "fix: update mode radio in settings windows when changed from settings menu",
            "fix: make spacing between mode options and other options consistent",
        }
    },
    {
        version = "v4.1.0",
        changes = {
            "major: V4 introduced a map mode view, turn it on through right-click menu or in options",
            "enhance: to make the new map mode easier to find, mode selection has been added to the options window",
            "enhance: Map View will now store its last position and size separately from other window modes",
            "enhance: navigation panel at the bottom of Map View now has the right-click menu",
            "enhance: adding default for Mûr Ghala Sârz in RU client",
            "fix: some racial travel skills were missing from Map View, they are now back in this view",
            "enhance: updated settings handling under the hood to be more robust",
        }
    },
    {
        version = "v4.0.0",
        changes = {
            "major: introducing a brand new view mode called Map Mode",
            "major: check it out by right-clicking the TW II window, select MODE and then MAP VIEW",
            "enhance: adding new notification window notifying of changes in installed update",
            "enhance: adding some region labels to U46 skill data for EN/DE/FR/RU",
            "enhance: vendor and skillname updates from U46.0.1 for FR"
        }
    },
    {
        version = "v3.2.0",
        changes = {
            "enhance: window positioning is happening now relative to screen rather than absolute - positioning will work now much better if screen resolutions changes",
            "enhance: add new skills from U46 in EN/DE/FR",
            "enhance: add skills from U45.X in RU",
            "enhance: adjust Annak-Khurfu map location",
            "fix: updated to support skills renamed in U45.X in EN/DE/FR/RU"
        }
    },
    {
        version = "v3.1.0",
        changes = {
            "enhance: the skill type is now an optional part of the skill label and can be turned off  - affects text list and tab pulldown view only",
            "enhance: the text list view now does not force line breaks forcing inconsistent line height",
            "enhance: the pulldown tab view can now be resized horizontally",
            "fix: map window is again loading for creep characters",
            "fix: the reputation requirement for King's Gondor version of Dol Amroth is correctly shown as friend",
            "fix: the Find tab now shows updated lower levels for Hunter skills learned earlier after rework",
            "fix: all skills for travel to King's Gondor version of Dol Amroth will be recognized again in all languages official languagaes"
        }
    },
    {
        version = "v3.0.0",
        changes = {
            "enhance: the Find tab in options now has information on all obtainable skills and their sources",
            "enhance: the Find tab in options now has full support for all four supported langauges",
            "enhance: the Find tab in options now has better formatting of source entries",
            "enhance: added new travel skills from U44 in EN/DE/FR",
            "enhance: mini window can now be scaled down to width of one skill",
            "fix: Mariner skill for Lothlorien now has proper duplicate detection"
        }
    },
    {
        version = "v2.6.0",
        changes = {
            "enhance: added new travel skills from U43 in EN/DE/FR",
            "enhance: adding labels for eight more barter currencies for skill source tab"
        }
    },
    {
        version = "v2.5.1",
        changes = {
            "enhance: added Ikorbani faction, adding rep level required for U42 skills",
            "enhance: adding some tokennames to DE and FR to start filling the acquisition tab",
            "enhance: open pull-down list upwards/downwards based on screen check so it does not go off screen",
            "fix: wrong label for Guide to Jirush"
        }
    },
    {
        version = "v2.5.0",
        changes = {
            "enhance: U42 travel skills added for EN/FR/DE for all classes, with map coords, overlap settings and aquisition source",
            "enhance: removed no longer needed buttons and options menu for \"Check Trained Skills\" as TW II now reliably autodetects skill acquisition",
            "fix: Dol Amroth and Halrax now have correct coordinates on Haradwaith map for guide/muster/sail skills",
            "fix: Bej Magha skills will now be detected again after being renamed by SSG in U42"
        }
    },
    {
        version = "v2.4.4",
        changes = {
            "enhance: UI texts in RU - skill acquisition data tab should now be complete"
        }
    },
    {
        version = "v2.4.3",
        changes = {
            "enhance: minor enhancements to skill acquisition data for Find Skills tab in EN (skill acquisition data data should now be complete)",
            "enhance: updated most UI texts in DE (skill acquisition data still not fully supported)",
            "enhance: updated most UI texts in RU (skill acquisition data should now be complete)"
        }
    },
    {
        version = "v2.4.2",
        changes = {
            "enhance: plugin will be more resilient against mistakes by authors when adding new text for labels",
            "enhance: added many new text labels for RU client support (RU support is still unfinished and in beta status)",
            "enhance: skill info labels on learnable skills tab will be more readable (tab is fully functional in EN only, beta in DE/FR/RU)",
            "fix: new skill acquisition detection will now work in RU client",
            "fix: Ledger-Keepers in DE client now have a German label",
            "fix: multiple fixes to currency names and minor typos"
        }
    },
    {
        version = "v2.4.1",
        changes = {
            "fix: plugin will no longer fail to load in DE and FR client"
        }
    },
    {
        version = "v2.4.0",
        changes = {
            "add: newly learned skills will be detected automatically and become visible and usable in TW II",
            "add: new option to use skill name as label instead of location name",
            "add: incorporated RU translations by Svertalf",
            "add: new options tab with list of still learnable travel skills",
            "add: acquisition method for skills on still learnable skills tab (beta, EN only)",
            "enhance: checkboxes in options now have better labels so checkbox marked means \"turned on\"",
            "enhance: minor improvements to main window, mostly fixing scaling issues"
        }
    },
    {
        version = "v2.3.1",
        changes = {
            "add: option to turn off zone names in labels",
            "fix: icons on maps sometimes not turning on/off properly"
        }
    },
    {
        version = "v2.3.0",
        changes = {
            "add: grid tab sorting through drag & drop",
            "add: all travel skill labels now also have data for the zone (i.e. \"Michel Delving\" is in zone \"Shire\")",
            "add: enabled list now has labelled sections",
            "add: options window position can be locked now",
            "add: toggle button position can be locked now",
            "add: Bej Maghda travel skill and map location in EN/DE/FR client",
            "enhance: code cleanup in multiple methods under the hood",
            "fix: rare case for window width snapping that was adding extra padding",
            "fix: scroll height calculation for scroll bar",
            "fix: ambiguity in Beorning racial skill in EN/DE/FR client",
            "fix: Mariner Tharbad skill name & label in FR client"
        }
    },
    {
        version = "v2.2.0",
        changes = {
            "add: sorting alphabetically by skill label",
            "add: sorting by zone level",
            "add: move skill in sort list up/down by 10 slots",
            "enhance: saving globals properly remembers hunter/mariner/warden skills for those classes",
            "enhance: smooth out grid resize snapping around a column midpoint",
            "enhance: remove dependency on Turbine utils, these can be removed if you do not need them for other plugins",
            "enhance: significantly improved skill data storage in codebase to prevent human mistakes when creating new releases",
            "fix: saving and loading globals will save properly every time and not mess up sort order",
            "fix: plugin will load again for creep characters",
            "fix: updated creep travel skills in EN/DE/FR"
        }
    },
    {
        version = "v2.1.0",
        changes = {
            "add: default and alphabetic ordering buttons in sorting tab (note: sort by name sorts by ingame name, not by TW II label)",
            "add: a fade out delay and option slider to control duration of that delay",
            "enhance: mini and legacy windows having the same minimum size",
            "enhance: resize hitbox now has highlight on hover",
            "enhance: increased size for mini-window resize hitbox",
            "enhance: overlapping skills button no longer turns off Lalia's market",
            "enhance: enable/disable overlapping skills buttons only show up if character has overlapping skills",
            "enhance: updated labels for King's Gondor Dol Amroth in EN/DE/FR",
            "enhance: download size of plugin reduced from 2MB+ to 200kb",
            "fix: last entry in text list being not visible in legacy window",
            "fix: made row snapping much smoother",
            "fix: multiple small resizing issues"
        }
    },
    {
        version = "v2.0.0",
        changes = {
            "adds a mini window option offering an alternative interface with minimal window size",
            "adds skills snapping for cleaner resizing of main and mini windows",
            "adds slider to control speed of fadeout to min opacity",
            "adds the ability to save a global preset so main options can be transferred to alts",
            "adds option to control whether Esc closes main Travel window",
            "adds enable/disable all buttons in enable options tab",
            "adds enable/disable button for overlapping class/reputation skills in enable options tab",
            "sets default sort so racial & class skills come after general skills to get closer to level progression sorting",
            "fixes Travel Window opening behind chat and Travel Button",
            "fixes missing Return to Dol Amroth (Western Gondor) in DE client",
            "significant code cleanup under the hood for more reliable and maintainable code"
        }
    },
}
