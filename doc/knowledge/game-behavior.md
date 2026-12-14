# Game behavior

These findings describe the game signals that Travel Window II uses. The [milestone implementation reference](milestones/README.md) records current code behavior and verification status.

## A skill and its destination are separate

The game owns a milestone skill's binding. The same learned skill can be rebound at another stone. A bind announcement identifies that a binding changed, while successful travel can reveal the destination. The recorded English bind announcement supplies no milestone-slot identity. This is why the plugin needs the player to identify the affected skill. [Binding and identity observations](milestones/game-and-skill-behavior.md#binding-and-identity)

The native tooltip can show a dynamic destination that differs from the static skill definition. The inspected API supplies learned skill identities, while direct Lua access to that dynamic destination text remains unverified. The plugin obtains destination observations from successful-use messages and uses native tooltips for player recognition. [API and name-origin research](milestones/research.md)

## An attempted trip and a successful trip provide different evidence

The player reported that cancelled and cooldown-blocked attempts supply no successful-use message. A quickslot click therefore establishes an attempt. A later attributable combat message establishes completed use. The recorded examples used Combat - Player, with raw category 34 in later captures. Code uses the named Turbine enum. [Recorded client results](milestones/game-and-skill-behavior.md)

English success text can contain a destination or a generic form such as Return Home 2. A generic message supplies a skill identity without a place name. Inline RGB spans can appear around individual words, including benefit, so the parser normalizes balanced color tags before checking the complete message. [Native text examples](milestones/game-and-skill-behavior.md#generic-success-and-a-separately-named-tooltip)

A community report describes generic and named text from the same skill and unchanged binding, depending on earlier tooltip display. The screenshots preserve the visible induction labels. The cache mechanism, lifetime and reproducibility remain open questions. [Tooltip-loading report and pending comparison](milestones/tooltip-loading.md)

## Location, displayed name and availability are separate

A milestone object's position, its area and its destination name are different observations. Nearby landmarks can help label a stone provisionally. Cities may yield the nearest street or building instead of the town name. Actual successful-use text supplies the game-reported destination name. [Catalogue evidence model](milestones/catalogue-format.md)

Location matching uses the coordinate world reported with the position. A source's geographical region can describe a different namespace. The Red Book export, for example, reports Rhovanion for some markers associated with Gondor coordinate worlds in the existing inventory. Those source fields are retained separately. [Red Book enrichment](milestones/README.md#red-book-enrichment-december-8)

The supplied Red Book snapshot flags five indoor markers. Their internal coordinates have no usable world-map position. Records on nonzero content layers can depend on a festival or a later area phase. Coincident positions can represent distinct records, so matching needs identity and context as well as coordinates. [Source association](milestones/README.md#red-book-enrichment-december-8)

## Cooldown observations have limited scope

The stakeholder reports a shared milestone cooldown and separate cooldowns for some other travel skills. Their five-minute wait reflects the reductions on that character. A gap between two uses places an upper bound on the cooldown and does not establish an exact duration or the absence of a passive. Active-skill cooldown API accuracy and the proposed cooldown overlay remain research work. [Cooldown findings](milestones/cooldowns.md)
