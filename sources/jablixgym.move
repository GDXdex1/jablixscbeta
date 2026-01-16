#[allow(duplicate_alias, unused_const, unused_variable)]
module jablixnft::gym {
    use std::string::{Self, String, utf8};
    use sui::url::{Self, Url};
    use sui::object::{Self, UID, ID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;
    use sui::coin::{Self, Coin};
    use sui::event;
    use std::vector;
    use sui::clock::{Self, Clock};
    use jablixnft::jablixcoin::{JABLIXCOIN, JXCTreasury, burn};

    const COST_MINT_JXC: u64 = 2000000000000;
    const COST_ADD_TRAINER_JXC: u64 = 10000000000;
    const MAX_TRAINERS: u64 = 20;
    const MAX_SUPPLY: u64 = 40000;

    const ADMIN_1: address = @0x554a2392980b0c3e4111c9a0e8897e632d41847d04cbd41f9e081e49ba2eb04a;
    const ADMIN_2: address = @0x9e7aaf5f56ae094eadf9ca7f2856f533bcbf12fcc9bb9578e43ca770599a5dce;

    const ENotEnoughCoins: u64 = 65;
    const EMaxSupplyReached: u64 = 15;
    const EPaused: u64 = 101;
    const EExcessiveOverpayment: u64 = 16;
    const EMaxTrainersReached: u64 = 200;

    public struct Inventory has key {
        id: UID,
        count: u64,
        paused: bool
    }

    public struct AdminCap has key { id: UID }

    public struct GymBuilding has key, store {
        id: UID,
        name: String,
        url: Url,
        description: String,
        trainers_affiliated: vector<address>,
    }

    public struct GymMinted has copy, drop {
        id: ID,
        owner: address,
        name: String,
        price_paid: u64,
        timestamp: u64
    }

    public struct TrainerAdded has copy, drop {
        gym_id: ID,
        trainer: address,
        timestamp: u64
    }

    public struct TrainersReset has copy, drop {
        gym_id: ID,
        new_owner: address,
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

    fun init(ctx: &mut TxContext) {
        transfer::share_object(Inventory { id: object::new(ctx), count: 0, paused: false });
        transfer::transfer(AdminCap { id: object::new(ctx) }, ADMIN_1);
        transfer::transfer(AdminCap { id: object::new(ctx) }, ADMIN_2);
    }

    public fun mint(
        inventory: &mut Inventory,
        treasury: &mut JXCTreasury,
        jxc_payment: Coin<JABLIXCOIN>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(!inventory.paused, EPaused);
        assert!(inventory.count < MAX_SUPPLY, EMaxSupplyReached);
        take_all_payment(jxc_payment, COST_MINT_JXC, treasury, clock, ctx);
        inventory.count = inventory.count + 1;

        let name = utf8(b"Gym Building");
        let description = utf8(b"A simple NFT representing a gym building. Affiliate up to 20 trainers by burning 10 JXC each. Trainers reset on transfer.");

        // ✅ URL IPFS CORREGIDA (sin espacios)
        let mut ipfs_url = string::utf8(b"https://ipfs.io/ipfs/");
        string::append_utf8(&mut ipfs_url, b"QmeK8EwtWyHj4ZkMSLqLEFxNJ3gUQLBroAdbVqmwHszRpF");
        let url = url::new_unsafe_from_bytes(*string::as_bytes(&ipfs_url));

        let gym = GymBuilding {
            id: object::new(ctx),
            name,
            url,
            description,
            trainers_affiliated: vector::empty<address>(),
        };

        event::emit(GymMinted {
            id: object::uid_to_inner(&gym.id),
            owner: tx_context::sender(ctx),
            name,
            price_paid: COST_MINT_JXC,
            timestamp: clock::timestamp_ms(clock)
        });

        transfer::public_transfer(gym, tx_context::sender(ctx));
    }

    public fun add_trainer(
        gym: &mut GymBuilding,
        trainer: address,
        jxc_payment: Coin<JABLIXCOIN>,
        treasury: &mut JXCTreasury,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(vector::length(&gym.trainers_affiliated) < MAX_TRAINERS, EMaxTrainersReached);
        take_all_payment(jxc_payment, COST_ADD_TRAINER_JXC, treasury, clock, ctx);
        vector::push_back(&mut gym.trainers_affiliated, trainer);

        event::emit(TrainerAdded {
            gym_id: object::uid_to_inner(&gym.id),
            trainer,
            timestamp: clock::timestamp_ms(clock)
        });
    }

    public fun transfer_gym(
        mut gym: GymBuilding,
        recipient: address,
        clock: &Clock,
        _ctx: &mut TxContext
    ) {
        gym.trainers_affiliated = vector::empty<address>();
        event::emit(TrainersReset {
            gym_id: object::uid_to_inner(&gym.id),
            new_owner: recipient,
            timestamp: clock::timestamp_ms(clock)
        });
        transfer::public_transfer(gym, recipient);
    }

    public fun pause_mint(
        _: &AdminCap,
        inventory: &mut Inventory,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        inventory.paused = true;
        event::emit(MintPaused {
            admin: tx_context::sender(ctx),
            timestamp: clock::timestamp_ms(clock),
        });
    }

    public fun resume_mint(
        _: &AdminCap,
        inventory: &mut Inventory,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        inventory.paused = false;
        event::emit(MintResumed {
            admin: tx_context::sender(ctx),
            timestamp: clock::timestamp_ms(clock),
        });
    }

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
                coin::destroy_zero(payment);
            }
        }
    }
}