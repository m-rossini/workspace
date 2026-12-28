# Tiny World knowledge base

[Tiny World](https://github.com/ptengelmann/tiny-world) is a strategy game in which you govern one of 118 medieval kingdoms. A decision about a single road can change where merchants trade, which towns attract workers and who can afford food. The game lets you follow those consequences from the realm down to a street.

The [Tiny World ontology](ontology.md) explains how kingdoms, settlements, markets and decisions relate to one another.

## Objectives

- **Build a prosperous realm.** Balance expansion and trade with the ability to feed, house and employ people.
- **Keep a growing kingdom governable.** Delegate local decisions to dukes and intervene when the consequences reach beyond one duchy.
- **Make choices understandable.** Let the player investigate a problem, weigh the cost of acting and return later to see who gained and who lost.

## High-level design

The world develops even without the player's intervention. People move in search of work, merchants seek buyers and rival rulers pursue their own interests. The player uses the map to trace a problem to its source and decide where to act.

- **Full world.** Take charge of an established kingdom or start with eleven people in a valley among established neighbours.
- **Race for an empty world.** Every crown begins with fifty people, equal stores and the same amount of silver. Crowns compete to settle free land and can buy counties from one another.

### A decision about cloth

1. **Investigate.** Cloth is scarce in a town. Follow the supply chain from weavers to spinners. If the weavers lack yarn, more looms will do little.
2. **Compare.** Consider training spinners or buying yarn abroad. Training takes time. Imports depend on a trading partner and an open route. Compare each forecast with leaving things alone.
3. **Act and review.** Give an order, then revisit the market. Did cloth become easier to obtain, even if its price barely changed? How much did the crown spend?

Closing a border can interrupt the supply of yarn. A decision between two crowns can reach all the way to a weaver's workshop.

## High-level architecture

Tiny World runs locally and supports offline play. One simulation determines what happens across the world. It models the economy through groups of people who share a trade and a county. This lets a street scene reflect the same shortages that appear in the kingdom's accounts.

| Question | Responsibility |
| --- | --- |
| What is happening now? | **The world simulation** connects settlement growth, migration, production, trade and relations between crowns. It resolves orders from the player, dukes and other rulers under the same rules. |
| Where can I intervene? | **The map and street views** show the same world at different scales. They connect a person's circumstances to local conditions and let the player direct an order to the affected area. |
| What might change? | **Forecasts and advice** use the same rules to compare possible futures without altering the live world. They can cover a smaller area, so distant events may change the outcome. |
| What actually changed? | **History** records events and compares outcomes with earlier conditions and available forecasts. These comparisons show what changed, even when several causes overlap. **Saved games** let the same world continue from that point. |

## Current scope

This describes the kingdom game through the first two parts of Brick 12. The earlier village game is a separate prototype. The [Tiny World roadmap](https://github.com/ptengelmann/tiny-world/blob/main/roadmap.html) also describes future ambitions, including private land ownership within a realm, dynastic politics and warfare.

## Multiplayer design

The [accepted design for starting Tiny World](multiplayer.md#starting-tiny-world) keeps the existing offline game alongside shared worlds for up to 118 human rulers. Players can see start times and reserve crowns before a scheduled launch. The [multiplayer proposal](multiplayer.md) also covers open joining, [reconnecting to a crown](multiplayer.md#connecting-and-reconnecting) and AI control during absences.
