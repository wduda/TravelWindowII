# Travel Window II user manual

Travel Window II presents your character's travel skills in one window. Use the context menu and options to choose how they appear.

## Install and start

Install the release package in LOTRO's Plugins folder, preserving the extracted TravelWindowII directory. Open the game's Plugin Manager and load **Travel Window II**.

Use the toggle button or type `/trav toggle` to show or hide the window. The commands also accept `/travel`.

| Command | Action |
|---|---|
| `/trav show` | Show the travel window. |
| `/trav hide` | Hide the travel window. |
| `/trav toggle` | Show or hide the travel window. |
| `/trav scan` | Open the Skill Explorer to browse native skill IDs. |
| `/trav update` | Open the update notification. |
| `/trav milestones` | Open Milestone Bindings to identify or correct a destination. |

### Read the release notes

After an update, the window lists changes since the last version you acknowledged, newest first. Starting with v5.0.0, the notes follow the plugin's language. Older releases and any untranslated entries appear in English.

Choose **Close** to acknowledge the update or **Show Again Later** to see it again the next time the plugin loads. **Hide update notifications** turns off automatic reminders. You can still open the notes with `/trav update`.

## Choose a view

Characters without a saved view start in **Map View**. To use your account’s preferred view instead, choose **Load Global Defaults** in General options. This also applies your other global settings.

Right-click the window to open its context menu. Choose a view, filter the kinds of travel skills shown, or open the options.

| View | How to use it |
|---|---|
| Text list | Click a destination to use its skill. |
| Icon grid | Hover an icon for its native skill tooltip and click to travel. |
| Carousel | Scroll through the skills and use the center icon. |
| Pulldown | Select a destination, then click the skill icon. The direct-travel option activates the skill when you select its destination. |
| Map | Choose a region and click a travel shortcut. |

The options include Classic and Mini styling, visibility and filtering. In General options, **Skill Label Font Size** changes the text in the list and pulldown. Use the toggle button options or the context menu to choose its icon and size. The General options show a preview.

In Map view, use the region buttons or click a highlighted map connector to switch regions. The map options control the green borders for learned skills and red borders for unlearned skills separately. To hide an individual shortcut, right-click it and choose **Hide Skill**. You can enable it again in the skill options.

Free Peoples characters can choose **Eriador**, **Rhovanion**, **Rohan**, **Gondor**, **Mordor**, or **Haradwaith**. Map View remembers the selected region when you reload. Monster Players see their own map.

