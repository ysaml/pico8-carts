# Game Scenarios & Systems Design
*Farming / Crafting / Fish Feeding Game*

---

## Fish Health States

Fish don't instantly die — they degrade through states. This gives the player time to react and avoids frustrating sudden loss.

```
HAPPY → HUNGRY → VERY HUNGRY → STARVING → DEAD
```

| State        | Visual Cue              | Timer to Next State | Player Impact              |
|--------------|-------------------------|----------------------|----------------------------|
| Happy        | Bright, swimming freely | —                    | Produces bonus drops       |
| Hungry       | Slower movement         | 2 in-game days       | No drops                   |
| Very Hungry  | Pulsing / dim color     | 1 in-game day        | Loses 1 evolution level    |
| Starving     | Barely moving           | Half a day           | Urgent warning sound/flash |
| Dead         | Floating / gone         | —                    | See death scenarios below  |

---

## Does the Fish Die?

**Yes, but it shouldn't be common.** Death is the consequence of sustained neglect, not a single missed feeding. The degradation window is generous enough that a player who checks in once a day will never lose a fish.

---

## Death Scenarios

### Scenario A — No Game Over (Recommended)
Fish death is a **setback**, not an ending.

- Dead fish is removed from the tank
- Player loses its evolution progress
- Player loses access to whatever that fish was unlocking (recipes, rare drops)
- Player can buy/find a new baby fish and start that line again
- Game continues — other fish are unaffected

**Why:** Keeps momentum. Losing one fish hurts enough to care without destroying a long session. Better fit for a cozy tone.

---

### Scenario B — Soft Game Over
If **all** fish die at the same time, the game enters a recovery state.

- Screen goes quiet, tank is empty
- Player is given 1 "rescue egg" to start over with a basic fish
- All crops survive, crafting bench survives
- Fish evolution progress is wiped
- No hard reset — more like a brutal setback

**Why:** Adds real stakes without being cruel. Total wipeout should feel rare and recoverable.

---

### Scenario C — Hard Game Over (Not Recommended)
Any fish death = game over, return to title.

**Why to avoid:** Too punishing for a cozy farming loop. Could work if you pivot the tone to survival/stress, but clashes with the crafting exploration feel you described.

---

## Fish Evolution — What's at Stake

Evolution is the main progression carrot. Losing it on death is what makes death matter.

```
Baby Fish → Juvenile → Adult → Rare Form → Legendary Form
```

- Each stage unlocks: new recipe, new crop seed, or new crafting material
- Evolution requires consistent feeding of the *right* food (fish cravings)
- Regression (from neglect) drops fish back one stage — a warning before death
- Legendary form fish produce unique passive drops daily

---

## Other Lose / Struggle Conditions

### Crop Wilt
- Crops left unwatered for 2+ days wilt and die
- No recovery — replant required
- Not game over, just a resource setback

### Recipe Failure
- Crafting with wrong/low quality ingredients produces a **grey food**
- Grey food feeds the fish but gives no evolution progress
- Pushes players to learn recipes properly without hard blocking them

### Seasonal Shortage
- Some crops only grow in specific seasons
- Off-season = can't craft certain foods = fish cravings go unmet
- Player needs to stockpile ahead of time — creates planning pressure

---

## Recommended Scenario Combination

| Event              | Consequence                          | Game Over? |
|--------------------|--------------------------------------|------------|
| One fish dies      | Lost evolution progress, slot empty  | No         |
| All fish die       | Rescue egg given, progression wiped  | Soft reset |
| Crops wilt         | Replant needed, time lost            | No         |
| Fish regresses     | Loses one evolution stage            | No         |
| Bad recipe crafted | Grey food, no evo progress           | No         |

---

## Open Design Questions to Decide

- [ ] Max number of fish the player can own at once?
- [ ] Can the player pause fish hunger (e.g. a "feeding trough" auto-feeder late game)?
- [ ] Is there a way to revive a dead fish (rare item) or is death always permanent?
- [ ] Do different fish species have different hunger timers?
- [ ] Does the legendary fish form have any death protection?
