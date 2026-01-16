#[allow(duplicate_alias, unused_use, implicit_const_copy, unused_variable, unused_const, unused_function, lint(custom_state_change), lint(public_random))]
module jablixnft::jablix_elemental {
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

    const COST_MINT_JXC: u64 = 1000000000000; // 1000 JXC (9 decimales)
    const COST_EVOLUTION_JXC: u64 = 1500000000000; // 1500 JXC (9 decimales)
    const MAX_SUPPLY: u64 = 90000000;
    const MAX_PHASE: u8 = 3;

    const ADMIN_1: address = @0x554a2392980b0c3e4111c9a0e8897e632d41847d04cbd41f9e081e49ba2eb04a;
    const ADMIN_2: address = @0x9e7aaf5f56ae094eadf9ca7f2856f533bcbf12fcc9bb9578e43ca770599a5dce;

    public struct Inventory has key { id: UID, count: u64, paused: bool }
    public struct AdminCap has key { id: UID }
    public struct JablixElemental has key, store {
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
        timestamp: u64
    }
    public struct MintResumed has copy, drop {
        admin: address,
        timestamp: u64
    }
    const METADATA_CIDS_ELEMENTAL: vector<vector<u8>> = vector[
        b"QmRBJKDhg4JtgyYxLqXfGnZigzGrNzVhB7HvipHRs1S7Wg",
        b"QmaP7ukHbeKn88FdovZhFP6tA4SE6GpdKXD8hmBVC6z71X",
        b"QmWy9PUykBCcFfFWJqHz5UnoysGVCsAEFGuw35Tsvh7NiD",
        b"QmPzTUxAXr4wxTn1By1maupRKN9B14JnWeTmNn6zPo8LoY",
        b"Qmc4NSPs2HWF5GwpeGJSYUAFqFEf2xDBBHQAhX1sfZwfNn",
        b"QmWZjABBC1vBEXEsQD46o2RtgKfXNpGRzdSywFtJ3FHeUL",
        b"QmaFJe61Z898sijUriXit18q5To6WoRtv4aMRCJnJUSNcW",
        b"Qmcm7v3mqbfyZSmH7RE1Tz1jvToCPrgxPrN819Pjkw78v2",
        b"QmeTESrL9oWd6VpA5Tq7zQzso6VQuhyGB7NyPr2HKGBLQU",
        b"QmNc86XwBPuWv5FirPqQxjQER15xubQ79bC2GANBQEuLxy",
        b"QmUMiaC2mixooCwhL8WMFejxjLhFst4kW2fEcCeWLKveAP",
        b"QmPTW9TvU6RD1aiFvbcpmxe3hrYkB4z8dJh8qG1ub4Es11",
        b"Qma9GZriKJxGkVU9DG5jusuJDtqhRtWg92a7jxK8CpyC7D",
        b"Qmd5dWSr3s5M2it6BB2MBdGZqgCXyaSdzd1KN8KYDMdcBt",
        b"QmaPowUY41J7p3P85kuuR78pxGcDtip4HK6PS8Udz2tBT5",
        b"QmZMte99mctVVtvx8zEa8rGrVY1KJXqmndwQxkpVdfT42J",
        b"QmedVE4WtjqKhY4uNPLj4wpdTYsJpjsyAWWLCJ2pLAQ7QW",
        b"QmNuHyKmkR1igFKuEHqVC3d11vhKxaQ7DbYErDSApxNKLz",
        b"QmUo5WnWpsxooWsrYdtiLChpAotYmWs65C2q7jtoW3kfU3",
        b"QmY7V9HWKEJbxRjiicqWYCktoX881rFnDmopMhmJHXKc7w",
        b"Qmaod6a3FttbMmmcGrnmn3wWHtpc7qNq89X3FL9ZuVqzM3",
        b"Qmdvw1drCMhhFZjuHdy8zh8WYB8uJDn63JkVLuKW94C5gn",
        b"QmQ8HkDcy77drznWyRtbA7AqomwX3fCfoFp1ToEbojktoK",
        b"QmUcp6pjtuJuGQQyiGvJmKrekLjDR9YtCourfuF74TqUcR",
        b"QmZHBpveRQXE3Lp6tWksDDswCVBx6DPhc5cxXDQxQdfb8n",
        b"QmPzAE7a9b6ZknHYuRkgGZQvBfJEKo9tpWgHtAFQXfgVjV",
        b"QmYr1Z2dFd8tuhatie7erTpkHRBqyCWHBGn9rHrwUuKxcP",
        b"QmTLgTMEeFTV6cmWxVnk3ZsUk6ak7at5K8tX7tBUJ76mmc",
        b"QmcyACFBZcw5BEaZqpVjXtq6raxJULJoXGEmPC6mZxCrGm",
        b"QmVWNR75F2HAJocZse9W76g7auLcEiFNZdhJ9GJTopCKFX",
        b"QmRo2o1bMjdficpWNsmSMSbFQcABCTrmMoqArNb24G4nzp",
        b"QmWEj51MZPL2wSfYvZJet72pVGnsBzU4KqVQYyaCmmYdE4",
        b"QmNiD2PYPKyvRWrUdLGSEdoe72twdYbi7mb8nWfxv35LE3",
        b"QmaBHiFjEctSyKzurhbtAFtokPipXwMmTbJVqnzAYLe1H2",
        b"QmeJrDE2P4Voabmf9nBSHVJixmHKJmvWktYgVzCFpQVcgm",
        b"QmUa4j3nzeb49gEPyxeL6beReRAubShFf3zBoEPnF1avwF",
        b"QmcKpSwiEQWaCTgjcSwCC34jo8XpxBLWU3Wmk24pSmWHu8",
        b"QmZqacTnDVMw95bcPzYUzXwapGyBurvaj1QT7FAvFaz9jJ",
        b"QmZ7KoqH1uXhg2WuuHijrjPP7F9ahz8coFYVrA9eM8h2Lb",
        b"QmfRr929cumRWmm8QaEqprJWfrdzDquWbnh8UsJ9a2e8FH",
        b"QmUFCwHxHMt2DQ7Bt1xmyNY5Z7FYnsihY8QhK8hktQ3Tbc",
        b"QmW2dAkZ42C9pHiiY2PuKW2WzUJcGae9LjWwrapLDZuKdq",
        b"QmRUnD4ZnQnqM64ozE8LdmTQigb9Yj55kVtxtYevti5uNQ",
        b"QmSdCjyHymJ7H5GAaQ3C7AXqx6hSENUVzeV9NJMWiXFijj",
        b"QmQzjbrp1BbEZy512947jv94YVvcznrrLad1nKZFxCzGRX",
        b"QmSYq7Fuy79bpLxjqj77f5nVvytHcdk2cM59zDtkTokkTZ",
        b"QmNbHxbJjD15zAiRF2gcKzAuHoesANvSZrkTJuYCs1gU7u",
        b"QmdHkzsWgTihTcVsbPG23iH4swdGUr6gzym2FMJstQ3sQX",
        b"QmXjrqTAVUkd7vprg7DPaRrSMmsqdCr96TrHzTbt9K7BWk",
        b"QmTe7DYNssktTZyAiLAe7aM3JQQNPttYAMSZrwXj48pce6",
        b"Qme83pVvjLbgB9EDbgK9AUZzwMzLg9649fBgfzFgqRjbJN"
    ];

