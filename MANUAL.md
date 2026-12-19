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
| `/trav scan` | Rescan your character's travel skills. |
| `/trav update` | Open the update notification. |
| `/trav milestones` | Open milestone identification and review in builds with the milestone feature. |

## Choose a view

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

On Mordor, hover over the printed exits to Rohan, Rhovanion, or Gondor and click to follow the highlighted connector. The lower edge around Harondor and Near Harad leads to Haradwaith. To return to Mordor, use the printed **To Mordor** exit on Rohan, Gondor, or Haradwaith, or select the **Mordor** button from any Free Peoples map.

Draugardh travel shortcuts appear on Mordor. Some destinations near the Gondor border, including Estolad Lân, after-battle Osgiliath, and Bâr Thorenion, can be used from either map.

## Arrange skills

Use the options' sorting tab to move skills manually or choose **Sort by Name**, **Sort by Label**, **Sort by Level** or **Reset to Default**.

Each sort button reorders the skills once. TWII remembers the resulting order and restores it when you reload.

## Milestone bindings

These instructions require a build that includes the milestone implementation. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332)

Identifying a milestone or learning a more accurate destination name updates its text in place. Both A–Z buttons use an identified milestone's destination name.

### Identify a newly bound milestone

1. Bind a milestone in the game and stay beside that stone. The popup lists the learned skills from top to bottom in milestone-number order. Hover over an icon to see its native tooltip.
2. Click the text to the right of the skill you just bound to capture your location. Each row shows the Return Home skill and its currently identified destination.
3. Review the proposed destination and confirm it. The comparison shows the current destination and the proposed record. Hover over the icon beside the milestone heading to see the skill's native tooltip again. If the game supplies no usable location, choose **Use my location** to try the other capture method or search the catalogue.
4. Travel using that skill from TWII. When the game reports its destination by name, TWII uses that exact destination text in the list and pulldown.

**Later** closes the popup. Reopen it from the **Milestone bindings** menu or with `/trav milestones`.

TWII remembers which destination belongs to each character's milestone skills. Identifying a destination records what the game skill does. To change where a skill takes you, bind it at a stone in the game.

### Choose a catalogue entry

The location capture suggests a nearby stone. Check the suggestion before confirming. To search by destination or territory, choose **Review selected skill**, then **Search catalogue**. Use **Back** from Search to return to the skill's edit page.

Catalogue labels use the available place name. An indoor entry is marked **Indoors** and can be selected manually. A destination name learned from successful travel takes priority over the catalogue caption.

If a successful-use name exactly identifies another known destination, TWII corrects the used skill's association. A generic message such as `Return Home 4` preserves the known destination and name.

If travel reports only the generic skill name, open the skill's native tooltip to check its destination or use **Review selected skill** to identify it manually. Travel via TWII to let the plugin correct the assignment for that skill. Travel from the game hotbar can also confirm the name of an already assigned destination when the success message uniquely matches the catalogue.

### Remember real destination names

Your character has its own skill bindings. The names learned from successful travel are collected across your account and restored after a reload.

When a named success has no known destination entry, the name stays visible for the session. Identify that destination in the catalogue to add the name to the account collection.

The latest accepted name is used for display. Earlier distinct names stay in the collection for later catalogue review. A collected name in your client's language is preferred. A collected English name provides the fallback until a name in that language is available.

### Correct an assignment

Open **Milestone bindings**, select a skill icon and choose **Review selected skill**. You can search for its destination, forget the recorded binding or review the available correction actions. **Swap bindings** exchanges two recorded destinations. **Correct skill** is offered when the latest single-skill change can be moved to another slot. Review both destinations before confirming. Use **Back** to return from the skill-selection page to the edit page.

Use **Undo** to review and reverse a recorded binding change. The collected destination names are retained.

### Language and save messages

Automatic binding and successful-use detection currently recognizes English game messages. Manual identification and UI instructions support English, German, French, Spanish and Russian.

If the game cannot confirm completion of the first file load, the window offers an explicit first-use initialization. Use it when creating a new store. Allow an existing store to finish loading before making that choice.

Save errors appear in chat. Open **Milestone bindings** to retry. The **Destination-name collection** page provides the retry for collected names.

## Further reading

See the [changelog](CHANGELOG.md) for release history. The [developer knowledge base](doc/knowledge/README.md) records the technical explanations, source evidence and client checks still awaiting verification.
