module jablixnft::jablix_cards {
    use std::string::{String, utf8};
    public struct Card has store, copy, drop {
        name: String,
        element: String,
        type_: String,
        energy_cost: u64,
        effect: String,
        damage: u64,
    }
    public fun name(c: &Card): &String { &c.name }
    public fun element(c: &Card): &String { &c.element }
    public fun type_(c: &Card): &String { &c.type_ }
    public fun energy_cost(c: &Card): u64 { c.energy_cost }
    public fun effect(c: &Card): &String { &c.effect }
    public fun damage(c: &Card): u64 { c.damage }
    public fun get_cards_for_element(element: String): vector<Card> {
        if (element == utf8(b"Plant")) { get_plant_cards() }
        else if (element == utf8(b"Earth")) { get_earth_cards() }
        else if (element == utf8(b"Electric")) { get_electric_cards() }
        else if (element == utf8(b"Dark")) { get_dark_cards() }
        else if (element == utf8(b"Water")) { get_water_cards() }
        else if (element == utf8(b"Dragon")) { get_dragon_cards() }
        else if (element == utf8(b"Fire")) { get_fire_cards() }
        else if (element == utf8(b"Wind")) { get_wind_cards() }
        else if (element == utf8(b"Ice")) { get_ice_cards() }
        else if (element == utf8(b"Cosmic")) { get_cosmic_cards() }
        else if (element == utf8(b"Exrix")) { get_exrix_cards() }
        else { vector[] }
    }
    fun get_plant_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Photosynthesis Vital"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Pollen Pulse"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 60 HP."), damage: 0 },
            Card { name: utf8(b"Thorned Vector"), element: utf8(b"Plant"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Bark Armor"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+25 defense to the user."), damage: 0 },
            Card { name: utf8(b"Sleep Spores"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 30, effect: utf8(b"15 damage to all three enemies."), damage: 15 },
            Card { name: utf8(b"Root Strike"), element: utf8(b"Plant"), type_: utf8(b"Physical"), energy_cost: 20, effect: utf8(b"32 damage to the first enemy."), damage: 32 },
            Card { name: utf8(b"Sharp Leaf"), element: utf8(b"Plant"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Sap Impact"), element: utf8(b"Plant"), type_: utf8(b"Ranged"), energy_cost: 24, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Trunk Mace"), element: utf8(b"Plant"), type_: utf8(b"Physical"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Pollen Rain"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Heals 20 HP to the entire team."), damage: 0 },
            Card { name: utf8(b"Vitality Drain"), element: utf8(b"Plant"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"20 damage to the second enemy. Steal 10 HP from the second enemy."), damage: 20 },
            Card { name: utf8(b"Photosynthesis Burst"), element: utf8(b"Plant"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 velocity to the user."), damage: 0 }
        ]
    }
    fun get_earth_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Telluric Resonance"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Rock Spring"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 60 HP."), damage: 0 },
            Card { name: utf8(b"Seismic Pulse"), element: utf8(b"Earth"), type_: utf8(b"Physical"), energy_cost: 30, effect: utf8(b"25 damage to all three enemies."), damage: 25 },
            Card { name: utf8(b"Stone Wall"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+35 defense to the user."), damage: 0 },
            Card { name: utf8(b"Diamond Skin"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 35, effect: utf8(b"+15 defense and +15 attack to the user."), damage: 0 },
            Card { name: utf8(b"Silicate Impact"), element: utf8(b"Earth"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"36 damage to the first enemy."), damage: 36 },
            Card { name: utf8(b"Lithic Projectile"), element: utf8(b"Earth"), type_: utf8(b"Ranged"), energy_cost: 24, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Stampede"), element: utf8(b"Earth"), type_: utf8(b"Physical"), energy_cost: 28, effect: utf8(b"40 damage to the first enemy + 5 velocity to the user."), damage: 40 },
            Card { name: utf8(b"Seismic Impact"), element: utf8(b"Earth"), type_: utf8(b"Physical"), energy_cost: 25, effect: utf8(b"40 damage to the first enemy."), damage: 40 },
            Card { name: utf8(b"Shared Fortress"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Increases the whole team's defense by 15."), damage: 0 },
            Card { name: utf8(b"Tremor Tap"), element: utf8(b"Earth"), type_: utf8(b"Physical"), energy_cost: 24, effect: utf8(b"20 damage to the second enemy. +10 defense to the user."), damage: 20 },
            Card { name: utf8(b"Earthen Resilience"), element: utf8(b"Earth"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 defense to the user. +10 HP to the user."), damage: 0 }
        ]
    }
    fun get_electric_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Electric Overcharge"), element: utf8(b"Electric"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 50 energy."), damage: 0 },
            Card { name: utf8(b"Force Field"), element: utf8(b"Electric"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 40 HP."), damage: 0 },
            Card { name: utf8(b"Arc Discharge"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"45 damage to the first enemy. +5 energy."), damage: 45 },
            Card { name: utf8(b"Speed of Light"), element: utf8(b"Electric"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+35 energy + 10 velocity to the user."), damage: 0 },
            Card { name: utf8(b"Ion Storm"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 30, effect: utf8(b"45 damage + 15 attack to the user."), damage: 45 },
            Card { name: utf8(b"Electric Shock"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 21, effect: utf8(b"34 damage to the first enemy."), damage: 34 },
            Card { name: utf8(b"Thunder Ball"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"37 damage to the first enemy."), damage: 37 },
            Card { name: utf8(b"Spark Zap"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 18, effect: utf8(b"30 damage to the first enemy."), damage: 30 },
            Card { name: utf8(b"Direct Discharge"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Collective Overcharge"), element: utf8(b"Electric"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Increases the whole team's speed by 10."), damage: 0 },
            Card { name: utf8(b"Energy Siphon"), element: utf8(b"Electric"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"20 damage to the third enemy. Steal 10 energy from the third enemy."), damage: 20 },
            Card { name: utf8(b"Reactor Overload"), element: utf8(b"Electric"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 velocity to the user. +5 energy to the whole team."), damage: 0 }
        ]
    }
    fun get_dark_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Life Drain"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 22, effect: utf8(b"+45 energy to user, -10 energy from all three enemies."), damage: 0 },
            Card { name: utf8(b"Dark Pact"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 40 HP."), damage: 0 },
            Card { name: utf8(b"Umbral Talon"), element: utf8(b"Dark"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Cloak of Invisibility"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Avoids the next attack and +15 Attack."), damage: 0 },
            Card { name: utf8(b"Paralyzing Fear"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 30, effect: utf8(b"25 damage to the first enemy, -10 defense and -10 attack to all three enemies."), damage: 25 },
            Card { name: utf8(b"Shadow Bite"), element: utf8(b"Dark"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Ghostly Strike"), element: utf8(b"Dark"), type_: utf8(b"Ranged"), energy_cost: 24, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Abyssal Void"), element: utf8(b"Dark"), type_: utf8(b"Ranged"), energy_cost: 27, effect: utf8(b"43 damage to the first enemy."), damage: 43 },
            Card { name: utf8(b"Night Fist"), element: utf8(b"Dark"), type_: utf8(b"Physical"), energy_cost: 20, effect: utf8(b"33 damage to the first enemy."), damage: 33 },
            Card { name: utf8(b"Veil of Fear"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Reduces the enemy team's attack by 10."), damage: 0 },
            Card { name: utf8(b"Shadow Meld"), element: utf8(b"Dark"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"20 damage to the second enemy. Steal 10 energy from the second enemy."), damage: 20 },
            Card { name: utf8(b"Enthalpy"), element: utf8(b"Dark"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 attack to the user. +5 energy to the user."), damage: 0 }
        ]
    }
    fun get_water_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Rising Tide"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Healing Wave"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 55 HP."), damage: 0 },
            Card { name: utf8(b"High-Pressure Jet"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"40 damage to the first enemy."), damage: 40 },
            Card { name: utf8(b"Thick Fog"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"-35 defense and -10 attack to the first enemy."), damage: 0 },
            Card { name: utf8(b"Tsunami"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 35, effect: utf8(b"50 damage to the first enemy, -10 defense to all three enemies."), damage: 50 },
            Card { name: utf8(b"Water Hammer"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 25, effect: utf8(b"41 damage to the first enemy."), damage: 41 },
            Card { name: utf8(b"Hydro Lance"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 27, effect: utf8(b"44 damage to the first enemy."), damage: 44 },
            Card { name: utf8(b"Cutting Sprinkler"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"37 damage to the first enemy."), damage: 37 },
            Card { name: utf8(b"Percussive Drop"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 19, effect: utf8(b"31 damage to the first enemy."), damage: 31 },
            Card { name: utf8(b"Aqueous Mantle"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+15 defense to the user's entire team."), damage: 0 },
            Card { name: utf8(b"Tidal Siphon"), element: utf8(b"Water"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"20 damage to the third enemy. Steal 10 HP from the third enemy."), damage: 20 },
            Card { name: utf8(b"Aqua Shield"), element: utf8(b"Water"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 defense to the user. -10 attack to the first enemy."), damage: 0 }
        ]
    }
    fun get_dragon_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Ancestral Breath"), element: utf8(b"Dragon"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Regenerative Scales"), element: utf8(b"Dragon"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 45 HP."), damage: 0 },
            Card { name: utf8(b"Draco Momentum"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 25, effect: utf8(b"41 damage to the first enemy."), damage: 41 },
            Card { name: utf8(b"Ancestral Fury"), element: utf8(b"Dragon"), type_: utf8(b"Special"), energy_cost: 30, effect: utf8(b"50 damage to the first enemy + 5 defense to the user."), damage: 50 },
            Card { name: utf8(b"Sharp Claw"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy, -5 defense to the entire enemy team."), damage: 35 },
            Card { name: utf8(b"Dragon Tail"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 24, effect: utf8(b"39 damage to the first enemy."), damage: 39 },
            Card { name: utf8(b"Brutal Slash"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Destroyer Horn"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 28, effect: utf8(b"45 damage to the first enemy."), damage: 45 },
            Card { name: utf8(b"Feral Rush"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"36 damage to the first enemy."), damage: 36 },
            Card { name: utf8(b"War Cry"), element: utf8(b"Dragon"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+10 defense and +10 energy to the user's entire team."), damage: 0 },
            Card { name: utf8(b"Draconic Might"), element: utf8(b"Dragon"), type_: utf8(b"Physical"), energy_cost: 24, effect: utf8(b"20 damage to the third enemy. +15 attack to the user."), damage: 20 },
            Card { name: utf8(b"Ancient Ward"), element: utf8(b"Dragon"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 defense to the user. User becomes first in the turn order."), damage: 0 }
        ]
    }
    fun get_fire_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Fiery Fury"), element: utf8(b"Fire"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Life Brazier"), element: utf8(b"Fire"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 50 HP."), damage: 0 },
            Card { name: utf8(b"Pyro Jet"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy + 5 damage per turn (burn) until the target is defeated."), damage: 35 },
            Card { name: utf8(b"Volcanic Explosion"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 35, effect: utf8(b"60 damage to the first enemy. User takes 15 recoil damage."), damage: 60 },
            Card { name: utf8(b"Burning Aura"), element: utf8(b"Fire"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+15 attack to the user, 10 damage to the entire enemy team."), damage: 10 },
            Card { name: utf8(b"Fireball"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Thermal Fist"), element: utf8(b"Fire"), type_: utf8(b"Physical"), energy_cost: 24, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Fiery Ring"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Sudden Explosion"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 21, effect: utf8(b"34 damage to the first enemy."), damage: 34 },
            Card { name: utf8(b"Ember Burst"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"37 damage to the first enemy."), damage: 37 },
            Card { name: utf8(b"Hearthfire"), element: utf8(b"Fire"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 15 energy to the entire team."), damage: 0 },
            Card { name: utf8(b"Magma Siphon"), element: utf8(b"Fire"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"20 damage to the third enemy. Steal 10 energy from the third enemy."), damage: 20 }
        ]
    }
    fun get_wind_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Driving Wind"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Restoring Breeze"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 40 HP."), damage: 0 },
            Card { name: utf8(b"Vortex Edge"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 20, effect: utf8(b"30 damage to the first two enemies."), damage: 30 },
            Card { name: utf8(b"Cyclonic Vortex"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"35 damage to the first enemy, -10 attack to the entire enemy team."), damage: 35 },
            Card { name: utf8(b"Ascendant Flight"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 22, effect: utf8(b"+25 velocity + 10 HP to the user."), damage: 0 },
            Card { name: utf8(b"Gale Strike"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 24, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Wind Assault"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Gale Cutter"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Air Shot"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 21, effect: utf8(b"34 damage to the first enemy."), damage: 34 },
            Card { name: utf8(b"Winds of Change"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+10 HP to the user's entire team and swaps user's position with the first enemy."), damage: 0 },
            Card { name: utf8(b"Gale Slash"), element: utf8(b"Wind"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"20 damage to the third enemy. +15 velocity to the user."), damage: 20 },
            Card { name: utf8(b"Jet Stream"), element: utf8(b"Wind"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 velocity to the user. +10 defense to the user."), damage: 0 }
        ]
    }
    fun get_ice_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Icy Wind"), element: utf8(b"Ice"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Ice Mantle"), element: utf8(b"Ice"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 45 HP."), damage: 0 },
            Card { name: utf8(b"Cryogenic Ray"), element: utf8(b"Ice"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy, -10 attack to the first enemy."), damage: 35 },
            Card { name: utf8(b"Frozen Terrain"), element: utf8(b"Ice"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Reduces all enemies' speed by 15."), damage: 0 },
            Card { name: utf8(b"Avalanche"), element: utf8(b"Ice"), type_: utf8(b"Physical"), energy_cost: 30, effect: utf8(b"45 damage to the first enemy, 20 damage to each of the other two enemies."), damage: 45 },
            Card { name: utf8(b"Ice Punch"), element: utf8(b"Ice"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Ice Shard"), element: utf8(b"Ice"), type_: utf8(b"Ranged"), energy_cost: 24, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Minor Avalanche"), element: utf8(b"Ice"), type_: utf8(b"Ranged"), energy_cost: 27, effect: utf8(b"43 damage to the first enemy."), damage: 43 },
            Card { name: utf8(b"Chilling Impact"), element: utf8(b"Ice"), type_: utf8(b"Ranged"), energy_cost: 21, effect: utf8(b"34 damage to the first enemy."), damage: 34 },
            Card { name: utf8(b"Frozen Field"), element: utf8(b"Ice"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"-15 velocity to the entire enemy team, +5 velocity to the user's entire team."), damage: 0 },
            Card { name: utf8(b"Frost Siphon"), element: utf8(b"Ice"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"20 damage to the second enemy. Steal 10 HP from the second enemy."), damage: 20 },
            Card { name: utf8(b"Crystalline Carapace"), element: utf8(b"Ice"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 defense to the user. +10 HP to the user."), damage: 0 }
        ]
    }
    fun get_cosmic_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Stellar Flare"), element: utf8(b"Cosmic"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 55 energy."), damage: 0 },
            Card { name: utf8(b"Nebula Heal"), element: utf8(b"Cosmic"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 50 HP."), damage: 0 },
            Card { name: utf8(b"Quasar Blast"), element: utf8(b"Cosmic"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"45 damage to the first enemy."), damage: 45 },
            Card { name: utf8(b"Singularity Shield"), element: utf8(b"Cosmic"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"+20 attack to the user."), damage: 0 },
            Card { name: utf8(b"Void Miasma"), element: utf8(b"Cosmic"), type_: utf8(b"Special"), energy_cost: 30, effect: utf8(b"20 damage to all three enemies. -10 attack to all three enemies."), damage: 20 },
            Card { name: utf8(b"Pulsar Beam"), element: utf8(b"Cosmic"), type_: utf8(b"Ranged"), energy_cost: 21, effect: utf8(b"35 damage to the first enemy."), damage: 35 },
            Card { name: utf8(b"Comet Tail"), element: utf8(b"Cosmic"), type_: utf8(b"Ranged"), energy_cost: 23, effect: utf8(b"38 damage to the first enemy."), damage: 38 },
            Card { name: utf8(b"Meteor Strike"), element: utf8(b"Cosmic"), type_: utf8(b"Physical"), energy_cost: 26, effect: utf8(b"42 damage to the first enemy."), damage: 42 },
            Card { name: utf8(b"Supernova"), element: utf8(b"Cosmic"), type_: utf8(b"Ranged"), energy_cost: 28, effect: utf8(b"50 damage to the first enemy. User takes 10 recoil damage."), damage: 50 },
            Card { name: utf8(b"Cosmic Siphon"), element: utf8(b"Cosmic"), type_: utf8(b"Ranged"), energy_cost: 22, effect: utf8(b"20 damage to the third enemy. Steal 15 energy from the third enemy."), damage: 20 },
            Card { name: utf8(b"Entropy"), element: utf8(b"Cosmic"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 attack to the user. +10 velocity to the user."), damage: 0 }
        ]
    }
    fun get_exrix_cards(): vector<Card> {
        vector[
            Card { name: utf8(b"Energy Claw"), element: utf8(b"Exrix"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"Increases 40 energy."), damage: 0 },
            Card { name: utf8(b"Restoring Nap"), element: utf8(b"Exrix"), type_: utf8(b"Special"), energy_cost: 25, effect: utf8(b"Restores 45 HP."), damage: 0 },
            Card { name: utf8(b"Kinetic Strike"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 18, effect: utf8(b"25 damage to the first enemy + 10 velocity to the user."), damage: 25 },
            Card { name: utf8(b"Opportunist"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 22, effect: utf8(b"30 damage to the first enemy + 10 velocity to the user."), damage: 30 },
            Card { name: utf8(b"Perfect Mirror"), element: utf8(b"Exrix"), type_: utf8(b"Special"), energy_cost: 30, effect: utf8(b"adquiere la misma energia que el tercer jablix enemigo."), damage: 0 },
            Card { name: utf8(b"Feline Scratch"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 19, effect: utf8(b"31 damage to the first enemy."), damage: 31 },
            Card { name: utf8(b"Precise Bite"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 23, effect: utf8(b"37 damage to the first enemy."), damage: 37 },
            Card { name: utf8(b"Flying Kick"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 24, effect: utf8(b"39 damage to the first enemy."), damage: 39 },
            Card { name: utf8(b"Quick Slash"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 20, effect: utf8(b"33 damage to the first enemy."), damage: 33 },
            Card { name: utf8(b"Feline Coordination"), element: utf8(b"Exrix"), type_: utf8(b"Special"), energy_cost: 22, effect: utf8(b"+10 attack, +10 defense, and +10 energy to the user's entire team."), damage: 0 },
            Card { name: utf8(b"Adaptation Strike"), element: utf8(b"Exrix"), type_: utf8(b"Physical"), energy_cost: 23, effect: utf8(b"20 damage to the third enemy. Steal 10 energy from the third enemy."), damage: 20 },
            Card { name: utf8(b"Feral Agility"), element: utf8(b"Exrix"), type_: utf8(b"Special"), energy_cost: 20, effect: utf8(b"+15 velocity to the user."), damage: 0 }
        ]
    }
}