    fun is_valid_type_id(t: u8): bool {
        t >= 1 && t <= 95 && (
            t == 2 || t == 3 || t == 5 || t == 7 || t == 11 || t == 12 || t == 16 || t == 19 || t == 21 || t == 41 || t == 43 || t == 44 ||
            t == 50 || t == 51 || t == 52 || t == 53 || t == 57 || t == 67 || t == 69 || t == 73 || t == 75 || t == 77 || t == 78 ||
            t == 83 || t == 86 || t == 93 || t == 95
        )
    }

    fun get_elemental_index(t: u8): u64 {
        if (t == 1) 0 else if (t == 2) 1 else if (t == 3) 2 else if (t == 4) 3 else if (t == 5) 4
        else if (t == 6) 5 else if (t == 7) 6 else if (t == 8) 7 else if (t == 9) 8
        else if (t == 10) 9 else if (t == 11) 10 else if (t == 12) 11 else if (t == 13) 12
        else if (t == 16) 13 else if (t == 19) 14 else if (t == 20) 15 else if (t == 21) 16
        else if (t == 41) 17 else if (t == 43) 18 else if (t == 44) 19 else if (t == 45) 20
        else if (t == 48) 21 else if (t == 49) 22 else if (t == 50) 23 else if (t == 51) 24
        else if (t == 52) 25 else if (t == 53) 26
        else if (t == 55) 27 else if (t == 57) 28 else if (t == 67) 29 else if (t == 69) 30
        else if (t == 71) 31 else if (t == 73) 32 else if (t == 75) 33 else if (t == 76) 34
        else if (t == 77) 35 else if (t == 78) 36 else if (t == 79) 37 else if (t == 80) 38
        else if (t == 81) 39 else if (t == 83) 40 else if (t == 84) 41 else if (t == 86) 42
        else if (t == 88) 43 else if (t == 89) 44 else if (t == 90) 45 else if (t == 91) 46
        else if (t == 92) 47 else if (t == 93) 48 else if (t == 94) 49 else if (t == 95) 50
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
        let idx = get_elemental_index(type_id);
        assert!(idx < vector::length(&METADATA_CIDS_ELEMENTAL), EInvalidType);
        let cid_bytes = *vector::borrow(&METADATA_CIDS_ELEMENTAL, idx);
        let mut ipfs_url = string::utf8(b"https://ipfs.io/ipfs/");
        string::append_utf8(&mut ipfs_url, cid_bytes);
        let url = url::new_unsafe_from_bytes(*string::as_bytes(&ipfs_url));

        let (hp, energy, speed, attack, defense) = get_stats_for_type(type_id as u64);
        let elements = get_elements_for_type(type_id as u64);

        let mut gen = random::new_generator(random, ctx);
        let cards = assign_cards(&elements, &mut gen);

        let description = utf8(b"created by drariux.network, free to market.");

        let nft = JablixElemental {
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
        jablix: &mut JablixElemental,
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

        let idx = get_elemental_index(next_type_id);
        assert!(idx < vector::length(&METADATA_CIDS_ELEMENTAL), EInvalidType);
        let cid_bytes = *vector::borrow(&METADATA_CIDS_ELEMENTAL, idx);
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
        if (type_id == 3) 1 else if (type_id == 77) 84 else if (type_id == 84) 80 else if (type_id == 21) 48 else if (type_id == 48) 49
        else if (type_id == 7) 8 else if (type_id == 57) 91 else if (type_id == 91) 92
        else if (type_id == 83) 88 else if (type_id == 2) 71 else if (type_id == 5) 69
        else if (type_id == 69) 13 else if (type_id == 78) 79 else if (type_id == 16) 89
        else if (type_id == 89) 90 else if (type_id == 93) 9 else if (type_id == 43) 6 else if (type_id == 6) 76
        else if (type_id == 19) 20 else if (type_id == 52) 4 else if (type_id == 4) 81 else if (type_id == 95) 94
        else if (type_id == 44) 45 else if (type_id == 45) 55 else if (type_id == 11) 10 else 0
    }

    fun get_elements_for_type(type_id: u64): vector<String> {
        if (type_id == 1) { vector[utf8(b"Wind")] }
        else if (type_id == 2) { vector[utf8(b"Electric")] }
        else if (type_id == 3) { vector[utf8(b"Wind")] }
        else if (type_id == 4) { vector[utf8(b"Wind")] }
        else if (type_id == 5) { vector[utf8(b"Dark")] }
        else if (type_id == 6) { vector[utf8(b"Fire")] }
        else if (type_id == 7 || type_id == 8) { vector[utf8(b"Earth"), utf8(b"Ice")] }
        else if (type_id == 9) { vector[utf8(b"Water")] }
        else if (type_id == 10 || type_id == 11) { vector[utf8(b"Ice"), utf8(b"Wind")] }
        else if (type_id == 12 || type_id == 13) { vector[utf8(b"Dark")] }
        else if (type_id == 16) { vector[utf8(b"Water")] }
        else if (type_id == 19 || type_id == 20) { vector[utf8(b"Fire")] }
        else if (type_id == 21) { vector[utf8(b"Earth")] }
        else if (type_id == 41) { vector[utf8(b"Fire"), utf8(b"Earth")] }
        else if (type_id == 43) { vector[utf8(b"Fire")] }
        else if (type_id == 44 || type_id == 45) { vector[utf8(b"Ice")] }
        else if (type_id == 48 || type_id == 49) { vector[utf8(b"Earth")] }
        else if (type_id == 50) { vector[utf8(b"Plant"), utf8(b"Water")] }
        else if (type_id == 51) { vector[utf8(b"Plant")] }
        else if (type_id == 52) { vector[utf8(b"Wind")] }
        else if (type_id == 53) { vector[utf8(b"Water"), utf8(b"Wind")] }
        else if (type_id == 55) { vector[utf8(b"Ice")] }
        else if (type_id == 57) { vector[utf8(b"Electric")] }
        else if (type_id == 67) { vector[utf8(b"Water"), utf8(b"Earth")] }
        else if (type_id == 69) { vector[utf8(b"Dark")] }
        else if (type_id == 71) { vector[utf8(b"Electric")] }
        else if (type_id == 73) { vector[utf8(b"Fire"), utf8(b"Dark")] }
        else if (type_id == 75) { vector[utf8(b"Earth")] }
        else if (type_id == 76) { vector[utf8(b"Fire")] }
        else if (type_id == 77) { vector[utf8(b"Plant")] }
        else if (type_id == 78 || type_id == 79) { vector[utf8(b"Dark")] }
        else if (type_id == 80) { vector[utf8(b"Plant")] }
        else if (type_id == 81) { vector[utf8(b"Wind")] }
        else if (type_id == 83) { vector[utf8(b"Electric")] }
        else if (type_id == 84) { vector[utf8(b"Plant")] }
        else if (type_id == 86) { vector[utf8(b"Earth")] }
        else if (type_id == 88) { vector[utf8(b"Electric")] }
        else if (type_id == 89 || type_id == 90) { vector[utf8(b"Water")] }
        else if (type_id == 91) { vector[utf8(b"Electric")] }
        else if (type_id == 92) { vector[utf8(b"Electric")] }
        else if (type_id == 93) { vector[utf8(b"Water")] }
        else if (type_id == 94) { vector[utf8(b"Wind")] }
        else { vector[utf8(b"Wind")] }
    }

    fun get_name_for_type(type_id: u64): String {
        if (type_id == 1) { utf8(b"Aeronaut") }
        else if (type_id == 2) { utf8(b"Amperx") }
        else if (type_id == 3) { utf8(b"Aixer") }
        else if (type_id == 4) { utf8(b"Cyclon") }
        else if (type_id == 5) { utf8(b"Blackix") }
        else if (type_id == 6) { utf8(b"Cinder") }
        else if (type_id == 7) { utf8(b"Coldrert") }
        else if (type_id == 8) { utf8(b"Coldruck") }
        else if (type_id == 9) { utf8(b"Wotarix") }
        else if (type_id == 10) { utf8(b"Cryomancer") }
        else if (type_id == 11) { utf8(b"Culdrex") }
        else if (type_id == 12) { utf8(b"Darklack") }
        else if (type_id == 13) { utf8(b"Darklix") }
        else if (type_id == 16) { utf8(b"Droplet") }
        else if (type_id == 19) { utf8(b"Ember") }
        else if (type_id == 20) { utf8(b"Emberix") }
        else if (type_id == 21) { utf8(b"Ertlix") }
        else if (type_id == 41) { utf8(b"Filprex") }
        else if (type_id == 43) { utf8(b"Firexir") }
        else if (type_id == 44) { utf8(b"Flurry") }
        else if (type_id == 45) { utf8(b"Frostbite") }
        else if (type_id == 48) { utf8(b"Golemheart") }
        else if (type_id == 49) { utf8(b"Golix") }
        else if (type_id == 50) { utf8(b"Grixer") }
        else if (type_id == 51) { utf8(b"Grixfox") }
        else if (type_id == 52) { utf8(b"Gust") }
        else if (type_id == 53) { utf8(b"Hydroknight") }
        else if (type_id == 55) { utf8(b"Icertrix") }
        else if (type_id == 57) { utf8(b"Jolt") }
        else if (type_id == 67) { utf8(b"Mosslin") }
        else if (type_id == 69) { utf8(b"Nightprowler") }
        else if (type_id == 71) { utf8(b"Ohmspark") }
        else if (type_id == 73) { utf8(b"Pyravenger") }
        else if (type_id == 75) { utf8(b"Rockrin") }
        else if (type_id == 76) { utf8(b"Scorch") }
        else if (type_id == 77) { utf8(b"Seedling") }
        else if (type_id == 78) { utf8(b"Shade") }
        else if (type_id == 79) { utf8(b"Shadix") }
        else if (type_id == 80) { utf8(b"Siexgaguar") }
        else if (type_id == 81) { utf8(b"Skirx") }
        else if (type_id == 83) { utf8(b"Sparkle") }
        else if (type_id == 84) { utf8(b"Sproutguard") }
        else if (type_id == 86) { utf8(b"Stonefox") }
        else if (type_id == 88) { utf8(b"Tesliux") }
        else if (type_id == 89) { utf8(b"Torrent") }
        else if (type_id == 90) { utf8(b"Tsiux") }
        else if (type_id == 91) { utf8(b"Voltfang") }
        else if (type_id == 92) { utf8(b"Voltrix") }
        else if (type_id == 93) { utf8(b"Watlix") }
        else if (type_id == 94) { utf8(b"Winderix") }
        else { utf8(b"Zephir") }
    }

    fun get_stats_for_type(type_id: u64): (u64, u64, u64, u64, u64) {
        if (type_id == 1) { (96, 100, 111, 112, 89) }
        else if (type_id == 2) { (80, 110, 100, 115, 75) }
        else if (type_id == 3) { (80, 75, 90, 85, 70) }
        else if (type_id == 4) { (96, 90, 108, 102, 84) }
        else if (type_id == 5) { (80, 80, 75, 90, 80) }
        else if (type_id == 6) { (90, 102, 78, 120, 84) }
        else if (type_id == 7) { (100, 112, 70, 90, 110) }
        else if (type_id == 8) { (120, 134, 84, 108, 132) }
        else if (type_id == 9) { (148, 108, 124, 126, 102) }
        else if (type_id == 10) { (108, 102, 90, 102, 124) }
        else if (type_id == 11) { (90, 85, 75, 85, 95) }
        else if (type_id == 12) { (120, 112, 70, 115, 130) }
        else if (type_id == 13) { (104, 104, 98, 117, 104) }
        else if (type_id == 16) { (90, 80, 70, 80, 85) }
        else if (type_id == 19) { (80, 90, 70, 105, 70) }
        else if (type_id == 20) { (96, 108, 94, 126, 84) }
        else if (type_id == 21) { (90, 70, 70, 75, 95) }
        else if (type_id == 41) { (95, 85, 70, 125, 110) }
        else if (type_id == 43) { (75, 85, 65, 100, 70) }
        else if (type_id == 44) { (85, 80, 75, 80, 90) }
        else if (type_id == 45) { (102, 96, 90, 96, 108) }
        else if (type_id == 48) { (108, 84, 84, 90, 114) }
        else if (type_id == 49) { (117, 91, 91, 98, 134) }
        else if (type_id == 50) { (140, 119, 70, 120, 120) }
        else if (type_id == 51) { (150, 119, 65, 110, 130) }
        else if (type_id == 52) { (80, 75, 90, 85, 70) }
        else if (type_id == 53) { (145, 120, 80, 105, 120) }
        else if (type_id == 55) { (111, 104, 98, 104, 117) }
        else if (type_id == 57) { (70, 90, 85, 95, 70) }
        else if (type_id == 67) { (105, 75, 75, 85, 125) }
        else if (type_id == 69) { (96, 96, 90, 108, 96) }
        else if (type_id == 71) { (96, 132, 120, 138, 90) }
        else if (type_id == 73) { (120, 105, 100, 130, 95) }
        else if (type_id == 75) { (120, 98, 55, 90, 130) }
        else if (type_id == 76) { (98, 111, 85, 140, 91) }
        else if (type_id == 77) { (85, 70, 65, 80, 90) }
        else if (type_id == 78) { (80, 75, 75, 90, 80) }
        else if (type_id == 79) { (96, 100, 90, 108, 96) }
        else if (type_id == 80) { (125, 106, 108, 124, 144) }
        else if (type_id == 81) { (104, 98, 117, 111, 91) }
        else if (type_id == 83) { (75, 95, 90, 100, 70) }
        else if (type_id == 84) { (102, 84, 78, 96, 108) }
        else if (type_id == 86) { (85, 115, 110, 120, 75) }
        else if (type_id == 88) { (90, 114, 113, 120, 89) }
        else if (type_id == 89) { (107, 96, 84, 96, 102) }
        else if (type_id == 90) { (116, 104, 111, 104, 111) }
        else if (type_id == 91) { (84, 108, 102, 114, 84) }
        else if (type_id == 92) { (91, 117, 144, 123, 91) }
        else if (type_id == 93) { (120, 90, 120, 105, 85) }
        else if (type_id == 94) { (108, 90, 114, 108, 90) }
        else { (90, 75, 95, 90, 75) }
    }

    public fun card_name(j: &JablixElemental, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *name(card)
    }

    public fun card_element(j: &JablixElemental, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *element(card)
    }

    public fun card_type(j: &JablixElemental, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *type_(card)
    }

    public fun card_energy_cost(j: &JablixElemental, index: u64): u64 {
        let card = vector::borrow(&j.cards, index);
        energy_cost(card)
    }

    public fun card_effect(j: &JablixElemental, index: u64): String {
        let card = vector::borrow(&j.cards, index);
        *effect(card)
    }

    public fun card_damage(j: &JablixElemental, index: u64): u64 {
        let card = vector::borrow(&j.cards, index);
        damage(card)
    }

    public fun cards_length(j: &JablixElemental): u64 {
        vector::length(&j.cards)
    }

    public fun get_elements(j: &JablixElemental): &vector<String> { &j.elements }

    public fun get_phase(j: &JablixElemental): u8 { j.phase }

    public fun get_type_id(j: &JablixElemental): u8 { j.type_id }

    public fun description(j: &JablixElemental): &String { &j.description }

    public fun get_full_info(j: &JablixElemental): (String, u64, u64, u64, u64, u64, u8, u8, String) {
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