After you [identify a milestone skill](#milestone-bindings), look for its icon near the destination on the regional map. Click it to use the skill. Some destinations appear on two maps. For example, Stangard appears on both Rohan and Rhovanion. Rebinding the skill or undoing a change updates the icon immediately.

The navigation tray below the map keeps all your enabled, learned milestone skills in their usual order. You can use the same skill from the tray or the map. Unidentified skills and destinations without a position on the current map appear only in the tray. If two icons would overlap, the first milestone in tray order gets the map position.

On Mordor, hover over the printed exits to Rohan, Rhovanion, or Gondor and click to follow the highlighted connector. The lower edge around Harondor and Near Harad leads to Haradwaith. To return to Mordor, use the printed **To Mordor** exit on Rohan, Gondor, or Haradwaith, or select the **Mordor** button from any Free Peoples map.

Draugardh travel shortcuts appear on Mordor. Some destinations near the Gondor border, including Estolad Lân, after-battle Osgiliath, and Bâr Thorenion, can be used from either map.

## Arrange skills

Use the options' sorting tab to move skills manually or choose **Sort by Name**, **Sort by Label**, **Sort by Level** or **Reset to Default**.

Each sort button reorders the skills once. TWII remembers the resulting order and restores it when you reload.

## Milestone Bindings

Open **Milestone Bindings** from the right-click menu or type `/trav milestones`.

Identifying a milestone or learning a more accurate destination name updates its text in place. Both A–Z buttons use an identified milestone's destination name.

### Skip the binding prompt

Under **Options → General**, turn on **Milestone Silent Mode** to bind a stone without opening a window. This setting is off by default. You can still open `/trav milestones` at any time.

Use the skill through Travel Window II. When an English, German or French success message names the destination, the plugin can learn it automatically. Until then, the previous destination stays visible, or the skill stays **Unidentified**. A generic message such as `Return Home 4` leaves the binding unchanged.

### Identify a newly bound milestone

1. Bind a milestone in the game and stay beside the stone.
2. If the prompt does not appear, type `/trav milestones`. With one learned milestone, the comparison opens directly. Click **Use my location**. With several, hover over the icons to check their tooltips, then click the text beside the skill you just bound.
3. Compare **Current** with **Record**. Check the skill icon's tooltip and choose **Confirm** to save. If the suggestion is wrong or missing, choose **Search catalogue**. Confirming closes the popup opened by a new bind.
4. Travel using that skill from TWII. When the game reports its destination by name, TWII uses that exact destination text in the list and pulldown.

Close any milestone page with **Later**, the red square in Mini, or the window close button in Classic. Closing discards an unconfirmed change. Reopen the window from **Milestone Bindings** or with `/trav milestones`.

Switch **Use minimal UI** in General options to change the style immediately. The open milestone page keeps its position, selection and search text.

TWII remembers which destination belongs to each character's milestone skills. Identifying a destination records what the game skill does. To change where a skill takes you, bind it at a stone in the game.

### Choose a catalogue entry

Choose **Search catalogue** on the comparison page and type a destination or territory. Choose a result to review it, then **Confirm** to save. **Back** from Search restores the previous suggestion without requesting your location again.

Catalogue labels use the available place name. An indoor entry is marked **Indoors** and can be selected manually. A destination name learned from successful travel takes priority over the catalogue caption.

If a successful-use name exactly identifies another known destination, TWII corrects the used skill's association.

If travel reports only the generic skill name, open the skill's native tooltip to check its destination or use **Search catalogue** to identify it manually. Travel via TWII to let the plugin correct the assignment for that skill. Travel from the game hotbar can also confirm the name of an already assigned destination when the success message uniquely matches the catalogue.

### Remember real destination names

Your character has its own skill bindings. The names learned from successful travel are collected across your account and restored after a reload.

When a named success has no known destination entry, the name stays visible for the session. Identify that destination in the catalogue to add the name to the account collection.

The latest accepted name is used for display. Earlier distinct names stay in the collection for later catalogue review. A collected name in your client's language is preferred. A collected English name provides the fallback until a name in that language is available.

### Correct an assignment

Open **Milestone Bindings**. With one learned milestone you can search or forget immediately. With several, click the skill icon and choose **Review selected skill** to skip the location lookup.

- Choose **Search catalogue** to find a replacement. **Confirm** becomes available when there is a destination to record.
- Choose **Forget binding** to preview clearing the record, then **Confirm**. **Back** keeps the previous suggestion. Forget is disabled for an unidentified skill. The game binding stays in place.

After a manual correction, the window stays open. Use **Undo** to review and reverse the change. Collected destination names are retained.

### Language and save messages

TWII recognizes binding confirmations and named travel messages in English, German and French. Manual identification and UI instructions support English, German, French, Spanish and Russian.

A newly purchased milestone skill may still need its first binding. If you use an unidentified skill through TWII and the game reports that it has no destination, TWII can show **Unbound** in English, **Ungebunden** in German or **Non lié** in French. It stays in the navigation tray without a map icon. This temporary label clears on the next bind or reload. A missing reply alone leaves the skill unchanged.

If the game cannot confirm completion of the first file load, the window offers an explicit first-use initialization. Use it when creating a new store. Allow an existing store to finish loading before making that choice.

Save errors appear in chat. Open **Milestone Bindings** to retry. The **Destination-name collection** page provides the retry for collected names.

## Further reading

See the [changelog](CHANGELOG.md) for release history. The [developer knowledge base](doc/knowledge/README.md) records the technical explanations, source evidence and client checks still awaiting verification.
