# Tiny World multiplayer implementation plan

**Multiplayer 0.7 · Stage 7 of 11 is merged.** Open `http://127.0.0.1:4182/game/` in two windows. Try Calder and Bramholt. Every multiplayer stage uses the same hub port, 4182. The separate solo site stays on 4180. The [design decisions](../../kb/tiny-world/multiplayer.md) stay in the Tiny World KB.

## Progress

| Stage | What you can demonstrate | Tested build | Review status |
| --- | --- | --- | --- |
| [1](#1-two-rulers-one-world) | Send silver between two human rulers and keep playing solo offline | [0.1 · 78ebaad](#01-test-results) | Merged |
| [2](#2-create-join-and-return) | Create a world, compete for a crown and come back after a restart | [0.2 · 903d924](#02-test-results) | Merged |
| [3](#3-schedule-a-start) | Reserve a crown and watch a world start without its creator | [0.3 · 5ed1bef](#03-test-results) | Merged |
| [4](#4-disconnect-and-reconnect) | Recover the same crown and verify who governed each month | [0.4 · 9d8acda](#04-test-results) | Merged |
| [5](#5-govern-your-own-kingdom) | Govern two kingdoms independently and see the effects across a border | [0.5 · af55074](#05-test-results) | Merged |
| [6](#6-negotiate-a-shipment) | Ask another human for supplies and settle a deal | [0.6 · 781d2e4](#06-test-results) | Merged |
| [7](#7-choose-your-ai) | Compare how two AI personalities handle the same shortage | [0.7 · eccda52](#07-test-results) | Merged |
| [8](#8-reconcile-the-score) | Audit playtime, connections and human, AI and combined scores | Pending | — |
| [9](#9-play-over-the-internet) | Play from different networks, then run a small public pilot | Pending | — |
| [10](#10-fill-a-world) | Fill all 118 seats, recover after a mass reconnect and run a second world | Pending | — |
| [11](#11-play-against-a-learning-ruler) | Challenge a reinforcement-learning player and compare it with the existing AI | Pending | Design discussion |

Replace **Pending** with a tested build reference and its evidence only once the walkthrough passes. Record your verdict separately as **Accepted** or **Needs work**, with the failing step. Approval of the design is separate from acceptance of a running build.

## Single-player baseline

The baseline is [Tiny World at 0f22ebd](https://github.com/ptengelmann/tiny-world/tree/0f22ebd673b33f59c495d79bde0a78ce87306a8e). In 0.1, open `game/index.html` in Chrome and choose **Single-player**. **Start a nation from nothing** opens the **Nations** tab with 118 starting valleys. Pick a nation and check its name, flag and valley. **Join a world already under way** opens the ranked list of 118 established crowns.

To repeat the current kingdom checks from the Tiny World repository with Node.js and a shell, use a temporary save.

```sh
sample=$(mktemp -d) &&
node game/test/start.js "$sample/opening.world" 0 &&
node game/test/same.js "$sample/opening.world" 3 &&
node game/test/border.js "$sample/opening.world" &&
node game/test/start.js "$sample/month1.world" 1 &&
node game/test/word.js "$sample/month1.world"
```

Check the printed result as well as the exit status. Save continuity should say `the same after 3 months`. The border check should end with `all well bad numbers false`. The diplomacy check covers promises, refunds, gifts and reopening a border.

**Baseline finding.** These checks passed with the saves above. Running `node game/test/word.js "$sample/opening.world"` instead produced `WRONG and in time they open it again after -1 months`. The AI did not reopen the border within 45 months. With the one-month save it reopened after 43 months. Keep both cases visible and investigate the timing separately from tests of a human choosing to reopen a border.

## How you will run each delivery

**Versioning.** Each stage gets its own multiplayer version, from `0.1` through `0.11` for the eleven planned stages. Check the launch screen, server log or browser console for the version at startup. The demo runs separately from the existing `make up` site.

```sh
make demo STAGE=7
```

1. Run it in the delivered Tiny World checkout with Make and Docker Compose or Podman Compose. The stage number selects the exercise. The recorded revision identifies the build. Use `make demo STAGE=1` to repeat the first exercise on the same port.
2. Open the printed URL in one window per player. From Stage 2, create a different local test account in each window. Choose passwords you do not use elsewhere.
3. The gift ledger shows confirmed transfers. In Stage 1, **New test world** replaces the temporary world after the other ruler leaves. The first player to take a seat hosts that account-free exercise. The creator can **Hold calendar** at any time. A guest can **Pause** once every ten real minutes. The creator or the ruler who paused can select **Run clock**. Only the creator sees **Advance one month** while the calendar is held.
4. Use `make demo-stop` to stop the demo. Starting it again preserves shared progress from Stage 2 onward. Keep demo accounts, forced interruptions and clock controls confined to local test worlds.

**Every build must still pass the previous walkthroughs.** Open the offline game in the same browser profile and at the same location as its earlier save. Resume it, pause, change speed, save and reopen. Check both solo openings in a separate test profile. A server outage must leave solo play usable. If a stage fails, record the failing action and keep the previous working build available.

## Where the work goes

| Area in Tiny World | Change |
| --- | --- |
| `game/src/main.js`, `found.js`, `link.js`, `worker.js` | Put the mode choice ahead of the existing start screen. Keep the browser simulation and saves for solo. Give multiplayer a connection to the shared world and reuse the map and crown list. |
| `game/core/` | Reuse the simulation, orders, court, trade and diplomacy rules. Separate who controls a crown from whose information is on screen. Today the special player value `w.me` affects AI decisions, trade and private records. Test those changes with the two players swapped. |
| `server/` | Run one authoritative simulation per world in Node.js. Accept decisions only from the current controller. Send each player their own view over WebSocket. Persist worlds, ownership and confirmed decisions in PostgreSQL from Stage 2. Store personal governors and their learning history in the server database, linked to their owners' accounts, in Stage 7. |
| `compose.yaml`, `nginx.conf`, `make/` and tests | Extend the existing launcher and web entry point. Package the game, server, storage and repeatable trials together. Keep the downloadable solo game independent. |

## Playable stages

### 1. Two rulers, one world

**Build.** Deliver the mode choice and one live, established world. Give A and B different crowns with enough silver for the trial. Let the AI run the other 116. Start with the map, clock, exact treasury balances and the existing gift action. Hide unsupported multiplayer orders. This first trial can start fresh after a server restart.

**Try it.** Pan or zoom the opening map. Choose **Multiplayer** in both windows. Claim **Harrowmere** as A and **Bramholt** as B. Check that your map stays in place. Keep the clock held. Send 100 silver from A to B, then 40 back. Advance one month. Open the calendar and check that April is highlighted and both gifts still say March. Open the offline game separately.

**Pass when** A is down 60 and B is up 60 before the month advances, both see exactly two transfers and then the same new month, and the offline save still opens. Neither player can spend from the other's treasury.

#### 0.1 test results

Tiny World branch `feat/multiplayer-01`, commit `78ebaad`. Both startup logs reported **Tiny World Multiplayer 0.1**. Two browser windows showed balances of 1,000 each, then 900 and 1,100, then 940 and 1,060. The players advanced together from March to April of Year 9, ran the calendar to May and held it. A separate check reached January of Year 10 and preserved the March gift dates.

Selecting a multiplayer crown kept the opening map and the player's zoom. Both solo starts listed 118 nations. Selecting Bramholt and Harrowmere updated the starting valley. The new-nation chooser opened on the world from the first frame. The solo test founded Hafsia at Tangdan, changed speed, paused, saved and resumed the new game.

`make demo-test` passed both container tests, including duplicate orders, invalid amounts, contested seats and attempts to spend from the other treasury. The game build, kingdom baseline checks above and root `npm test` passed.

**Limits of 0.1.** The two local test seats become available on disconnect. Stopping the server discards the world. Accounts, permanent claims, AI handover, online hosting and server database storage are later stages.

### 2. Create, join and return

**Build.** Add persistent test identities, **Create a world**, **Join a world** and **My worlds**. Support **Start now**, one crown per account per world and late entry into any free crown. Save confirmed progress. Give absent owners default AI cover and pause when empty until Stage 3 adds the second policy.

**Try it.** A chooses **Create a world**, names it, takes Bramholt and clicks **Start now**. In April, choose **Hold calendar**. B and C open the same world under **Join a world**. B selects Harrowmere. C should see **Held** and be unable to select it. Let the 60 seconds expire and check that Harrowmere becomes free. B selects Harrowmere again and clicks **Join world**. C should now see **Taken**. C joins as Cordava. A sends 100 silver to Harrowmere and chooses **Leave world**. Check Bramholt's status from B or C. Close all windows, run `make demo-stop` and then `make demo STAGE=2`. Sign in as A and choose **My worlds → Resume**.

**Pass when** exactly one claimant gets the disputed crown, 115 remain free after three claims, A's crown stays reserved, and the date, owners and gift survive the restart. B and C inherit the running world at its current date.

#### 0.2 test results

Tiny World branch `feat/multiplayer-02`, commit `f6a083d`. Three browser windows joined the same world. Both late arrivals saw April of Year 9. Only one claimed Harrowmere. The other took Cordava, leaving 115 free crowns. When Bramholt's owner left, the other players saw **AI governing**.

After the game and database containers were recreated, the owner signed in and resumed Bramholt. The calendar still showed April of Year 9. All three owners, the 100-silver gift and the balance of 246,742,188.49 silver matched the previous session.

All four `make demo-test` tests passed, including the Stage 1 exchange, AI takeover, simultaneous claims, automatic pause and recovery without a duplicate transfer. The game build and `npm test` passed. Both solo openings listed 118 nations. A new solo game in Harrowmere changed speed, paused, saved and reopened in March of Year 1.

**Gift timing fix in `e8c13fe`.** In the three-player trial, Falkenau sent 100 silver to Almeria while March turned to April. The sender saw a dated receipt below **Send gift**. The treasury dropped by exactly 100 and Almeria saw one transfer. The receipt stayed visible after another player sent a gift. Replaying the same request in the automated test made no second payment.

**Crown selection in `903d924`.** The browser showed progress during world preparation, saving and map loading. A second player could not take Falkenau while it was held. After 60 seconds the hold expired, the second player joined as Falkenau and the first joined as Almeria. Three players were online with 115 free crowns. Switching crowns, leaving the picker or disconnecting released an unconfirmed choice early.

**Limits of 0.2.** This local demo starts worlds immediately and pauses them when empty. To reconnect, reload, sign in and resume. Scheduled starts and the slow clock follow in Stage 3. Automatic reconnection follows in Stage 4. This trial used three players. Stage 10 tests all 118 seats.

### 3. Schedule a start

**Build.** Add the public schedule, local date, time zone, countdown, owner and free-crown counts, advance reservations and both empty-world policies. A scheduled world has no orders, points or playtime before launch.

**Try it.** A chooses **Create a world → Schedule for later**. Set the start two minutes ahead in local time or UTC. Select a crown and click **Schedule world**. B checks the displayed time in a second time zone, selects another crown and clicks **Reserve crown** within 60 seconds. B leaves and returns through **My worlds**. A leaves before launch. Repeat with nobody present, once with **Pause** and once with **Slow down**. Observe from the directory for one minute. The trial runs one month every 15 seconds at normal speed and every 60 seconds at slow speed.

**Pass when** the reservation survives, both viewers see the same instant, and the world starts once on time without A. In the first minute the world advances four months with B present, zero when empty on **Pause** and one when empty on **Slow**. The first ruler to enter restores normal speed without a jump in the calendar.

#### 0.3 test results

**Map and sound in `5ed1bef`.** Choosing a nation highlights its territory and marks its capital with a shield, gold nameplate and dot. The placement check covered all 118 nations. The solo picker also showed the selected name in gold. In the browser trial, a short horn sounded once when Ravnheim’s scheduled world opened. Resuming the same world was silent.

Tiny World branch `feat/multiplayer-03`, commit `ec4b3f6`. Two browser windows showed the same launch on 29 December 2026 at 19:20 in London and 14:20 in New York. The guest reserved Almeria, left and resumed before launch. Orders stayed closed until the scheduled time. The creator left all three worlds before they started.

| Rulers at launch | Empty-world policy | Result after the first four normal clock intervals |
| --- | --- | --- |
| One guest | Pause | March to July of Year 9 |
| Nobody | Pause | Still March |
| Nobody | Slow down | March to April. Rejoining restored normal speed with 10 seconds left in April. |

**Timing limit.** The server begins resolving months on the clock boundary. The new date appears after the simulation and database save finish. In an isolated run the fourth month was due at 60 seconds and appeared at 63.1 seconds. With two worlds resolving together and a test suite running, it appeared at 76.9 seconds. The current build does not guarantee four visible updates within one minute.

All five container tests passed. They covered a restart before launch, a start 35 days ahead, rejection of early orders and preserving part of a month through changes of speed. An upgrade from 0.2 preserved the two test owners, April date, 100-silver gift and treasury balance. The SSH deployment checks and database transfer and recovery tests passed.

### 4. Disconnect and reconnect

**Build.** Add automatic retries, an explicit control indicator, AI handover, a return briefing and confirmed device transfer. Record joins, departures, recoveries and control changes now so later statistics have a history.

**Try it.** Create the world as A, join as B and have A choose **Hold calendar** to isolate the gift from monthly income. Open **Connection testing · Demo** in A’s window.

1. Select **Disconnect on next order** and send 100 silver to B. The server saves the payment before cutting the connection. Wait for B to see **AI governing** beside A’s crown. Select **Restore connection** in A’s window. Check the receipt, ledger and both treasuries.
2. Try **Disconnect for 5s**. The server allows 10 seconds after detecting a drop. A should recover the same session.
3. Choose **Run clock** and **Disconnect for 60s**. B keeps playing. A returns to a briefing with the AI takeover time, number of months governed and the time control returned. Check **You have control**. Open **Crown history** and look for **AI governed this month**, then **AI handed control back** and **You resumed control**. After the next month ends, check **You governed this month**. The newest entry appears first.
4. Sign in as A in a third window. Select **My worlds → Resume**. Cancel once, then confirm **Take control here**. Only the new window should accept orders for A.
5. Click **Disconnect now** in both active windows. After the grace period the world pauses or slows. Use **Restore connection** to resume. After a server restart or more than 15 minutes away following handover, sign in again and resume the same crown.

**Pass when** there is one payment, one confirmed absence and one return for the long interruption. A brief recovery adds no absence. Only one device can issue orders. B keeps playing throughout A's absence. When both leave, the selected clock policy applies.

#### 0.4 test results

**Crown history in `9d8acda` (Q13 A).** In a separate two-player trial, Bramholt’s return briefing and PostgreSQL both counted 11 months under AI control. No new orders or requests were issued during those months. The next completed month showed human control. Bramholt then sent 100 silver and Harrowmere saw the payment. With both rulers away under **Pause**, the briefing correctly recorded a handover with no intervening month. In the browser, **Older** reached the original join and **Latest** returned to the current month.

All six container tests passed with the extended history checks. These cover actual AI orders, grace-period control, history privacy and pagination, both empty-world clock policies, a device transfer and a service interruption. The server distinguishes a restart from a player disconnect. The browser reports failed network retries when it can reach the server again. The upgrade preserved earlier events. Historical months before this build have no per-month controller record.

Tiny World branch `feat/multiplayer-04`, commit `db2c9ce`. In the two-window trial, Bramholt sent 100 silver to Harrowmere. The connection dropped before the receipt arrived. Harrowmere saw a single payment and AI control. On return, Bramholt’s treasury had fallen from 476,522,062.40 to 476,521,962.40. The five-second drop kept the same session. The 60-second drop triggered AI control and an automatic return briefing. A third window confirmed the transfer and the previous window showed a read-only snapshot.

All six container tests passed, including rejection of a repeated gift reference, restart recovery, the two empty-world policies and rejection of the previous device’s credentials. The solo tests, browser build, database transfer and recovery tests and simulated SSH deployment checks passed. The local upgrade retained the three accounts, four worlds, ten claimed crowns and four gifts.

**Test conditions.** The browser trial limited map rendering after entry to reduce load on the software renderer. A separate socket closure without the demo controls triggered automatic recovery. A physical network outage and a transfer across separate machines remain untested.

### 5. Govern your own kingdom

**Build.** Extend shared play to the existing economy, crown accounts, domestic orders, dukes, trade controls and forecasts. Apply the same rules to both players. The current game gives the solo ruler special treatment when merchants decide what to sell abroad. Check how that affects supply when several crowns use the rule together.

**Try it.** Create as Bramholt, hold the calendar and join as Harrowmere. In Bramholt's **Orders**, preview training 100 weavers in the capital. Confirm and advance a month. In **Trade**, compare exports against the other side's imports. Harrowmere closes the border for one month and reopens it for the next. Swap the two players in a fresh copy and repeat. Try a new tax in **Orders** and change a duke's instructions in **Dukes**.

**Pass when** previewing spends nothing, only A pays for A's order, and B cannot see A's draft or private accounts. Both see trade stop and resume on the prepared route. Changing which player created the world confers no trade advantage.

#### 0.5 test results
Stage 5 was accepted after review. Optional order previews are tracked separately in [Tiny World #27](https://github.com/ptengelmann/tiny-world/issues/27). Stage 6 adds shipment negotiation.

Tiny World `feat/multiplayer-05`, revision `af55074`. The multiplayer server runs the single-player kingdom simulation. The server prepares a private forecast on a copy using the same local forecast rules. The wider market and other rulers can change the result.

In the browser trial, Bramholt's training preview left the treasury at 223,142,534.78 silver. Training 100 weavers cost an estimated 715 over twelve months. After confirmation and the first month, the order showed 9.17 spent. Harrowmere saw neither the draft nor the training order.

| Month, Year 9 | Border | Bramholt exported | Harrowmere exported |
| --- | --- | ---: | ---: |
| April | Open | 50,803.81 | 96,123.44 |
| May | Closed by Harrowmere | 0 | 0 |
| June | Reopened | 73,187.81 | 258,683.09 |

Each side's imports matched the other side's exports in silver. The automated trial reversed the creator and joining player and recovered identical crossing values and grain stocks. It also rejected a foreign county, a foreign duchy, a copied confirmation and a stale forecast.

The browser trial changed a duke's instructions and a tax rate. After restarting the isolated server, Bramholt resumed in June with the duke's instructions and three months of training payments intact. Cancelling the order worked. Both solo opening choices remained available, including the 118-nation list.

All seven container tests, the older village suite, the browser build and simulated SSH deployment checks passed. The solo kingdom save matched after three months. Border checks reported no bad numbers. The diplomacy test with the one-month save reopened the crossing after 43 months.

The software renderer missed a heartbeat during initial testing. The two-window exercise paused rendering in the test browser to isolate the interface and game server. It did not measure sustained graphics performance or capacity with a full world.

### 6. Negotiate a shipment

**Build.** Let humans initiate, counter, accept and decline supply requests. Reuse the existing movement, payment, trust and refund rules. Prepare a shortage, two suppliers and a route with no alternative crossing for the blocked case.

**Try it.** Start a new world as Calder, choose **Hold calendar** and join as Bramholt and Hellsworth from two other accounts. Open **Shipments** in each window.

1. In Calder, choose **Request supplies**. The capital needs about 22,581 more grain. Ask both suppliers for 1,000 grain at 2 silver each.
2. In Bramholt, choose **Counteroffer** and send 800 grain at 2.50 silver each. Hellsworth still sees only the original terms.
3. In Calder, arm **Disconnect on next order** under **Connection testing · Demo** and choose **Accept counter**. Hellsworth sees **Another supplier won**. Choose **Restore connection** in Calder and compare the two parties’ receipts.
4. In Calder, advance one month at a time until delivery. Check **Shipments** and **Crown history**.
5. Repeat in a fresh world. Before the first advance, have Bramholt select Calder under **Trade**, choose **Preview closure** and confirm. Advance through September to October of Year 9. The closure between the two crowns blocks this promise even if merchants can use another route.

**Pass when** only B wins, both sides agree on quantity and price, and the advance and final payment add up to the agreed amount for the delivered goods. The blocked case reports the shortfall and correct refund once. Nobody needs to wait for a random AI decision.

**Check the clock (Q17–Q19).** Have Calder run the clock and Bramholt pause it. Scroll down in each window. The banner should still show the player name and Bramholt, with **(you)** only in Bramholt’s window. Hellsworth cannot take over the pause, resume it or advance time. Have Bramholt resume and check that Bramholt sees a countdown. Hellsworth can still pause. Calder can always resume, can pause without a cooldown and can advance a held calendar for everyone.

**Check delegation.** Open **Dukes**, select a duchy and read the description under each of the [six instructions](../../kb/tiny-world/ontology.md#how-does-a-crown-direct-its-dukes). Pick a different priority. The **Current aim** should change only after **Preview instruction → Confirm order**.

#### 0.6 test results

**Clock and duke checks.** Three windows showed the correct player and crown while scrolled down, including on a phone-sized screen. The creator advanced one month during a guest's pause and the same guest remained visible. In a two-world trial, pausing while the other world advanced took 4.24 seconds before the fix. On the final local build it took 146 milliseconds to pause and 12 milliseconds to resume. A pause requested during the same world's automatic month change took effect when that month finished.

The database test verified that the pause and the individual cooldown survive a restart. The guest could pause at ten minutes and was refused one millisecond before then. The calendar remained held after twenty minutes without a resume command.

Under controlled conditions, Calder and Valdoro raised local levies, Bramholt bought cheap grain and Hellsworth released reserves when grain was expensive. The browser trial checked every description and confirmed **Raise soldiers** in Bramholt.

Tiny World `feat/multiplayer-06`, shipment revision `2de880b`. Both three-window trials used the shared kingdom simulation. After the interrupted acceptance, Calder and Bramholt saw the same agreement. The competing supplier could no longer accept it.

| Scenario | Delivered | Advance | Payment on delivery | Refund | Net paid | Buyer trust |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Open crossing | 800 | 600 | 1,400 | 0 | 2,000 | Increased |
| Closed before dispatch | 0 | 600 | 0 | 600 | 0 | Decreased |

All amounts are silver. In a separate trial, the border closed after 337.5 of 1,000 grain arrived. The buyer paid 675 silver net and received 397.50 back from the original 600.

All twelve multiplayer container tests passed, including clock permissions, concurrent worlds, duke instructions, partial delivery, restarts before movement and after settlement, an expired invitation and a gift funded by an advance. The final image also passed the three focused tests for reconnects, pauses and concurrent worlds. The village suite and three-month solo save comparison passed. The earlier shipment build passed the border, diplomacy, simulated SSH deployment and database transfer checks. The browser tests paused map drawing on the software renderer. They did not measure rendering performance or full-world capacity.

### 7. Choose your AI

**Choose a governor.** Open **Governor** while choosing your crown or during play. The example responds to your edits before you commit them. Start with a historical preset or name your own mix of aggressive, defensive, economic, ceding and negotiating tendencies. Changes during play take effect when the server confirms **Save governor**.

| Authority | What happens while you are away |
| --- | --- |
| Govern within instructions | Allow emergency supplies and offers due within six months, subject to estimated spending per decision and the reserve. Hold purchase counteroffers for the owner. |
| Full authority | Allow the usual independent court to act and accept counteroffers within the original purchase terms. |
| Essential care | Maintain emergency grain supplies and earlier agreements. Defer new deals and optional projects. |

1. Create a world as Calder and **Hold calendar** in the opening month. Join as Bramholt from a second account. Choose Alfred under **Govern within instructions**. Keep the default reserve and spending limit, with learning off.
2. In Calder's **Shipments**, request 10,000 grain at 2 silver each from Bramholt. Leave the world as Bramholt. In Calder, **Advance one month**. Return to Bramholt via **My worlds**. Read **Return briefing** and **Crown history**.
3. Repeat in a fresh opening with Roosevelt. As Calder, accept the smaller counteroffer. Resume Bramholt, choose **Essential care** and save. Send another request, leave as Bramholt and advance time as Calder. Check both the old agreement and the new request.
4. Save a custom personality with **Use personal learning** enabled. Select **Keep more**. Each correction adjusts the extra reserve by five percentage points of demand, within zero to 25. Sign back in from a fresh device after a server restart. The original crown keeps its settings. Only the [reserve preference](../../kb/tiny-world/multiplayer.md#what-your-governor-remembers-q5) carries to another campaign with learning enabled.

#### 0.7 test results

Tiny World `feat/multiplayer-07`, revision `eccda52`. Alfred protected Bramholt's reserve. Roosevelt countered with 4,937 grain at 1.90 silver each. Calder accepted. After the switch to Essential care, the earlier shipment arrived in full for 9,380.30 silver with no refund. The second request expired unanswered.

The PostgreSQL test restored the owner's settings after a restart, rejected an attempt to change another ruler's governor and carried a five-point correction into a fresh campaign with an empty shipment book. The two-window Chrome test checked the preview, the buyer's counteroffer, the owner's briefing and history, changes during play and feedback at phone width. The test paused map drawing to limit software rendering. Settlement was checked through the game connection and the recorded receipt. A separate regression test confirmed that a governor accepting a shipment and the resulting supply order appear as one decision.

### 8. Reconcile the score

**Build.** Show session history, active and connected time, AI control, and scores by player, crown and world. Link each award to its result and decision maker. Keep source addresses in restricted connection records with a defined retention period. Use the account for identity.

**Try it.** Run the prepared scoring example. A agrees a deal, disconnects once, and the AI saves the shipment. Reconnect and refresh the report twice. Compare A's report, the public standings and the local operator view. Leave and return to the same crown.

**Pass when** the example shows **4 human + 6 AI = 10 combined** before and after refresh. The first absence counts once. A later confirmed departure and return count separately. Waiting time earns nothing. The operator can trace the player, address, world and crown. Players cannot see addresses. The example weights are for testing.

### 9. Play over the internet

**Build.** Deliver the same build locally and at a test URL with real sign-in, private player views, recovery after a server outage and a visible connection status. Exclude the local demo controls and accounts from the hosted game. Show the connection data notice before sign-in. Run the two-account check before a pilot with 8–12 people.

**Try it.** Use a laptop on Wi-Fi and a phone on mobile data with different accounts. Join a scheduled world, exchange a request and resume the same crown from the other network. Repeat on the local build with a server restart immediately after a confirmed deal.

**Pass when** the two devices see the same terms, the creator can leave, and the deal survives recovery exactly once. Check that another player cannot read private letters or operate the demo controls. Record the separate pilot results, including failed joins, returns and disputed deals.

### 10. Fill a world

**Build.** Include a local load test with simulated rulers that join, place orders, request forecasts and reconnect through the same game interface. Provide a report for each load level, including the hardware used. Support multiple independent worlds and voluntary crown release.

**Try it.** Take one crown and select **32**, **64**, then **118** total connected rulers. At full occupancy the other 117 are simulated. Try joining as a newcomer, reconnect as the owner, disconnect everyone and bring them back together. Create a second world and claim the same named crown there. Release one seat in the first world for a successor.

**Pass when** a full world admits returning owners, a new claim requires a free seat, and each world retains its own clock, economy and history. The successor inherits obligations while the previous owner keeps their points. Reconcile orders, payments and scores after recovery. Stop at the highest level that passes and publish the measured limit.

**Proposed performance targets.** At each sustained load, acknowledge at least 95% of ordinary orders within two seconds and restore a normal returning player's view within ten seconds. Measure mass recovery separately. Report real human participation separately from simulated load. A test with 117 simulated players does not establish capacity for 118 people.

### 11. Play against a learning ruler

**Proposed build 0.11.** Introduce an independent [reinforcement-learning player](../../kb/tiny-world/multiplayer.md#independent-reinforcement-learning-player). Use the same simulation, information rights, order validation, costs and timing as human players. Keep the existing rules as a baseline and a fallback. Keep personal governors and their owners' preferences separate.

**First exercise.** Start with a grain request before winter. Offer all legal responses, including waiting when time permits. Let the existing ruler choose independently as a comparison. Simulate the next year with varied harvests, prices and border policies. Compare the share of food needs left unmet over the year against the same starting kingdom under the existing ruler. Track population loss and broken commitments so a ruler cannot improve its result by driving people away or abandoning deliveries. Separate training rewards from the human, AI and combined scores.

**How it learns.** Train in separate simulations. Reward the sequence of choices that led to a good outcome, including decisions made several months earlier. Begin with a small table of expected results by situation, personality and action. Vary risk tolerance and willingness to concede during training. Compare each profile against the same baseline and check whether their choices differ when several approaches are viable. Test on unseen campaigns before adding taxes, training and diplomacy. Later trials can use self-play against older versions and varied rivals. Store training results and released versions in the server database. A live competitive world keeps the version it started with.

**Proposed MCP interface.** Let an operator select a scenario, run a batch, inspect a decision, compare two strategies and replay a failure. A trainer calls the shared engine directly to reset a simulation, observe the crown's view, select an order and advance time. Each training run records the starting conditions, goal, personality, engine and strategy versions, and results. Give training tools access only to isolated simulations. Measure the cost of a simulated year before choosing a training volume.

**Try it.** Run both rulers from the same starting save and swap crowns. Inspect the reserve, offers, deliveries and welfare over the next twelve months. Repeat with an unexpected drought and a closed route. Restart the server and check the world still uses the same version. Compare a small importing kingdom with a large producer.

**Pass when** the report shows an improvement over the baseline across unseen scenarios without trading widespread hunger or broken promises for profit. Check that the player never uses another crown's private plans or future outcomes. Keep its score separate from that of any later human owner. Defer Q16 until the initial allocation of nations is designed.

## Delivery and review

Use one feature branch per stage in `ptengelmann/tiny-world`, starting with `feat/multiplayer-01`. Commit the playable change, tests and run instructions together. Keep this tracker in the workspace hub. Publish branches and merge through pull requests after approval.

For each build, record the revision, command or URL, a short walkthrough, checks run, results and known failures. Rebuild the kingdom game with `cd game && npm run build` after source changes. Run the kingdom checks above, the new stage checks and earlier scenarios. The root `npm test` covers the older village game. Run it separately. Keep the last working demo available while correcting a failed stage.
