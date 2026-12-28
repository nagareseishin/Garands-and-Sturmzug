NOTICE: Garands and Sturmzug was originally a small mod to balance out Americans and Germans by giving American troops standardized Garands and Volksgrenadiers a very high amount of STGs and G43s. It has become something else entirely. Redone shrapnel mechanics depending on the type of explosive, 600. SS Fallschirmjager and SS Gerbirgsjager units, full auto T20 and FG42s, bayonets for the Garand, a G41 rifle with a bayonet, pinned soldiers returning fire with animations... New grenades, more effective strafing runs... Increased experience effects on weapon handling, and Waffen-SS guys shoot your wounded and get a morale boost. Of the 4 mods I had codex work on this one is the gameplay overhaul one, Mud and Gore is a nasty immersive mod that really was supposed to get rid of all those cartoonish meat chunks on the game, and BuffGermanSide was a addon for GermanSide to make them 1:1 more like reality instead of German meat waves in classic mode, letting you get pretty far and not feel completely helpless, or having to turn on Training mode in the GermanSide campaign to survive. Mostly everything here in Garands and Sturmzug is toogleable.

# Garands and Sturmzug 1.0.1

Import GarandsandSturmzug.zip into QuarterMaster 3.2.0 or newer, enable it and start a fresh battle. It runs with the base game. If you use German Side or Buff German Side, load them first. Install the same mods and settings on both co-op clients.

## Changes in 1.0.1

- The bayonet M1 and both G41 versions use separate sight lines and scales for overhead and side sprites. The overhead barrel points down before the game rotates it. The side barrel points left. Adding the blade keeps the grip in place.
- The Kugelhandgranate uses an 8 × 9 pixel silhouette in flight. The Eihandgranate uses 6 × 8 and the Mk 3 uses 6 × 10. The game still scales these during flight. Loot icons stay full size. The Mk 2 and Stielhandgranate keep the game's pictures.
- The burst patch accepts comments and spacing changes inside the bonus block. The FG 42 and T20 settings and the Volksgrenadier weapon probabilities are unchanged.

## Issue and equipment

Set each feature independently in Mod Settings. New soldiers roll equipment when QuarterMaster reports their spawn. Existing saved troops keep their weapons. A weapon picked up or reissued to a soldier handled by this mod can also roll a variant.

- **Issue M1 Garands** replaces ordinary US Springfields. By default 2% keep the Springfield. Scoped rifles, snipers and identified French Resistance fighters keep their previous equipment.
- **Sturmzug Truppen** gives Volksgrenadiers 60% StG 44, 20% G43, 10% Kar98k, 5% MP40 and 5% MG42. The G41 roll comes afterward. With both defaults, that leaves 18% G43 and 2% G41 overall.
- **Walther G41** substitutes a ten-round semiautomatic G41(W) for 10% of new G43s. A bayonet is fitted by default. Garands have a separate 20% chance of a blade. Choose 0% for none or 100% for all.
- **Bayonet HTH bonus** adds 15 damage on a melee hit. Knife stacking starts on. With stacking off, the mod checks knife flags, equipment names and increases in melee damage since issue. An unlabelled melee upgrade can therefore count as a knife. Handling reduces hit chance by 4% of the original value and recoil by about 8%. Both effects can be disabled.
- **FG 42** and **T20** switch independently to automatic two or three round bursts. Each shot keeps its existing full-power rifle damage. The last burst stops at the ammunition remaining.
- **Pinned return fire** uses the game's firing function and consumes ammunition. Morale increases the chance to try and raises accuracy from 15% to 35% of the usual value, capped at 18 points. SS soldiers attempt more often, Volkssturm less often. **Exposure** adds eight points to an enemy's small-arms hit chance against a soldier who just fired, for 1.2 seconds.

## Grenades and shrapnel

**Mod Settings → Garands and Sturmzug → Shrapnel** switches the extra damage and fragment streaks on or off, even during a battle. Off keeps the usual explosion, including the game's built-in fragments. Grenade selection, throw limits and the Mk 3's stronger blast are separate settings.

The regular frag command uses **US squad frag** or **German squad frag** according to the soldier's actual army. These are mod settings. The underlying game still uses its regular frag command and ammunition counter. The German squad choice applies when playing Germany. Enemy Germans independently roll **German enemy egg grenades** for each eligible throw or frag drop. The default is 50%. Turn off **Eihandgranate 39** to stop new egg grenades or **Eihandgranate drops** to keep them out of normal enemy loot.

| Type | Throw | Extra fragment reach | Checks per exposed soldier | Damage per hit |
| --- | --- | ---: | ---: | ---: |
| German Stielhandgranate | Standard | 155 | 2 | 1–4 |
| German Eihandgranate 39 with defensive sleeve | Standard | 165 | 4 | 1–4 |
| US Mk 2, default | Standard | 165 | 4 | 1–4 |
| US Mk 3, offensive HE | Capped at 450 | 115 | 1 | 1–3 |
| Volkssturm Kugelhandgranate | Capped at 260 | 190 | 8 | 1–4 |
| Artillery, mortars and bombs | Per weapon | 330 | 6 | 6–14 |

All distances are game map units. Range caps shorten the flying grenade's destination. The original targeting cursor may still allow a longer throw. The Mk 3 increases the base grenade's blast damage from 50 to 65 and its radius from 75 to 90. Its built-in fragmentation is reduced. Other hand grenades keep the stock blast.

A Volkssturm recruit has a 5% chance to carry one short-range Kugelhandgranate from the First World War. Set that chance from Never to Always. It replaces the first frag, or gives the recruit one if he had none. The special grenades use distinct thrown and loot sprites. When the game drops a normal frag from a German casualty, the mod can substitute the carried grenade. A captured special grenade is used before ordinary grenades in that inventory. The mod never adds a second item for the same drop.

The extra fragment checks are independent and become less likely with distance. Multiple hits add up in one damage event. A clear line of sight is required. The strongest overlapping cover rating is multiplied by 2.5 and capped at 100%. A 20% rating halves the extra hit probability. At 40% cover the extra fragments are blocked entirely. Base blast damage is unchanged by this calculation. Both sides can take friendly fire.

Only the artillery tier can add hull damage. A successful side hit takes 1–2 health, a rear hit 1–4. Front hits do nothing. Extra fragments cannot take the last point of vehicle health.

## Checks and compatibility

The mod supplies original overhead and side rifle sprites inspired by [Nagare's G41 concept](https://steamcommunity.com/sharedfiles/filedetails/?id=2875207243). The preview is a widescreen reinterpretation of the provided photograph. The release asset is configured for [nagareseishin/Garands-and-Sturmzug](https://github.com/nagareseishin/Garands-and-Sturmzug).

Tests used LÖVE 11.5 with QuarterMaster's Lua runtimes and simulated game functions. Tests covered the five hand grenades, both routes for captured grenades, the shrapnel switch, cover, facing and repeated hits. The retail game and multiplayer were unavailable. In QuarterMaster's Patches tab, check that the accuracy and burst patches match once each. A useful live check is to set bayonets to 100% and Springfield retention to 0%, recruit US riflemen and compare their melee hits with and without a knife. Restore the defaults afterward. Keep the mod enabled for saves that still reference its custom weapons, grenades or loot.
