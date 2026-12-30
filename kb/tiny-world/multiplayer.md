# Tiny World human multiplayer

Design proposal for the [Tiny World knowledge base](README.md) and its [ontology](ontology.md).

## 1. Overview

### Starting Tiny World

**Accepted design.** Choose Single-player or Multiplayer when opening Tiny World.

- **Single-player** keeps the current simulation. Start a game or load an existing local save, set the speed and pause whenever you like. No account or network connection is needed.
- **Multiplayer** offers **Create a world**, **Join a world** and **My worlds**. Creators can start immediately or schedule a start. The directory shows the start time, world status, human rulers and free crowns. Players can reserve a crown before launch. The world starts automatically at the scheduled time, even if its creator is away. Anyone can still claim a free crown years into the campaign.

Local saves and shared campaigns stay separate. Switching to Single-player leaves the shared world and preserves your crown there. You can keep playing alone even when the multiplayer service is unavailable.

### Agreed rules for multiplayer

| Decision | Rule |
| --- | --- |
| Q1. Joining | Anyone can choose any unclaimed crown at any time. A disconnected owner's crown stays reserved. |
| Q2. Time | Unless manually held, time runs normally with at least one human ruler connected. At creation, the creator chooses whether the world pauses or slows with nobody online. |
| Q3. Delegation | AI governs for absent players. Each player chooses their AI's authority and personality on joining and can change them at any time. |
| Q4. Scoring | Keep human and AI points separate and show both alongside their combined total. Record player, crown and connection history to support statistics. |
| Q5. Learning | Let governors learn from experience and test new strategies before considering generative AI. Distinguish general training, knowledge of a world and the owner's preferences. |

If 80 people have claimed crowns and 15 are online, 15 rule directly, AI governs 65 on behalf of their owners, and 38 crowns are open to newcomers.

Give humans and AI the same diplomatic opportunities. A human ruler can ask another crown for grain, negotiate terms and promise a shipment. A third ruler can change the outcome by closing a border. The reason to play together is that a decision in one kingdom changes the choices available to people elsewhere.

**Recommendation.** Start with the established world, its existing trade routes and a small group of testers. Keep all 118 crowns selectable from the outset. Prove that a deal survives a change of ruler, then test 118 people online together. Keep offline single-player available separately. The speed, scoring weights and performance targets below are proposals for testing.

