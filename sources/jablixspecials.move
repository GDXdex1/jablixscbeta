#[allow(duplicate_alias, unused_use, implicit_const_copy, unused_variable, unused_const, unused_function, lint(custom_state_change), lint(public_random))]
module jablixnft::jablix_special {
    use std::string::{Self, String, utf8};
    use sui::url::{Self, Url};
    use sui::object::{Self, UID, ID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use sui::coin::{Self, Coin};
    use sui::event;
    use std::vector;
    use sui::random::{Self, Random};
    use sui::clock::{Self, Clock};
    use jablixnft::jablixcoin::{JABLIXCOIN, JXCTreasury, burn};
    use jablixnft::jablix_cards::{Card, get_cards_for_element, name, element, type_, energy_cost, effect, damage};

    const EInvalidType: u64 = 1;
    const ENotEnoughCoins: u64 = 65;
    const EInvalidPhase: u64 = 12;
    const EMaxSupplyReached: u64 = 15;
    const EPaused: u64 = 101;
    const EExcessiveOverpayment: u64 = 16;

    const COST_MINT_JXC: u64 = 2000000000000;
    const COST_EVOLUTION_JXC: u64 = 1500000000000;
    const MAX_SUPPLY: u64 = 3000000;
    const MAX_PHASE: u8 = 3;

    const ADMIN_1: address = @0x554a2392980b0c3e4111c9a0e8897e632d41847d04cbd41f9e081e49ba2eb04a;
    const ADMIN_2: address = @0x9e7aaf5f56ae094eadf9ca7f2856f533bcbf12fcc9bb9578e43ca770599a5dce;

    public struct Inventory has key {
        id: UID,
        count: u64,
        paused: bool
    }

    public struct AdminCap has key { id: UID }

    public struct JablixSpecial has key, store {
        id: UID,
        name: String,
        url: Url,
        hp: u64,
        energy: u64,
        speed: u64,
        attack: u64,
        defense: u64,
        elements: vector<String>,
        cards: vector<Card>,
        phase: u8,
        type_id: u8,
        description: String,
    }

    public struct JablixMinted has copy, drop {
        id: ID,
        owner: address,
        type_id: u8,
        name: String,
        price_paid: u64,
        timestamp: u64
    }

    public struct JablixEvolved has copy, drop {
        old_type_id: u8,
        new_type_id: u8,
        owner: address,
        cost: u64,
        timestamp: u64
    }

    public struct MintPaused has copy, drop {
        admin: address,
        timestamp: u64,
    }

    public struct MintResumed has copy, drop {
        admin: address,
        timestamp: u64,
    }

    const METADATA_CIDS_SPECIAL: vector<vector<u8>> = vector[
        b"QmWNTyuPq7qCa8HwZRgBcweqR74P8kSEJoVqgDn7hxRxap",
        b"QmfPyxUMrxtsJSZUioGW5Zir1RVPTGYux1qnpCJbHqxBsb",
        b"QmNmTafm3WUiPTPSjL5YodXQvVa4Fa3fCYT2RiCqY9bWrN",
        b"QmW2YAsJLTq2eFqX7Z4mXbLpxTc7z2AqnS6XfZuYWgLkJo",
        b"QmYnZbjwjSTJSs7MNEzvnfGvJqACYyLnPcYSYj7uYc2sAm",
        b"QmYmFhVrq3nJBgpzri4iWQ4uBT9XuMGanL4ZVWKgLEGydw",
        b"QmfJupZXRxvvtfvvnJxajQ8rNYhXjyZ2zmgZhzZGkhHwvp",
        b"Qma6tKcQE8zfB8Y8tGd1Hk5QoJK7oHE8L4abVo5mKCQp7L",
        b"Qmb4EJzvDLNagzRAm7gQx3rJc7536cjEud9NLtVnsqs4JN",
        b"Qmdvw1drCMhhFZjuHdy8zh8WYB8uJDn63JkVLuKW94C5gn",
        b"QmPhBTwRb8vYEn23afdcZ1hjGKnvC1LVLqaiB6ZbkHfx1W",
        b"QmY1j4Pda2ezV2q6Ri3AoQ3TXVa7vmNQpJNSTSmsKetcnE",
        b"QmZ6AGZzsj5odh6ckB3JS9nphNmx5N8vzfwEMShgJ9QkJy",
        b"QmT2dAMBFr8QV49pr5HsMzxv4RJoqCZonffu6dwoSE5s5s",
        b"QmTR6AhxouTLttf8FHm9PWgYoSYqozM6rmsvsZvkPsVyVe",
        b"QmZRR1NLTyCzkv5noaXa1ujrRn14J4qQHVYf5P7jxWq49j",
        b"QmWWxNMmkUzRGdetQESvEzcur8Gte39WEiuv5nwp4z8rFo",
        b"QmTFL7ReSQtZJxymLu6ic1RTDVdNKCtrt1VGgNGZWK46x2",
        b"QmVBDZmnsrY7NUKtVewWrWdvBZ3BbF8Xheouzjo9GctC2V",
        b"QmenVkBZFRSHm9CtZQTLwk5zRCswo6tGtnmnEwkty7aSbL",
        b"QmX4XtN5VrCFq4x7DwRuy69AkD9MGT9CV2e7y71mpXidw6",
        b"QmZj62mmEn8rTjVmhKrR7gFvtQ98q8ssafNGRk8wwk6HM8",
        b"QmWEBK59hNc79wGjEzEkkYaQjSAGCVzAf1SRQBPsEV66D3",
        b"QmSZdAdQffF3WCM253p7vnefhiEnUcXUCo5miz4fZCUjmz",
        b"QmVEmD1mASPVPg339zduKw71frnkmiyshRLdWEzzht16se",
        b"QmPRJCnPD1EdYQ5bDPXL3hbw7vYdiBBpEaDrh2UaDhV7dn",
        b"QmSpUkE29cdgnd8kcSk2hT5j8M9QfLZx2HPh9sFcXkCTA5",
        b"QmUmbbhFyxJ5MVDXbv1VeGp1FPvASsFb2kwSa4M6ney9GQ",
        b"QmbjWc6uEcfvdVp6RkgDJSMW4RPLTC6KKt9GwehJmyRppn",
        b"QmWqMdkKWPxgQzgy4jYK6LrZWqR5M4wMwt2TTJmpxuWu7r",
        b"QmbviBT3tmCpXDcdXruUyGvW56wsBYDrXMwXFwPagDmk4j",
        b"QmNpEzwG5vV55K71MxHn2QjeGCN1sjrwaMMbwwePZZTdUE",
        b"QmTAamfkkFbyxuYJLjF4TMCP4J3yELEEZiA2Hiu2WrN7L9",
        b"QmSdHi3HscdZYbypD6q4At2itKLcMBnrDA5UfcSCEKxy4N",
        b"QmcrDuxioxmA7E5pogutpTZQgTLvUUXH4uzZ3hx6XbL8Ne",
        b"QmYaeRDTt16nU2CqoENSqZXt6kTRg5WTHVaMWWCLkFF74p",
        b"Qman3w6xfKKx4aL6d935TtZp7ZzPX6GHszV7Lp3cUaderM",
        b"QmSnxgYa61sunN9b8SyQW8ST1tXHtWUN1HS95A6cVKmfAk",
        b"QmbWthcxys3uECZBT5gHsCzVpNdCa8Ym16orzsoLCVN4Sc",
        b"QmRTP7kULc2J53htVFZRTfe6hbuyM4hjXE99UtHMQcScNn"
    ];

    fun is_valid_type_id(t: u8): bool {
        t == 1 || t == 58 || t == 60 || t == 61 || t == 62 || t == 63 || t == 64 || t == 65 || t == 66 || t == 67 ||
        t == 68 || t == 70 || t == 82 || t == 85 || t == 23 || t == 25 || t == 27 || t == 29 || t == 31 || t == 33 ||
        t == 35 || t == 37 || t == 39
    }

    fun get_special_index(t: u8): u64 {
        if (t == 1) 0 else if (t == 14) 1 else if (t == 17) 2 else if (t == 18) 3 else if (t == 19) 4
        else if (t == 22) 5 else if (t == 23) 6 else if (t == 24) 7 else if (t == 25) 8 else if (t == 26) 9
        else if (t == 27) 10 else if (t == 28) 11 else if (t == 29) 12 else if (t == 30) 13
        else if (t == 31) 14 else if (t == 32) 15 else if (t == 33) 16 else if (t == 34) 17
        else if (t == 35) 18 else if (t == 36) 19 else if (t == 37) 20 else if (t == 38) 21
        else if (t == 39) 22 else if (t == 40) 23 else if (t == 42) 24 else if (t == 46) 25
        else if (t == 54) 26 else if (t == 58) 27 else if (t == 59) 28 else if (t == 60) 29
        else if (t == 61) 30 else if (t == 62) 31 else if (t == 63) 32 else if (t == 64) 33
        else if (t == 65) 34 else if (t == 66) 35 else if (t == 67) 36 else if (t == 68) 37
        else if (t == 70) 38 else if (t == 82) 39 else if (t == 85) 40
        else abort EInvalidType
    }

    fun init(ctx: &mut TxContext) {
        transfer::share_object(Inventory { id: object::new(ctx), count: 0, paused: false });
        let admin_cap_1 = AdminCap { id: object::new(ctx) };
        let admin_cap_2 = AdminCap { id: object::new(ctx) };
        transfer::transfer(admin_cap_1, ADMIN_1);
        transfer::transfer(admin_cap_2, ADMIN_2);
    }

    #[allow(lint(self_transfer))]
    public fun mint(
        type_id_bytes: vector<u8>,
        inventory: &mut Inventory,
        treasury: &mut JXCTreasury,
        jxc_payment: Coin<JABLIXCOIN>,
        random: &Random,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(!inventory.paused, EPaused);
        assert!(vector::length(&type_id_bytes) == 1, EInvalidType);
        let type_id = *vector::borrow(&type_id_bytes, 0);
        assert!(is_valid_type_id(type_id), EInvalidType);
        assert!(inventory.count < MAX_SUPPLY, EMaxSupplyReached);

        take_all_payment(jxc_payment, COST_MINT_JXC, treasury, clock, ctx);

        inventory.count = inventory.count + 1;

        let name = get_name_for_type(type_id as u64);
        let idx = get_special_index(type_id);
        assert!(idx < vector::length(&METADATA_CIDS_SPECIAL), EInvalidType);
        let cid_bytes = *vector::borrow(&METADATA_CIDS_SPECIAL, idx);
        let mut ipfs_url = string::utf8(b"https://ipfs.io/ipfs/");
        string::append_utf8(&mut ipfs_url, cid_bytes);
        let url = url::new_unsafe_from_bytes(*string::as_bytes(&ipfs_url));

        let (hp, energy, speed, attack, defense) = get_stats_for_type(type_id as u64);
        let elements = get_elements_for_type(type_id as u64);

        let mut gen = random::new_generator(random, ctx);
        let cards = assign_cards(&elements, &mut gen);

        let description = utf8(b"created by drariux.network, free to market.");

        let nft = JablixSpecial {
            id: object::new(ctx),
            name,
            url,
            hp,
            energy,
            speed,
            attack,
            defense,
            elements,
            cards,
            phase: 1,
            type_id,
            description,
        };

        event::emit(JablixMinted {
            id: object::uid_to_inner(&nft.id),
            owner: tx_context::sender(ctx),
            type_id,
            name,
            price_paid: COST_MINT_JXC,
            timestamp: clock::timestamp_ms(clock)
        });

        transfer::public_transfer(nft, tx_context::sender(ctx));
    }

    #[allow(lint(self_transfer))]
    public fun evolve(
        jablix: &mut JablixSpecial,
        treasury: &mut JXCTreasury,
        jxc_payment: Coin<JABLIXCOIN>,
        random: &Random,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(jablix.phase < MAX_PHASE, EInvalidPhase);
        let next_type_id = get_evolution_target(jablix.type_id);
        assert!(next_type_id != 0, EInvalidPhase);

        take_all_payment(jxc_payment, COST_EVOLUTION_JXC, treasury, clock, ctx);

        let old_type_id = jablix.type_id;
        jablix.type_id = next_type_id;

        let (hp, energy, speed, attack, defense) = get_stats_for_type(next_type_id as u64);
        let elements = get_elements_for_type(next_type_id as u64);
        let name = get_name_for_type(next_type_id as u64);

        jablix.name = name;
        jablix.hp = hp;
        jablix.energy = energy;
        jablix.speed = speed;
        jablix.attack = attack;
        jablix.defense = defense;
        jablix.elements = elements;

        let idx = get_special_index(next_type_id);
        assert!(idx < vector::length(&METADATA_CIDS_SPECIAL), EInvalidType);
        let cid_bytes = *vector::borrow(&METADATA_CIDS_SPECIAL, idx);
        let mut ipfs_url = string::utf8(b"https://ipfs.io/ipfs/");
        string::append_utf8(&mut ipfs_url, cid_bytes);
        jablix.url = url::new_unsafe_from_bytes(*string::as_bytes(&ipfs_url));

        jablix.phase = jablix.phase + 1;

        event::emit(JablixEvolved {
            old_type_id,
            new_type_id: next_type_id,
            owner: tx_context::sender(ctx),
            cost: COST_EVOLUTION_JXC,
            timestamp: clock::timestamp_ms(clock)
        });
    }

    public fun pause_mint(_: &AdminCap, inventory: &mut Inventory, clock: &Clock, ctx: &mut TxContext) {
        inventory.paused = true;
        event::emit(MintPaused {
            admin: tx_context::sender(ctx),
            timestamp: clock::timestamp_ms(clock),
        });
    }

    public fun resume_mint(_: &AdminCap, inventory: &mut Inventory, clock: &Clock, ctx: &mut TxContext) {
        inventory.paused = false;
        event::emit(MintResumed {
            admin: tx_context::sender(ctx),
            timestamp: clock::timestamp_ms(clock),
        });
    }

    #[allow(lint(self_transfer))]
    fun take_all_payment(
        mut payment: Coin<JABLIXCOIN>,
        expected_cost: u64,
        treasury: &mut JXCTreasury,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let paid = coin::value(&payment);
        assert!(paid >= expected_cost, ENotEnoughCoins);

        if (paid == expected_cost) {
            burn(payment, treasury, clock, ctx);
        } else {
            let cost_payment = coin::split(&mut payment, expected_cost, ctx);
            burn(cost_payment, treasury, clock, ctx);

            let change = coin::value(&payment);
            if (change > 0) {
                transfer::public_transfer(payment, tx_context::sender(ctx));
            } else {
                let empty_coin = coin::from_balance(coin::into_balance(payment), ctx);
                burn(empty_coin, treasury, clock, ctx);
            }
        }
    }

    // Función auxiliar para barajar un vector (Fisher-Yates shuffle)
    fun shuffle_vector<T>(vec: &mut vector<T>, gen: &mut random::RandomGenerator) {
        let len = vector::length(vec);
        if (len <= 1) return;

        let mut i = len - 1;
        while (i > 0) {
            let j = random::generate_u64_in_range(gen, 0, i);
            vector::swap(vec, i, j);
            i = i - 1;
        };
    }

    fun assign_cards(elements: &vector<String>, gen: &mut random::RandomGenerator): vector<Card> {
        let mut cards = vector[];
        let len = vector::length(elements);
        if (len == 0) return cards;

        let cards_per = if (len == 1) 4 else 2;

        let mut i: u64 = 0;
        while (i < len) {
            let elem = *vector::borrow(elements, i);
            let pool = get_cards_for_element(elem);
            let pool_len = vector::length(&pool);
            if (pool_len == 0) { i = i + 1; continue };

            // Copia del pool
            let mut pool_copy = pool;

            // Barajamos la copia
            shuffle_vector(&mut pool_copy, gen);

            // Tomamos las primeras cards_per (garantiza no repeticiones)
            let mut j: u64 = 0;
            while (j < cards_per && j < pool_len) {
                vector::push_back(&mut cards, *vector::borrow(&pool_copy, j));
                j = j + 1;
            };

            i = i + 1;
        };

        cards
    }

    fun get_evolution_target(type_id: u8): u8 {
        if (type_id == 23) 24 else if (type_id == 25) 26 else if (type_id == 27) 28 else if (type_id == 29) 30
        else if (type_id == 31) 32 else if (type_id == 33) 34 else if (type_id == 35) 36 else if (type_id == 37) 38
        else if (type_id == 39) 40 else if (type_id == 58) 59 else if (type_id == 60) 14 else if (type_id == 61) 17
        else if (type_id == 62) 18 else if (type_id == 63) 42 else if (type_id == 64) 54 else if (type_id == 65) 22
        else if (type_id == 66) 46 else if (type_id == 67) 19 else 0
    }

    fun get_elements_for_type(type_id: u64): vector<String> {
        if (type_id == 23 || type_id == 24) { vector[utf8(b"Exrix"), utf8(b"Dark")] }
        else if (type_id == 25 || type_id == 26) { vector[utf8(b"Exrix"), utf8(b"Dragon")] }
        else if (type_id == 27 || type_id == 28) { vector[utf8(b"Exrix"), utf8(b"Earth")] }
        else if (type_id == 29 || type_id == 30) { vector[utf8(b"Exrix"), utf8(b"Electric")] }
        else if (type_id == 31 || type_id == 32) { vector[utf8(b"Exrix"), utf8(b"Fire")] }
        else if (type_id == 33 || type_id == 34) { vector[utf8(b"Exrix"), utf8(b"Ice")] }
        else if (type_id == 35 || type_id == 36) { vector[utf8(b"Exrix"), utf8(b"Plant")] }
        else if (type_id == 37 || type_id == 38) { vector[utf8(b"Exrix"), utf8(b"Water")] }
        else if (type_id == 39 || type_id == 40) { vector[utf8(b"Exrix"), utf8(b"Wind")] }
        else if (type_id == 1) { vector[utf8(b"Dragon")] }
        else if (type_id == 14 || type_id == 60) { vector[utf8(b"Dragon"), utf8(b"Dark")] }
        else if (type_id == 17 || type_id == 61) { vector[utf8(b"Dragon"), utf8(b"Earth")] }
        else if (type_id == 18 || type_id == 62) { vector[utf8(b"Dragon"), utf8(b"Electric")] }
        else if (type_id == 19 || type_id == 67) { vector[utf8(b"Dragon"), utf8(b"Cosmic")] }
        else if (type_id == 22 || type_id == 65) { vector[utf8(b"Dragon"), utf8(b"Plant")] }
        else if (type_id == 42 || type_id == 63) { vector[utf8(b"Dragon"), utf8(b"Fire")] }
        else if (type_id == 46 || type_id == 66) { vector[utf8(b"Dragon"), utf8(b"Wind")] }
        else if (type_id == 54 || type_id == 64) { vector[utf8(b"Dragon"), utf8(b"Ice")] }
        else if (type_id == 59 || type_id == 58) { vector[utf8(b"Dragon"), utf8(b"Water")] }
        else if (type_id == 68 || type_id == 70 || type_id == 82 || type_id == 85) { vector[utf8(b"Cosmic")] }
        else { vector[utf8(b"Dragon")] }
    }

    fun get_name_for_type(type_id: u64): String {
        if (type_id == 23) { utf8(b"Exrix Dark") }
        else if (type_id == 24) { utf8(b"Exrix Dark Evo") }
        else if (type_id == 25) { utf8(b"Exrix Dragon") }
        else if (type_id == 26) { utf8(b"Exrix Dragon Evo") }
        else if (type_id == 27) { utf8(b"Exrix Earth") }
        else if (type_id == 28) { utf8(b"Exrix Earth Evo") }
        else if (type_id == 29) { utf8(b"Exrix Electric") }
        else if (type_id == 30) { utf8(b"Exrix Electric Evo") }
        else if (type_id == 31) { utf8(b"Exrix Fire") }
        else if (type_id == 32) { utf8(b"Exrix Fire Evo") }
        else if (type_id == 33) { utf8(b"Exrix Ice") }
        else if (type_id == 34) { utf8(b"Exrix Ice Evo") }
        else if (type_id == 35) { utf8(b"Exrix Plant") }
        else if (type_id == 36) { utf8(b"Exrix Plant Evo") }
        else if (type_id == 37) { utf8(b"Exrix Water") }
        else if (type_id == 38) { utf8(b"Exrix Water Evo") }
        else if (type_id == 39) { utf8(b"Exrix Wind") }
        else if (type_id == 40) { utf8(b"Exrix Wind Evo") }
        else if (type_id == 1) { utf8(b"Pure Dragon") }
        else if (type_id == 14) { utf8(b"Dark Dragon") }
        else if (type_id == 17) { utf8(b"Earth Dragon") }
        else if (type_id == 18) { utf8(b"Electric Dragon") }
        else if (type_id == 19) { utf8(b"Dragon Cosmic") }
        else if (type_id == 22) { utf8(b"Plant Dragon") }
        else if (type_id == 42) { utf8(b"Fire Dragon") }
        else if (type_id == 46) { utf8(b"Wind Dragon") }
        else if (type_id == 54) { utf8(b"Ice Dragon") }
        else if (type_id == 58) { utf8(b"Minidragon Aqua") }
        else if (type_id == 59) { utf8(b"Water Dragon") }
        else if (type_id == 60) { utf8(b"Minidragon Dark") }
        else if (type_id == 61) { utf8(b"Minidragon Earth") }
        else if (type_id == 62) { utf8(b"Minidragon Electric") }
        else if (type_id == 63) { utf8(b"Minidragon Fire") }
        else if (type_id == 64) { utf8(b"Minidragon Ice") }
        else if (type_id == 65) { utf8(b"Minidragon Plant") }
        else if (type_id == 66) { utf8(b"Minidragon Wind") }
        else if (type_id == 67) { utf8(b"Minidragon Cosmic") }
        else if (type_id == 68) { utf8(b"Nebula Blue") }
        else if (type_id == 70) { utf8(b"Nova Violet") }
        else if (type_id == 82) { utf8(b"Orbit Sky") }
        else if (type_id == 85) { utf8(b"Starlight Pink") }
        else { utf8(b"Unknown") }
    }

    fun get_stats_for_type(type_id: u64): (u64, u64, u64, u64, u64) {
        if (type_id == 1) { (120, 120, 120, 130, 120) }
        else if (type_id == 14) { (125, 115, 110, 120, 110) }
        else if (type_id == 17) { (125, 115, 110, 110, 130) }
        else if (type_id == 18) { (110, 130, 120, 115, 100) }
        else if (type_id == 19) { (115, 120, 115, 120, 110) }
        else if (type_id == 22) { (130, 110, 105, 115, 115) }
        else if (type_id == 42) { (125, 110, 100, 130, 110) }
        else if (type_id == 46) { (125, 110, 130, 115, 100) }
        else if (type_id == 54) { (110, 120, 100, 110, 120) }
        else if (type_id == 59) { (115, 120, 110, 115, 110) }
        else if (type_id == 58) { (70, 75, 70, 80, 70) }
        else if (type_id == 60) { (70, 75, 70, 80, 70) }
        else if (type_id == 61) { (70, 75, 70, 70, 90) }
        else if (type_id == 62) { (70, 90, 80, 75, 60) }
        else if (type_id == 63) { (70, 75, 60, 90, 70) }
        else if (type_id == 64) { (70, 80, 60, 70, 80) }
        else if (type_id == 65) { (75, 70, 65, 75, 75) }
        else if (type_id == 66) { (70, 70, 90, 75, 60) }
        else if (type_id == 67) { (70, 75, 70, 80, 70) }
        else if (type_id == 23) { (75, 105, 90, 110, 90) }
        else if (type_id == 24) { (99, 137, 117, 143, 117) }
        else if (type_id == 25) { (90, 100, 95, 105, 95) }
        else if (type_id == 26) { (119, 130, 124, 137, 124) }
        else if (type_id == 27) { (85, 95, 80, 100, 110) }
        else if (type_id == 28) { (112, 124, 104, 130, 143) }
        else if (type_id == 29) { (85, 105, 100, 100, 80) }
        else if (type_id == 30) { (112, 137, 130, 130, 104) }
        else if (type_id == 31) { (75, 95, 90, 110, 90) }
        else if (type_id == 32) { (99, 124, 117, 143, 117) }
        else if (type_id == 33) { (85, 95, 70, 100, 110) }
        else if (type_id == 34) { (112, 124, 91, 130, 143) }
        else if (type_id == 35) { (105, 95, 90, 80, 90) }
        else if (type_id == 36) { (138, 124, 117, 104, 117) }
        else if (type_id == 37) { (85, 95, 90, 100, 90) }
        else if (type_id == 38) { (112, 124, 117, 130, 117) }
        else if (type_id == 39) { (85, 95, 110, 100, 70) }
        else if (type_id == 40) { (112, 124, 143, 130, 91) }
        else if (type_id == 68 || type_id == 70 || type_id == 82 || type_id == 85) { (120, 120, 120, 130, 120) }
        else { (80, 80, 80, 80, 80) }
    }

    public fun card_name(j: &JablixSpecial, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *name(card)
    }

    public fun card_element(j: &JablixSpecial, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *element(card)
    }

    public fun card_type(j: &JablixSpecial, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *type_(card)
    }

    public fun card_energy_cost(j: &JablixSpecial, index: u64): u64 {
        let card = vector::borrow(&j.cards, index);
        energy_cost(card)
    }

    public fun card_effect(j: &JablixSpecial, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *effect(card)
    }

    public fun card_damage(j: &JablixSpecial, index: u64): u64 {
        let card = vector::borrow(&j.cards, index);
        damage(card)
    }

    public fun cards_length(j: &JablixSpecial): u64 {
        vector::length(&j.cards)
    }

    public fun get_elements(j: &JablixSpecial): &vector<String> { &j.elements }

    public fun get_phase(j: &JablixSpecial): u8 { j.phase }

    public fun get_type_id(j: &JablixSpecial): u8 { j.type_id }

    public fun description(j: &JablixSpecial): &String { &j.description }

    public fun get_full_info(j: &JablixSpecial): (String, u64, u64, u64, u64, u64, u8, u8, String) {
        (
            j.name,
            j.hp,
            j.energy,
            j.speed,
            j.attack,
            j.defense,
            j.phase,
            j.type_id,
            j.description
        )
    }
}