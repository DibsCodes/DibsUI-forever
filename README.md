# DibsUI

A World of Warcraft Forever addon that replaces the player, pet, target and target of target frames with a single winged layout: your health and your pet on the left, your target and its target on the right, and an orb in the middle for your power and casts.

![DibsUI showing pet health, player health, target health and power, the power orb and a cast in progress](screenshots/dibsui.png)

*Captured in the [UIForever](https://uiforever.com/) simulator at 2x scale and full combat opacity, with health, power, pet, target and cast values set by hand to show every field.*

## Features

**Player bar (left)**
- Health fills from the orb outwards, with current health on the right
- Missing health on the left, hidden at full health
- Class-colored name and yellow level above the bar
- An animated Zzz at the top left while you're resting
- While you're flagged for PvP, your faction's icon under the bar's outer corner, with the time left before the flag drops. It can be turned off in the settings

**Pet bar (far left)**
- Sits against the end of the player bar, and only shows when you have a pet. It can be turned off in the settings
- Name and yellow level above the bar
- Current and maximum health in the center, while your mouse is over the bar
- Happiness face at the bottom left for hunter pets, with Blizzard's tooltip

**Target bars (right)**
- Slide out from under the orb when you select a target, and back in when you clear it
- Health shown as `70% - 13k`, plus a smaller power bar with its amount
- Health bars and names are class colored for friendly players, and health bars are reaction colored for everyone else
- Friendly NPC names use reaction color, and other names are white
- Level at the top right, colored grey, green, yellow, orange or red by difficulty

**Target of target (far right)**
- Sits against the end of the target's health bar and slides out with it
- Name and difficulty-colored level above the bar, with the bar and name colored like the target's
- Can be turned off in the settings

**Heal and absorb prediction**
- On the player and target health bars, incoming heals carry on from the end of the health, in a darker shade of the bar's own color
- Absorb shields come after the heals, in blue
- Neither runs past the end of the bar. When one would, the bar's end glows instead
- Uses the client's own heal calculator, so it keeps working in combat when health is a secret value
- Can be turned off in the settings

**Orb (center)**
- Fills from the bottom with your power, with the amount in the middle
- Mana is a deep blue liquid that slowly swirls, and rage is thick, dark blood. Other power types are a liquid in their own color. The liquid can also be still, or a flat fill in the power's color
- A thin glowing line marks the top of the liquid
- Druids in bear or cat form see their mana percentage under the rage or energy, in smaller blue text. It can be turned off or changed on the Power Orb page
- Numbers are shortened: `999`, `1.2k`, `12k`, `1.2m`
- Every text on the bars and orb can be changed or turned off in the settings

**Combo points**
- A five-segment ring on the inner edge of the orb, filling clockwise from 12 o'clock
- The first two points are yellow, the next two orange, and the last red
- Shows for rogues, and for druids in cat form, with the points on your current target

**Mana spark**
- After a successful spell that costs mana, a gold spark circles the orb's inner edge once over five seconds, showing the five second rule
- While you cast a spell that costs mana, the part of the liquid it will spend is washed pale, with a line where your mana will be once the cast goes off
- Casting again restarts it, and potions, food, wands and free spells don't start it

**Low health glow**
- A faint red glow outlines the orb, your health bar and your pet's bar while your health is low, below 20% unless you change it
- Keeps working in combat, when addons can't read health themselves
- Can be turned off, and the threshold set from 5% to 50%, on the General page

**Cast ring**
- Fills clockwise around the orb while casting, and drains clockwise while channeling
- Light flows round the ring while it runs. It can be turned off for a plain ring
- When a cast is pushed back, the ring slides back smoothly instead of jumping
- Shows a round spell icon, the spell name and `current / total` time below the orb, or above it if you prefer
- The spell name and time have their own font, outline, size and color settings, and the icon can be turned off
- After an instant ability, runs in green for the global cooldown, with the ability's icon and name. It can be turned off
- Shades the end of a cast in red for your latency: once the fill reaches the red, the server has finished the cast and you can press your next spell. It can be turned off
- Runs in grey for your swing timer when you aren't casting: your main hand in melee, or your bow, gun, crossbow, thrown weapon or wand when shooting. It can be turned off

**Player buffs**
- Replace Blizzard's buff frame with two frames: long buffs and short buffs
- Long buffs last over 2 minutes or never expire, and short buffs are everything else
- Both are built on Blizzard's own aura container, so they keep updating in combat, when addons can't read buffs themselves
- DibsUI ships a list of every long aura in the game client, taken from the client's own spell tables, so a long buff goes straight to the long buffs even the first time you get it mid-fight
- It also learns each buff's real duration whenever buffs can be read, for every character on the account, which wins over the list, so talents and hotfixes count. A buff on neither shows with the short buffs until the fight ends, then moves
- With one frame turned off, the other shows every buff
- Long buffs can be placed anywhere, with a growth direction and frame width, or switched to List mode: one buff per line, longest at the top, with its name and time beside the icon
- Weapon enchants, such as poisons and oils, show at the start of the long buffs
- Short buffs sit above the player bar, as wide as it and clear of your name, filling right towards the orb, then up. In List mode they rise from the bar's top left instead, one buff per line, with the icons flush with the bar's left edge and the names and times on their right
- Hover a buff for its tooltip, and right-click it out of combat to cancel it
- Icons can be skinned with Masque. Under a skin, Masque draws the icon borders, and debuff borders take the skin's shape in the debuff type's colour

**Player debuffs**
- Replace Blizzard's debuff frame, and keep updating in combat through Blizzard's aura container
- List mode by default: beside the outer end of the player bar, rising one debuff per line with the icons on the right, the soonest to expire at the bottom
- While you have a pet, they start above the pet bar and its name instead
- Borders take the debuff type's color: magic, curse, disease or poison
- Standard mode and every placement setting work as for the long buffs

**Target buffs**
- Every buff on your target, long or short, soonest to expire first
- Buffs you can steal or purge glow, like on Blizzard's target frame
- Sit under the target bar by default, and can be placed anywhere, with a growth direction and frame width, like the long buffs
- Keep updating in combat through Blizzard's aura container, and hover one for its tooltip

**Target debuffs**
- Sit above the target bar, as wide as it and clear of its name and level, filling right towards the end of the bar, then up
- Your own debuffs come first, larger than everyone else's, at a size you choose
- Borders take the debuff type's color: magic, curse, disease or poison
- Slide in and out with the target bar, and keep updating in combat through Blizzard's aura container

**Opacity**

Pick a mode in the settings. Smart, the default, follows what's happening:

| State | Smart | Minimalist |
|---|---|---|
| In combat | 100% | 100% |
| Out of combat, targeting an attackable unit | 60% | 60% |
| Out of combat, with health below full, or power away from its idle level | 60% | 60% |
| Otherwise, out of combat | 30% | Hidden |

**Full** is always 100%, and **Manual** is always the opacity you set. Rage idles at 0, and other power types idle at full. Casts always show at 100%, whatever the mode.

**Scrolling combat text**
- The game's own scrolling combat text (the damage, heals and procs happening to you) rises from just above the player bar, centred on it, instead of up the middle of the screen
- While you have short buffs, it starts above them instead
- A burst of hits stacks upwards and never covers the bar
- It can be dragged anywhere while frames are unlocked, restyled with any font, outline and scale, and given your own colors for melee hits, spell hits, heals, and misses, blocks and resists
- It's all done without tainting Blizzard's combat text, so it keeps working in combat

**Last names**
- Can be switched on in the settings, to show "First Last" on the player, target and target of target
- The last name is off-white and 20% smaller than the first, and the player's level follows it

**Clicks**
- Left-click a bar to target that unit, and right-click for its menu

**Minimap button**
- Click it to open or close the settings, and drag it to move it around the minimap's edge
- Can be hidden in the settings

## Installation

DibsUI needs [DibsUI-Options](https://www.curseforge.com/projects/1808425), which holds the settings window, profiles and minimap button shared by every DibsUI addon. The CurseForge app installs it along with DibsUI.

To install by hand, download DibsUI and DibsUI-Options from CurseForge and copy the `DibsUI` and `DibsUI-Options` folders from the zips into your game's `_forever_/Interface/AddOns/` folder, then restart the game or type `/reload`.

To install from this repository instead, download it as a zip, rename the folder inside to `DibsUI`, and copy that in, along with [DibsUI-Options](https://github.com/DibsCodes/dibsui-options). The `screenshots` folder isn't needed in-game.

Updating from 0.2.0 or earlier, your profiles, each character's choice of profile and the minimap button's settings move over to DibsUI-Options the first time both load. The old settings are left in place.

## Settings

When you log in, DibsUI says in chat that it's loaded and how to open the settings.

Type `/dui lock` or `/dibsui lock` to lock or unlock the frames without opening the settings. Like the Unlock frames button, it can't be used during combat.

Type `/dui` or `/dibsui`, click the minimap button, or open the game's Options, AddOns, DibsUI and press **Open DibsUI settings**, to open the settings window. The window comes from DibsUI-Options, and other DibsUI addons add their own pages to it. It's built from Blizzard's newer panels, switches, sliders and dropdowns, with its pages listed down the left.

Drag the bottom right corner to resize the window, and it remembers its size and the page you had open. Each page's sections flow into as many columns as fit, up to three, and scroll with the mouse wheel or the scroll bar at the right when they don't all fit.

At the top of the window, on every page:

| Setting | What it does |
|---|---|
| Unlock frames / Lock frames | Shows or hides drag handles for the frames, the long buffs, the player debuffs, the target buffs and the combat text, along with any other DibsUI addon's frames. The button says which it will do. Bars don't respond to clicks while unlocked. |
| Show minimap button | Turns the minimap button on or off. |

### General

**Look & feel**

| Setting | What it does |
|---|---|
| Show target of target | Turns the target of target bar on or off. The same switch is on the Target Frame page. |
| Show last names | Shows last names beside first names, smaller and off-white. |
| Show incoming heals and absorbs | Turns heal and absorb prediction on the player and target bars on or off. |
| Show PvP timer | Turns the PvP icon and its countdown under the player bar on or off. |
| Master font | The font every text uses unless it has one of its own, buff texts included. It starts as Barlow Semi Condensed Bold, which comes with DibsUI along with Barlow Semi Condensed Black. |
| Use for all text | Clears every text's own font, so they all use the master font. Combat text is given the master font too. |

**Size and position**

| Setting | What it does |
|---|---|
| Scale | Scales everything from 0.50 to 2.00. Use the slider or its arrows, or type an exact value and press Enter. |
| Width | Sets the length of the player and target bars together, from 0.50 to 2.00, while they're linked. |
| Pet and target of target width | Sets the length of both of those bars together, from 0.50 to 2.00, while they're linked. |
| Center horizontally | Centers the orb on the screen, keeping its height. The pet bar doesn't change where the center is. |
| Up, Down, Left, Right | Moves the frames one screen pixel. These and Center work whether or not the frames are locked. |

The chain beside each width shows whether the pair is linked. Changing one bar's width on its own page unlinks the pair, and the width here greys out until you link them again by clicking the chain. Linking again gives the target bar the player bar's width, and the target of target bar the pet bar's.

**Opacity**

| Setting | What it does |
|---|---|
| Mode | Smart, Minimalist, Full or Manual, as described above. |
| Manual opacity | The opacity Manual holds, from 0% to 100%. |

Unlocked frames always show at 100%, so you can see them to move them.

**Low health**

| Setting | What it does |
|---|---|
| Glow when health is low | Turns the red low health glow round the orb and your bars on or off. |
| Glow below | The health the glow starts at, from 5% to 50%. 20% to start with. |

### Player & Pet Frame

| Setting | What it does |
|---|---|
| Player bar width | The player bar's own length, from 0.50 to 2.00. Changing it unlinks it from the target bar. |
| Show pet frame | Turns the pet bar on or off. |
| Pet bar width | The pet bar's own length. Changing it unlinks it from the target of target bar. |

Under them, **Player texts** and **Pet texts** edit those bars' texts, as described under Texts below.

### Target Frame

| Setting | What it does |
|---|---|
| Target bar width | The target bar's own length, and its power bar's. Changing it unlinks it from the player bar. |
| Show target of target | Turns the target of target bar on or off. |
| Target of target width | The target of target bar's own length. Changing it unlinks it from the pet bar. |

Under them, **Target texts** (the target bar and its power bar) and **Target of target texts**.

### Power Orb

| Setting | What it does |
|---|---|
| Liquid | **Animated**, the swirling liquid in the power's own style, **Plain**, a still liquid with no swirls, or **Flat**, a flat fill in the power's color. |
| Show five second rule timer | Turns the mana spark on or off. |
| Show mana cost of casts | Shows on the orb how much mana the spell you're casting will spend. |
| Show druid mana in bear and cat form | Turns the druid mana under the orb on or off. It's the same as that text's Show switch. |

Under them, **Orb texts** edits the power and druid mana texts.

### Cast Ring

| Setting | What it does |
|---|---|
| Spell name and time | Below the orb or above it. Either way the spell name sits over the time. |
| Show swing timer | Turns the grey swing timer on the ring on or off: melee (main hand) and ranged, wands included. |
| Animated ring | Light flows round the ring during casts, the global cooldown and the swing timer. Off, the ring is plain. |
| Show latency | Shades the end of a cast in red, as long as your latency, so you know when you can press your next spell. |
| Show global cooldown | After an instant ability, the ring shows the global cooldown in green, with the ability's icon and name. |
| Show spell icon beside the name | Shows the spell's round icon beside its name. |
| Show latency | Not built yet, so it's greyed out. |

Under them, **Cast texts** edits the spell name and time.

### Texts

Each frame's page lists its own texts, after its other settings, in one framed panel. Pick one from **Text to edit**, and its settings show under it: Display, Font, Position and Color.

| Setting | What it does |
|---|---|
| Show | Turns the text on or off. |
| Only on mouseover | Shows the text only while your mouse is over its bar, or over the orb for the orb and cast text. |
| Shows | What a health or power text displays. Names, levels and cast text always show the same thing. |
| Font | **Master font**, or one of the game's fonts or any from addons that use LibSharedMedia. Each one is shown in its own typeface. |
| Outline | None, Outline or Thick outline. |
| Size | From 6 to 40. |
| X offset, Y offset | Moves the text from where it normally sits, from -100 to 100. Positive Y is up. |
| Custom color | Switch it on and click the swatch to pick a color. Switched off, the text keeps its usual color, such as a class or difficulty color. In name and level texts, the level stays yellow. |
| Reset this text | Puts everything about the text back to its defaults. |

A health or power text can show:

| Option | Example |
|---|---|
| Current | `13k` |
| Current / max | `13k / 18k` |
| Percent | `70%` |
| Missing | `5k`, hidden when full |
| Percent and current | `70% - 13k`, with the percent larger |

The defaults are the layout above: missing health on the player bar's left side, percent and current on the target's, and the pet's current / max on mouseover.

### Buffs & Debuffs

The groups are listed down the left, each with its own switch. Click one to change its settings, which are in the order Layout, Position, Icons, then the texts.

**Show test buffs** fills every group with sample buffs, so you can see the layout as you change it. Target debuffs show while you have a target, and target buffs show either way. It turns off when you reload.

**Player long buffs**

| Setting | What it does |
|---|---|
| Mode | Standard, a grid of icons with the time under each, or List, one buff per line. Each mode keeps its own settings and position. |
| Icon size, Spacing | In both modes. Spacing applies between icons and between lines. |
| Growth | Standard: which way icons fill a line, then which way new lines go. The first buff sits in the corner both start from. |
| Frame width | Standard: how long a line is, in UI units. The number of buffs per line follows from the icon size and spacing. For growth that fills up or down first, this is the frame's height. |
| Time text | Standard: font, size, color, and X and Y offsets that move it from just under the icon, from -50 to 50. Positive Y is up. |
| Icon on the right | List: puts the icons down the right side, with the text on their left. |
| Grow up | List: starts at the bottom and adds lines upwards, with the soonest to expire at the bottom, so the longest is still at the top. |
| Name, Time | List: font, size, color, and X and Y offsets of each. The name lines up with the icon's top and the time with its bottom, and the offsets move them from there, from -50 to 50. |
| Frame point, Attach to, Attach point, X offset, Y offset | Where the frame sits: a point of the frame, attached to a point of the screen, the DibsUI frames, the orb, the minimap or the player bar. Attached to the player bar, the frame moves up above the pet bar and its name while you have a pet; attached to the player bar + name, it clears your own name and stays put. You can also drag it while frames are unlocked. |

**Player debuffs**

The same settings as the long buffs. They start in List mode, attached to the player bar, with Icon on the right and Grow up on.

**Player short buffs**

| Setting | What it does |
|---|---|
| Mode | Standard, a grid of icons above the player bar, or List, one buff per line. It starts in Standard. |
| Icon size, Spacing | Size of the icons and the gap between them and between lines. |
| Time text | Standard: font, size, color, and X and Y offsets, as for the long buffs. |
| Icon on the right, Grow up, Name, Time | List: as for the long buffs. It starts with the icons on the left and Grow up on. |
| Frame point, Attach to, Attach point, X offset, Y offset | List: where the frame sits, as for the long buffs. It starts at the top left of **Player bar + name**, which is the player bar with room for your name over it. You can also drag it while frames are unlocked. |

**Target buffs**

| Setting | What it does |
|---|---|
| Icon size, Spacing | Size of the icons and the gap between them and between lines. |
| Growth, Frame width | As for the long buffs' Standard mode. |
| Time text | Font, size, color, and X and Y offsets, as for the long buffs. |
| Frame point, Attach to, Attach point, X offset, Y offset | Where the frame sits, as for the long buffs. It starts under the target bar, attached to the orb. You can also drag it while frames are unlocked. |

**Target debuffs**

| Setting | What it does |
|---|---|
| Icon size, Spacing | Size of other players' and creatures' debuffs, and the gap between icons and between lines. |
| Your debuffs icon size | Size of your own debuffs, which come first. |
| Time text | Font, size, color, and X and Y offsets, as for the long buffs. |

Sizes and offsets follow your UI scale. The short buffs and target debuffs also follow DibsUI's Scale setting, since they sit on the bars.

### Incoming Combat Text

These change the game's own scrolling combat text, which only shows while it's switched on in the game's options. Which kinds of text show, and whether they scroll up, down or in an arc, are set there too. The damage numbers over enemies are drawn by the game, so addons can't change them.

**Position**

| Setting | What it does |
|---|---|
| Move combat text | Moves the combat text from the middle of the screen to DibsUI's spot. Switched off, it stays where the game puts it. |
| Attach to | **Player bar** rises from above the player bar, and above your short buffs while you have any. **Where you drag it** stays where you dropped it. Dragging the **Combat text** box while frames are unlocked switches to this. |
| X offset, Y offset | Moves it from where it's attached, from -300 to 300. |
| Reset position | Goes back to the player bar with no offsets. |

**Font and scale**

| Setting | What it does |
|---|---|
| Font | The game's fonts, plus any fonts from addons that use LibSharedMedia. |
| Outline | None (the game's own, with a shadow), Outline or Thick outline. |
| Scale | From 0.50 to 2.00. Scales the text, the space between lines and how far they rise, all together. |

**Colors**

Melee hits, Spell hits, Heals, and Misses, blocks and resists each have a switch and a swatch. Switch one on and click its swatch to pick a color. Switched off, that kind keeps the game's color. Crits count with their kind, and a new color shows from the next hit.

### Profiles

Profiles are shared by every character on your account, and each character remembers which one it uses. A profile holds the settings of every DibsUI addon, so switching changes them all. Your settings start in the **Default** profile, and new characters use it too.

- **Current profile** shows the one this character uses.
- Click a profile in the list to use it.
- **New profile** asks for a name and a profile to copy from, or starts from the default settings. The new profile is used straight away.
- The red X deletes a profile, after you confirm. Default and the profile in use can't be deleted, and characters that used a deleted profile go back to Default.

The minimap button's settings are the same in every profile.

Frame, width, position, pet frame, target of target and profile settings can't be changed during combat, but text, font, last name, heal prediction, PvP icon, opacity, orb, cast, buff, combat text and minimap settings can. Changes to buff icons, fonts and colors made during combat show once it ends.

## Plugins

**[DibsUI-Stacked](https://github.com/DibsCodes/DibsUI-Stacked)** by Machine puts the player and target bars on the same side of the orb, one above the other. It has its own Stacked Bars tab in the settings window.

For plugin authors, DibsUI has an arrangement hook (version 1). A plugin that DibsUI lists in its TOC's `OptionalDeps` loads first and can set it before the bars are built:

```lua
DibsUI_Hooks = DibsUI_Hooks or {}
DibsUI_Hooks.GetArrangement = function() return barSides, stackOrder end
-- barSides: "split" (the usual), "left" or "right"; stackOrder: "targetTop" or "playerTop"
```

DibsUI asks once while loading, then sets `DibsUI_Hooks.version` and `DibsUI_Hooks.applied`. Without a plugin, or with anything it doesn't understand, the bars stay player left, target right.

## Status

Early development, for interface version 16001.

So far DibsUI has been tested in the UIForever simulator and with offline checks, not in the live game. Behavior that depends on the real client, such as secret health and power values in combat, real swing timer events, a real pet, real combo points, real spell costs, how the settings window looks in the live game, and profiles across real characters, still needs checking in-game.

Heal and absorb prediction was checked in game with a self-cast heal, along with the bar's end at less than full opacity. Absorbs from real shields still need checking.

Druid mana under the orb was checked in the simulator in caster, bear and cat form, but not yet in-game.

Scrolling combat text was checked in the simulator with Blizzard's own combat text and made-up hits: its position above the bar and the short buffs, dragging, font, outline and scale. The simulator can't send real combat text events, so the colors were only checked by calling DibsUI's handler directly, and need checking in-game.

The resting Zzz and the PvP icon and countdown were checked in the simulator by setting the resting and PvP state by hand. Real resting areas and real PvP flags still need checking in-game.

The buff frames are newer still: the simulator can't show real buffs in Blizzard's aura container, the offline checks don't cover them yet, and player debuffs and target buffs and debuffs haven't been checked in-game yet.

## Known limitations

- Totem and class resource bars still sit where Blizzard's player frame was
- In a vehicle, the bars keep showing your character
- Only the main frames are kept on screen when dragging, so the pet and target of target bars can go past the screen's edges
- The target of target bar still shows when you target yourself
- The mana spark won't start for a spell whose cost is a secret value, and may start for a free cast from a proc like Clearcasting
- Names are cut short to fit their bar, so a larger font size or a last name shows less of a long name
- When the game hides a name's details, such as in some instances, the name shows without its last name
- At 0% opacity the bars are invisible but can still be clicked
- Fills start outside the orb's ring, so a nearly empty health bar looks slightly fuller than it is
- If health and power are both secret values out of combat, only health can affect opacity
- A long buff that's neither in the client's spell list nor seen before shows with the short buffs until the fight ends. The list is taken from build 1.60.1.70790 and needs regenerating for new builds
- Weapon enchants only show in the long buffs, so with long buffs off and short buffs on they aren't shown anywhere
- In List mode, a weapon enchant shows the weapon's name
- With player debuffs on, Blizzard's debuff frame is hidden, along with the private auras some boss fights show on it
- In List mode, names longer than the space beside the icons run past the frame
- The long buffs' drag handle is sized from the buffs you had the last time they could be read
- Combat text only moves above short buffs you had before a fight. A short buff gained mid-fight, such as a proc, doesn't move it until the fight ends, since buffs can't be read in combat
- With combat text set to scroll down in the game's options, it falls onto its spot rather than rising from it
- Spell icons can't be shown beside combat text: the game doesn't tell addons which spell hit you
- Absorbs are hard to tell apart from health on blue bars, such as a shaman's

## License

[MIT](LICENSE). The bundled fonts, Barlow Semi Condensed Bold and Black, are by the Barlow Project Authors under the [SIL Open Font License](Media/Fonts/OFL.txt).
