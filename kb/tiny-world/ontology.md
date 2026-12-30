# Tiny World ontology

This ontology describes the medieval kingdom game covered by the [Tiny World knowledge base](README.md).

## Who governs a place?

| Concept | Relationships |
| --- | --- |
| Crown | Governs a **realm**. The player directs one crown. Other rulers direct their own crowns. |
| Realm | Comprises the **counties** under one crown. The crown can delegate decisions within a **duchy**. |
| Duchy | Groups counties under a duke or duchess who can act on local needs and pursue priorities set by the crown. |
| County | Contains **settlements** that share a **market** and its prices. In the empty world, a county can be unclaimed or change hands between crowns. |
| Settlement | A village, town or city with its own people, livelihoods and history. People can move between settlements as opportunities change. |

## How does a crown direct its dukes?

A **duke or duchess** manages one duchy. The crown sets a standing **instruction** for that duchy. The **current aim** is the confirmed instruction. It stays in effect until the crown changes it. An individual **order** starts a specific project.

Dukes consider new projects every three game months. Their ability, loyalty, local needs and available funds influence whether they act. The **purse** is the share of local revenue available for their projects. The same instructions apply to every player-owned crown in a shared world.

| Instruction | What the duke prioritizes |
| --- | --- |
| As they see fit | Choose projects according to their own temperament. |
| Feed everyone | Relieve hunger, buy grain for the crown's reserves when it is cheap and release reserves when prices are high. |
| Grow the trades | Train workers and expand workshops to meet demand. |
| Better roads | Improve connections between towns and relieve congestion on roads, bridges and at ports. |
| Raise soldiers | Increase the local military levy where recruitment is low. |
| Nothing without you | Start no new projects. Existing orders continue. Restricting autonomy costs loyalty immediately and each month the restriction remains. |

## How do goods reach people?

| Concept | Relationships |
| --- | --- |
| Trade | An occupation through which **people** produce goods or provide services. Spinners turn wool into yarn. |
| Good | Something people use, make or exchange. Yarn is a product for spinners and a material for weavers. |
| Market | Brings supply and demand together in a county. Merchants move goods between markets when the journey is worthwhile. |
| Route | Connects markets by land or water. Distance, congestion and tolls affect the cost of moving goods. |
| Border | Separates realms. A closed crossing can interrupt a route even when merchants are trading between two other realms. |

## How do decisions affect the world?

| Concept | Relationships |
| --- | --- |
| Order | A decision by the player, a duke or another ruler that directs action in a settlement, a wider area or a whole realm. |
| Supply request | A buyer invites one or more crowns to supply goods on stated terms. Each supplier can accept, decline or propose different terms privately. The first agreement closes the request. |
| Promise | A commitment by one crown to deliver goods to another. Keeping or breaking a promise affects the buyer's **trust** in the seller. |
| Settlement | Delivery determines the supplier’s payment and how much of the buyer’s advance must be returned. A border closure can leave a promise partly or wholly unfulfilled. |
| Trust | How one crown views another. Low trust can lead a ruler to close a border. |
| Forecast | An estimate of how conditions might change with a proposed order compared with leaving things alone. |
| Outcome | A change observed in the world after a decision. Several events may have contributed to it. |

For example, a crown promises to deliver yarn to another kingdom. A third crown closes a border along the route. If the shipment fails to arrive, weavers may run short of yarn and the buyer may lose trust in the seller. One interruption can affect both a local market and relations between kingdoms.

## Multiplayer design concepts

Play mode, shared world and reservation describe the [accepted design for starting Tiny World](multiplayer.md#starting-tiny-world). The [multiplayer proposal](multiplayer.md) explains how the other concepts relate to play after launch.

| Concept | Relationships |
| --- | --- |
| Play mode | Single-player continues a local game under one player's control. Multiplayer connects human rulers to a shared world. |
| Shared world | A campaign with its own crowns, economy, clock and history. Its creator chooses an immediate or scheduled start and whether time pauses or slows when no humans are connected. |
| Reservation | A claim on a crown before a scheduled start. It protects the player's choice while they are away and becomes a reign when the campaign starts. |
| Owner | The human who claimed a crown in a world. Ownership lasts across disconnects. An unclaimed crown has an independent AI ruler. |
| Personal AI governor | Represents an absent owner. Each crown has its own instructions. The owner can review decisions and their consequences on return. |
| Governor authority | Determines what the governor may do. **Govern within instructions** limits commitments and spending. **Full authority** permits independent rule. **Essential care** maintains basic supplies and honours existing commitments. Changes apply to future decisions. |
| Governor personality | Ranks the choices that authority permits. An owner can mix aggressive, defensive, economic, ceding and negotiating tendencies or start from a historical example. |
| Personal preference | With the owner's consent, a [reserve preference](multiplayer.md#what-your-governor-remembers-q5) follows the account across participating campaigns. It cannot relax the crown's stated minimum. |
| Independent AI player | Governs a kingdom in its own right. Its proposed [reinforcement learning](multiplayer.md#independent-reinforcement-learning-player) uses outcomes from simulated campaigns to improve future decisions. |
| World knowledge | Facts and relationships specific to a campaign. Each ruler learns these separately in each world. |
| Reign | Begins when the campaign starts or the owner claims the crown, whichever comes later. It lasts until release and can span several sessions and periods of AI control. |
| Play session | A period of direct human control in one world. Reconnecting after an absence starts another session in the same reign. |
| Score | An account of results during a reign. Human and AI decisions earn separate scores. Their sum is the combined score. |

## Who controls time in a shared world?

Each shared world has one **calendar**. A month passes for all crowns together, including crowns governed by AI. A scheduled world waits for its announced start. After launch, a manual pause takes precedence over the creator's rule for an empty world.

| Concept | Rule |
| --- | --- |
| Running clock | Time passes automatically. Each world keeps its own pace. |
| Manual pause or hold | Any connected human ruler can stop the calendar for everyone. All rulers can see the name and crown of the person who paused. A month already being resolved finishes first. |
| Pause allowance | Each guest can start one pause per ten real minutes in that world, measured from the start of their previous pause. The creator is exempt. The allowance follows the ruler across reconnects and restarts. |
| Resume | Only the ruler who paused or the creator can restart the clock. A manual pause has no time limit. If both are away, it lasts until one returns and resumes play. |
| Advance one month | Only the creator can take this action, and only during a manual pause. One month passes for everyone. The same pause remains in effect. |
| Empty world | With no human rulers connected, an otherwise running world pauses or slows according to the creator's choice. A returning ruler restores normal speed automatically. A manual hold still requires an explicit resume. |