[Assessment](#2-assessment-of-the-current-game) · [Player experience](#3-proposed-player-experience) · [Connecting and reconnecting](#connecting-and-reconnecting) · [History and scoring](#4-player-history-statistics-and-scoring) · [Architecture](#5-high-level-architecture) · [Delivery and tests](#6-delivery-proposal-and-tests)

## 2. Assessment of the current game

### 2.1 What carries over and what needs to change

| Area | What works today | Multiplayer consequence |
| --- | --- | --- |
| Shared economy | All crowns inhabit one world. Prices, migration, roads and borders connect them. | Calculate each world once so every ruler experiences the same harvest, shipment and border decision. |
| Government | The game distinguishes one player's crown from all other rulers. Dukes, appointments and automated decisions depend on that distinction. | Every crown needs its own governing authority. Joining, disconnecting and returning must change who decides without rebuilding the realm. |
| Personalities | Rulers already have temperaments such as careful, warlike or inclined to trade. Dukes can pursue priorities set by the player. | Build on those differences. Give each human a lasting say in how their representative chooses between permitted actions. |
| Diplomacy | Computer rulers initiate requests when they need supplies. The player can reply, negotiate and trade directly on markets. | Give humans the power to originate requests. At full human occupancy the current computer-initiated flow would otherwise disappear, even though merchants would still trade. |
| Information | The player's trade accounts, letters, remembered events and forecasts reflect one viewpoint. | Give every crown its own accounts and correspondence. Both parties must see the same terms and deliveries. |
| Time and continuity | One player controls speed, pause and local saves. | Everyone in a world needs one calendar and one recoverable history. A player can stop looking without stopping everybody else's game. |

The largest change is making the world independent of any one player's point of view. Simply sharing the current screen or save would leave one privileged ruler and conflicting accounts of events.

### 2.2 Opportunities for human contact

The two openings in the [reviewed version of Tiny World](https://github.com/ptengelmann/tiny-world/tree/83bdbf86a291fc2a8bb8d4d1f6c967a615f5364c) each ran for 24 simulated months with no human orders. A trading pair means merchants moved goods between two crowns in either direction. Each pair counts once, regardless of volume.

| Observation | Established world | Empty world |
| --- | ---: | ---: |
| Crowns | 118 | 118 |
| Populated settlements at the start | 46,468 | 118 |
| Counties per crown at the start | 1–360 | 1 |
| Distinct trading pairs in the first year | 864 | 7 |
| Distinct trading pairs across both years | 864 | 9 |

**Starting equal and meeting other humans are different goals.** The empty world offers an even start in people and supplies, but 106 of its 118 crowns had no foreign merchant trade in the first year of this run. The established world gives immediate reasons to negotiate. It also puts a one-county kingdom such as Ravnheim alongside Jarnheim's 360 counties.

Even in the established world, if eight humans chose crowns uniformly at random, an individual player would have about a **40% chance of having no direct human trading partner** among the other seven. This estimate uses the observed first-year partnerships and selection without replacement. Actual negotiation depends on player choices.

Show which available crowns already trade with humans. Keep every unclaimed crown available. For a later empty-world campaign, show nearby human settlements and potential shared frontiers before trade develops.

### 2.3 What the scale evidence supports

The existing simulation already advances all 118 crowns together. On one local machine the median time to advance a month was about **1.2 seconds** in the established world and **0.28 seconds** in the empty world. Both figures cover 24 months. The current checks also passed for save continuity, border enforcement, promises and refunds.

This is a baseline for one world with **zero networked players**. It leaves the cost of 118 simultaneous views, private histories, delegated rulers, forecasts and reconnects unmeasured. Test the busiest moments, especially when many people return after a month closes. A stable world with 118 claimed crowns and five people online proves little about 118 people playing at once.

### 2.4 What makes an open world fair

The current normal pace aims for a game month every three seconds. At that pace, a person away for one hour could miss a century. Even a world that pauses when empty can advance all night if just one player stays connected. The **normal speed while people are online** matters as much as the empty-world setting.

Early arrivals also get first choice of kingdoms. Show newcomers what they are inheriting. For the first campaigns, measure improvements in food security, prosperity and reliability against each realm's condition at handover. Ranking by total wealth or territory alone would reward starting size. Keep campaigns open-ended while testing what makes people return.

## 3. Proposed player experience

### 3.1 Create, join and inherit (Q1)

1. **Create.** Choose a world, a crown and the clock policy for when everyone is away. Choose **Start now** or **Schedule for later** with a date, time and time zone. Publish the world immediately in either case. The creator has the same powers over their own realm as everyone else.
2. **Find a world.** Show the start date and time in each visitor's local time zone and label the zone. Show **Scheduled** with a countdown, or **Running**, **Slowed** or **Paused** with the original start time and current game date. Include the pace, clock policy, online rulers and free crowns. Anyone can join while a crown is available. No invitation, approval, minimum population or restart is needed.
3. **Choose.** Show the full list and map, with optional filters for human neighbours, trade partners and difficulty. Give a public briefing on land, population, food security, financial health and obligations. Keep private letters and exact plans confidential. Selecting a free crown briefly holds it for one player in that world. Other players see it as unavailable. Confirming ties the crown to the player’s account across sessions. An abandoned selection becomes available again.
4. **Take over.** Choose the AI's authority and personality for absences. In a world already under way, inherit the current treasury, shortages, roads, border policies, trade obligations and reputation. Present a concise briefing on urgent decisions, recent events and the next deadline. Joining never rewinds the world or cancels a shipment.

**Scheduled worlds.** Players can reserve a crown and set up their AI before the start. They can leave and come back without losing the reservation. While waiting, the calendar stays still, orders are closed and nobody earns points or playtime.

At the scheduled time the world starts automatically, even if the creator is away. Owners present in the waiting room take control. AI represents absent owners. If nobody is present, the world starts paused or at reduced speed according to the creator's choice. A later arrival automatically resumes a world paused because it was empty. An early arrival cannot start a scheduled one.

One person may hold one crown per world. A world with 118 owners is full even if all of them are away. New players can choose another world or create one.

### 3.2 Crown ownership and control

| Crown status | Who governs while time advances | Available to newcomers |
| --- | --- | --- |
| Unclaimed | An independent AI ruler | Yes, at any time |
| Claimed and connected | The human owner, with their chosen delegation to dukes | No |
| Claimed and disconnected | AI acting for the absent owner | No |
| Voluntarily relinquished | An independent AI ruler takes over the existing kingdom | Yes, once released |

At every handover, exactly one ruler has final authority. An order already accepted stays in force. A pending offer stays with the crown. An unfinished private draft cannot commit the next ruler. The returning human sees what the AI did, why it acted, what it spent and which promises remain outstanding.

#### Connecting and reconnecting

**Your account holds the crown across play sessions.** You can return on a different device or network, even when every crown is taken. Only **Release crown** gives up your seat.

1. **Connect.** Sign in to Multiplayer. Choose a free crown or select **My worlds → Resume** for one you own. Before launch you return to the waiting room. After launch the game shows the latest confirmed state of your realm and tells you when you have control.
2. **Leave deliberately.** During a campaign, choosing **Leave world** or switching to solo play immediately hands authority to your AI. If you are the last ruler online, the world pauses or slows according to its published rule.
3. **Lose the connection.** The game shows **Reconnecting** and disables new orders while it retries automatically. The server waits briefly for contact. If contact returns in time, the same session continues. Otherwise the server confirms the disconnect and hands over control just as if you had left deliberately. Further failed attempts leave the AI in charge.
4. **Return.** If automatic reconnection fails, sign back in and choose **Resume**. The AI remains responsible until the server confirms the handover. You see what changed while you were away, the outcome of your last order, AI decisions and urgent deadlines. Once **You have control** appears, you can issue orders again.
5. **Change devices.** If another device still controls your crown, the game asks you to confirm **Take control here**. The previous device becomes read-only. It cannot automatically take control back. A direct switch counts as one continuous session.

For example, you accept a grain deal and lose your connection before seeing a reply. On return, if the world accepted the deal, you see the existing shipment and payment. If it did not, you see whether the offer is still open, expired or was handled by your AI. The game never resubmits the deal on its own.

### 3.3 Each human chooses their AI's authority (Q3)

Every human, including the creator, chooses a policy for their own crown on joining. They can change it at any time. A change applies to future AI decisions and preserves commitments already made. Show the active choice and its consequences before the player leaves.

| Choice | What the AI may decide | Example during a grain shortage |
| --- | --- | --- |
| 1. Govern within instructions | Run the economy, negotiate and invest within the owner's priorities and spending limits. Reserve major commitments for the owner by default. | Buy grain within budget and protect the minimum food reserve. |
| 2. Full authority | Exercise the same powers as an independent AI ruler, including long-term commitments where the game allows them. | Negotiate a long supply agreement or change export policy. |
| 3. Essential care | Honour existing commitments and maintain basic supplies. Defer optional projects and new diplomatic commitments. | Release stores or make an emergency market purchase. Leave a long-term offer for the owner. |

Recommend the first choice on joining. All three keep the AI in charge during absence. None lets it give away the human's seat, switch its own authority or change the world's clock.

### 3.4 Design a personality

**Authority determines which actions are allowed. Personality determines which allowed action the AI prefers.** A player can start with a historical example or create a custom mix. They can name it, set each tendency to low, medium or high, and preview how the AI would respond to the same dilemma before choosing it. Editing a personality never expands the AI's authority.

Suppose a neighbour requests grain just before a poor harvest. The crown has a surplus today, but may need it later. Each historical example below draws on one documented decision. The proposed responses are fictional game choices.

| Tendency | Inspiration | Likely response to the grain request |
| --- | --- | --- |
| Aggressive | [Akbar's expansion into Gujarat and access to maritime trade](https://www.metmuseum.org/essays/the-art-of-the-mughals-before-1600) | Press for a premium or a foothold in a new market, accepting the risk of losing the deal. |
| Defensive | [Alfred's fortification of Christchurch](https://www.english-heritage.org.uk/visit/places/christchurch-castle-and-norman-house/history/) | Protect a larger reserve and offer only what the realm can spare after a poor harvest. |
| Economic | [Hatshepsut's renewal of long-distance trade](https://www.metmuseum.org/exhibitions/listings/2006/hatshepsut) | Compare earnings after carriage and duties, favouring a reliable customer over a one-off windfall. |
| Ceding | [The sale of Louisiana under Napoleon](https://www.monticello.org/louisiana-timeline) | Concede part of the asking price to preserve a valuable relationship. Where county sales are available, consider a territorial concession only with the owner's permission. |
| Negotiating | [Theodore Roosevelt's role in the Portsmouth talks](https://history.state.gov/milestones/1899-1913/portsmouth-treaty) | Counter with a smaller shipment now and an offer to revisit the balance after harvest. |

For example, **defensive at home and flexible abroad** combines strong defensive and negotiating tendencies. The AI protects the owner's food reserve first, then negotiates over the surplus. If the owner chose essential care, it holds the offer for them. The return briefing explains which instruction decided the outcome.

The styles work with the game's existing economy and borders. Aggressive play can involve commercial pressure today. Battles and conquest remain outside the first multiplayer release.

#### What your governor remembers (Q5)

**The server database stores your personal AI governor, its settings and what it learns.** Your multiplayer account identifies you as the owner. The browser keeps no permanent copy. Sign in from any device to use the same governor across campaigns, even after a server restart. You keep your governor when you release a crown. Offline single-player keeps its existing local saves.

- **Personal experience** comes from your choices, corrections and the results of decisions made on your behalf. The governor can learn which strategies tend to suit you across campaigns. Your current instructions and authority limits always take priority.
- **World knowledge** stays in the campaign where it arose. Each kingdom has its own supplies, promises, trade routes and relationships. Private information from one world cannot influence play in another.
- **General training** lets AI rulers try new strategies in simulated campaigns. The proposed fairness rule keeps the same general AI version throughout each competitive campaign.

For example, if you repeatedly turn down profitable grain sales to protect winter reserves, your governor can learn to favour a larger buffer in future kingdoms. It must assess each kingdom's actual stores and harvest prospects afresh. A neighbour's broken promise in one world has no bearing on trust in another.

#### Independent reinforcement-learning player

The proposed AI player makes decisions for its own kingdom. Its goal is to improve the kingdom over time under the same rules and with the same information as a human ruler. The personal governor remains responsible for an absent owner's instructions. Independent play earns no points for a later human owner.

Tiny World supports open-ended play. The learning player needs a goal for each training campaign, even when the human game has no finish line. A proposed first goal is to keep people fed through winter while honouring existing commitments. Grain stocks and silver help the ruler judge its options. The test measures what happened to people and whether deliveries arrived. A full granary alone earns no reward. Resilience is tested by repeating the exercise under a shock and observing the recovery.

Personality is part of training. A defensive ruler might keep a reserve, an economic ruler might sell grain and secure replacement supplies, and a negotiating ruler might agree to deliver in stages. Each can learn when its usual approach fails. Compare them against the same goal and across different starting positions. A cautious ruler should still be able to recognise a safe sale.

The server database retains tested strategies and their evaluation history. Each competitive world uses one published version throughout its life. The ruler can adapt to events it observes in that world. Private information and personal governor preferences stay separate from general learning.

The initial allocation of nations will determine which crowns a learning player may occupy. This decision is deferred (Q16).

### 3.5 The shared clock (Q2, Q17–Q19)

Any connected ruler can pause the world. Each guest may do so once every ten real minutes in that world, measured from the start of their last pause. The creator can pause without a limit. All rulers see who paused.

A manual pause lasts until the ruler who paused or the creator resumes the clock. Only the creator can advance a held calendar one month at a time. Each step leaves the calendar held. These rights and the waiting period survive a disconnect, a change of device or a server restart.

When the clock is running, the following rules govern automatic changes of pace.

At creation, publish one of the two rules below. It takes effect from the start of the campaign. Count only owners connected to govern this world. Browsing the directory, viewing a read-only screen or playing solo cannot keep the shared clock running at normal speed.

| Connected human rulers | 1. Pause when everyone leaves | 2. Slow down when everyone leaves |
| --- | --- | --- |
| One or more | Normal multiplayer speed. AI governs each absent owner's crown. | Same normal speed and AI cover. |
| Last human leaves | Freeze the calendar, AI decisions, movement and deadlines together. | All crowns continue under AI at reduced speed, respecting each owner's instructions. |
| First human returns or claims an available crown | Resume from the same moment. | Restore normal speed from the current moment. |

The directory and unclaimed crowns stay available in both modes. Preserve progress through the current month on every transition. Never replay a missed interval at accelerated speed. A personal disconnect cannot stop the world while another human is playing.

**Suggested playtest speeds.** Try one game month every four real hours at normal speed and every sixteen hours at slow speed. In an eight-hour absence the world advances two months if someone stays online, half a month if everyone leaves in slow mode, or no time in pause mode. These are starting values to test with players.

Negotiation happens immediately. Shipments and construction take game time. Show the next decision deadline in game time and its estimated local time at the current speed. Give ordinary requests at least six game months for replies, equivalent to a day at normal speed. Start the delivery period when the parties agree.

### 3.6 Humans can request supplies

In a separate two-year run, computer rulers sent 170 supply requests. One was Harrowmere asking Bramholt, Ostrava and Argael for alum for its dyers. Here is how that situation could play out with humans.

1. Harrowmere's player sees a shortage, selects **Request supplies** and specifies the amount, price, destination and deadline. They can approach one crown or invite competing offers.
2. Bramholt offers the requested amount. Ostrava counters with a higher price and earlier delivery. Argael declines. An AI representative can answer for an absent owner within its authority.
3. Harrowmere chooses one offer. Both crowns see the same commitment, advance payment and delivery date. The competing offers close. A late reply cannot sell the same contract twice.
4. A third crown closes a crossing. Both parties see whether the shipment can reroute or must wait. On settlement, both see the amount delivered, payment, any refund and the reason for a shortfall.

Direct market purchases remain available. A negotiated request adds another ruler's explicit commitment. A record of deliveries helps human players decide whom to trust. It should distinguish an external blockade from a supplier choosing to break a promise.

## 4. Player history, statistics and scoring

### 4.1 What the world records

Keep a history for each player's time governing a particular crown in a particular world. The same person can play in multiple worlds. Changing a display name, device or network must preserve that history. A new owner inherits the kingdom's circumstances and obligations. The previous owner's points stay with the previous owner.

| Record | What it should establish |
| --- | --- |
| Player and crown | Which player created or joined which world, the crown they chose, when they claimed or released it, and the condition of the realm at handover. |
| Connection history | When the player connected, disconnected and reconnected, the source IP address observed on each connection, and whether the departure was deliberate, unexpected or caused by a service interruption when known. |
| Time played | Real time connected, time actively playing, time away, and game time governed by the human and by their AI. Also record when the world ran normally, slowed or paused. |
| Delegation history | When control changed, the authority and personality in effect, changes made by the owner, decisions taken on their behalf and the reasons given. |
| Results | Which ruler made a decision, the initial circumstances, the eventual outcome, who benefited and how many human and AI points were credited or deducted under the campaign's scoring rules. |

Count the first session governing the crown as a join. Record reservations and waiting room visits separately. Count one disconnect when the owner loses control through departure or confirmed connection loss, and one reconnect when that owner resumes control. Retries and extra tabs add no sessions or playtime. Separate deliberate departures from unexpected drops. An interruption affecting the whole service belongs in the reliability report.

Show connected time and active time separately. Count a player reviewing the map, planning or negotiating as active. Exclude idle periods from active time and publish the inactivity rule. A paused world contributes no simulated governing time. Time online and connection quality carry no points.

**Address privacy.** Treat the source IP as connection history for authorised operators. One household can share an address and one player can use several. Use the player's account for identity and scoring. Keep raw addresses out of the public profile, ordinary gameplay reports and leaderboards. Tell players what is collected and why, restrict and audit access, and set a short retention period before launch. Long-term statistics can survive removal of the address. See [OWASP's logging guidance](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html).

### 4.2 Three scores for every player (Q4)

Show **Human**, **AI** and **Combined** together for each crown held and across the player's history. The combined score is the sum of the two separate scores, including any deductions. Independent AI activity before a player joins earns them nothing.

Award points for outcomes such as relieving a shortage, meeting a delivery promise or sustaining improvements in living conditions. Reward progress relative to the starting situation. Keep total points alongside results per game year so long ownership and large starting kingdoms are visible when comparing players.

**Proposed attribution rule.** Follow the decision that produced the result, even if it takes effect after a disconnect. Automatic completion of a human order keeps the credit human. If the AI makes a material decision of its own, split the available points by the published milestones. Late delivery, refunds or a reversed result adjust the same award. Reconnecting, repeating an order or exchanging goods back and forth cannot create extra awards for the same achievement.

**Illustrative scorecard for Bramholt.** Its ruler joins, plays for 40 minutes, loses connection for 20 minutes, then returns for another 20 active minutes. During the absence, the AI renegotiates a blocked shipment. The goods arrive later under the revised terms.

| Result for this crown | Human | AI | Combined |
| --- | ---: | ---: | ---: |
| The ruler negotiated a viable agreement | 4 | 0 | 4 |
| The AI saved the delivery after the closure | 0 | 6 | 6 |
| Total once delivery is confirmed | **4** | **6** | **10** |

The same report shows **60 minutes played, 20 minutes away, one disconnect and one reconnect**. Had the original shipment arrived without an AI decision, the ruler would receive all 10 points. The weights are examples for playtesting. Players should be able to open any award and see how it was earned.

### 4.3 General statistics

- **Player.** Worlds joined, crowns governed, active and connected time, absences, disconnects and reconnects, trade value, promises kept, changes in living conditions and the three scores.
- **World.** Available crowns, human owners, humans online now and at peak, AI representatives, time spent paused or slowed, trade between humans and the share of newcomers who find a human partner.
- **Operator.** Connection interruptions, failed returns, conflicting claims, disputed outcomes and the health of each world. Keep personal connection records restricted.

## 5. High-level architecture

**Run each world on a shared game server independent of its creator.** The creator can leave without ending the campaign. A player can join from a different device without bringing a save. Each device presents the map, lets its owner explore choices and sends decisions. The server checks who has authority, applies the rules and publishes confirmed outcomes. Offline single-player retains its own local world.

| Responsibility | Role in multiplayer |
| --- | --- |
| World directory and player identity | Publish start times and availability. Let people claim an available crown and recover their own seat on another device. |
| World government and time | Start each campaign once at the chosen time. Resolve who may act for each crown, respect each owner's AI settings and apply the creator's clock policy. |
| Simulation and diplomacy | Advance one economy, resolve orders and commitments under shared rules, and give both sides the same record of an exchange. |
| Views and forecasts | Share public geography and market activity, with private correspondence, instructions and plans visible only to the entitled ruler. Explore alternatives without exposing another player's pending orders. |
| History and recovery | Preserve the calendar, owners, obligations, results and scores. After an interruption, resume from the last confirmed state. Rejoining must never repeat a payment or award. |

Keep tightly connected crowns in the same world. A border decision can affect traders from two other kingdoms. Dividing one map into independent economies would make that event difficult to explain consistently. Grow beyond 118 rulers by running additional independent worlds, each with its own history, crown choices and pace.

The most expensive moments may be the ones when nobody is issuing orders. Returning players want a fresh map and history. Others may be comparing several forecasts at once. Prioritise live decisions and the world clock, serve each player only the information their view needs and let forecasts wait during peaks. Measure these costs separately before estimating hosting capacity.

Three rules matter most when people act at the same time.

1. **One final decision.** Resolve a contested crown or contract once and show the result to everyone involved. Recheck who controls the crown before accepting an action, including one started just before a reconnect.
2. **One calendar.** Publish when orders take effect. For contested land, honour arrival time in the game and use a disclosed tie rule for simultaneous arrivals. A faster connection should confer no advantage in the race.
3. **One version of events.** Every accepted order must be recoverable. If the world cannot establish which decisions are final, pause it and preserve the last agreed history before resuming.

## 6. Delivery proposal and tests

The [staged implementation plan](../../docs/tiny-world/multiplayer-implementation.md) tracks eleven playable builds and how to try each one. The four trials below assess the results at increasing scale.

Start with the smallest experience that proves the value of another human ruler. Two strangers should be able to meet through a shortage, make an agreement, leave at different times and return to the same outcome.

Check both entry paths in the first trial.

- **Single-player.** With the multiplayer service offline, start a game and reopen an existing local save. Verify pause, speed and saving. Switch between modes and check that each world retains its own progress.
- **Multiplayer.** Try immediate and scheduled starts. Compare the same start from two time zones, reserve a crown and leave before launch. Verify no early progress and a single start with the creator absent, both with another owner present and with nobody present under each clock policy.
- **Reconnection.** Interrupt a deal before and after acceptance. Try a brief interruption, repeated failed attempts, a return to a full world and a device switch. Verify one ruler at a time, the correct AI decisions and scores, and exactly one disconnect and return per confirmed absence.

| Trial | What to demonstrate | Evidence needed to move on |
| --- | --- | --- |
| 1. Two human rulers | Create a world, join it in progress, claim distinct crowns and complete a human-initiated deal. Contest the same crown and reconnect during acceptance. | No duplicate ownership, payments or points. Both parties agree on the terms and result. The original offline game still works. |
| 2. Small public world | Invite 8–12 testers while keeping all free crowns selectable. Try all three AI authority choices, contrasting personalities, a third-party border closure and both clock policies in separate worlds. | Players can explain the AI's choices, change them and reconcile their three scores. No crown becomes available through a disconnect. |
| 3. Busy world | Test 32, 64 and 118 simultaneous rulers, including bursts of orders and forecasts. Disconnect all but one, then the last one. Reconnect them together and recover after a service interruption. | No missing or repeated decisions, no private information crossing crowns and no clock drift. Confirm behaviour with real people as well as simulated players. |
| 4. Multiple worlds | Fill one world, start another and let a person hold one crown in each. Test release and succession, inactive owners and abuse reporting. | Worlds remain independent. A player's history separates the two reigns and totals reconcile. |

For the 118-player trial, aim to acknowledge at least 95% of ordinary decisions within two seconds and restore a returning player's view within ten seconds under normal conditions. Measure recovery during a mass reconnect separately. These are proposed acceptance targets. The local simulation tests cannot establish them.

**Recommendation for the first release.** Start with the established-world pilot. Before public competition, test whether late arrivals get meaningful choices, whether people trust the AI after an absence and whether repeated trading between cooperating accounts can inflate scores. Keep the empty-world race for a later test of land claims and early contact. Until a policy for abandonment is agreed, only voluntary release reopens a claimed seat.
