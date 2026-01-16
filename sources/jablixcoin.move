#[allow(duplicate_alias, unused_use, deprecated_usage)]
module jablixnft::jablixcoin {
    use sui::coin::{Self, Coin, TreasuryCap};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use sui::object::{Self, UID};
    use sui::url;
    use sui::clock::{Self, Clock};
    use sui::event;
    use std::option;

    public struct JABLIXCOIN has drop {}

    const ADMIN_1: address = @0x554a2392980b0c3e4111c9a0e8897e632d41847d04cbd41f9e081e49ba2eb04a;
    const ADMIN_2: address = @0x9e7aaf5f56ae094eadf9ca7f2856f533bcbf12fcc9bb9578e43ca770599a5dce;

    const DECIMALS: u8 = 9;
    const MAX_SUPPLY: u128 = 20_000_000_000_000_000_000;
    const MAX_MINT_PER_TX: u128 = 10_000_000_000_000_000;
    const MAX_BURN_PER_TX: u128 = 5_000_000_000_000_000;

    const EExceededMaxSupply: u64 = 1;
    const EOverflowU64: u64 = 2;
    const EExceededMintPerTx: u64 = 3;
    const ETreasuryPaused: u64 = 4;
    const EExceededBurnPerTx: u64 = 5;
    const EZeroAmount: u64 = 6;
    const EBurnExceedsMinted: u64 = 7;

    public struct AdminCap has key, store { id: UID }

    public struct JXCTreasury has key {
        id: UID,
        cap: TreasuryCap<JABLIXCOIN>,
        minted: u128,
        paused: bool,
    }

    public struct TokensMinted has copy, drop {
        admin: address,
        amount: u128,
        recipient: address,
        remaining_supply: u128,
        timestamp: u64,
    }

    public struct TokensBurned has copy, drop {
        burner: address,
        amount: u128,
        remaining_supply: u128,
        timestamp: u64,
    }

    public struct TreasuryPaused has copy, drop { admin: address, timestamp: u64 }
    public struct TreasuryResumed has copy, drop { admin: address, timestamp: u64 }
    public struct AdminCapTransferred has copy, drop { from: address, to: address, timestamp: u64 }

    fun init(otw: JABLIXCOIN, ctx: &mut TxContext) {
        let (treasury_cap, metadata) = coin::create_currency<JABLIXCOIN>(
            otw,
            DECIMALS,
            b"JXC",
            b"Jablix Coin",
            b"Token oficial del ecosistema Jablix",
            option::some(url::new_unsafe_from_bytes(b"https://ipfs.io/ipfs/QmRssPUyHAuWTRNWzghRgZ3VNaq17f8y6Zq3YD9cBZ4fco")),
            ctx
        );

        transfer::public_freeze_object(metadata);

        let treasury = JXCTreasury {
            id: object::new(ctx),
            cap: treasury_cap,
            minted: 0,
            paused: false,
        };

        transfer::share_object(treasury);

        transfer::transfer(AdminCap { id: object::new(ctx) }, ADMIN_1);
        transfer::transfer(AdminCap { id: object::new(ctx) }, ADMIN_2);
    }

    public fun pause_treasury(_: &AdminCap, treasury: &mut JXCTreasury, clock: &Clock, ctx: &mut TxContext) {
        treasury.paused = true;
        event::emit(TreasuryPaused { admin: tx_context::sender(ctx), timestamp: clock::timestamp_ms(clock) });
    }

    public fun resume_treasury(_: &AdminCap, treasury: &mut JXCTreasury, clock: &Clock, ctx: &mut TxContext) {
        treasury.paused = false;
        event::emit(TreasuryResumed { admin: tx_context::sender(ctx), timestamp: clock::timestamp_ms(clock) });
    }

    public fun mint(
        _: &AdminCap,
        treasury: &mut JXCTreasury,
        amount: u128,
        recipient: address,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(!treasury.paused, ETreasuryPaused);
        assert!(amount > 0, EZeroAmount);
        assert!(amount <= MAX_MINT_PER_TX, EExceededMintPerTx);
        assert!(amount <= 18446744073709551615u64 as u128, EOverflowU64);
        assert!(treasury.minted + amount <= MAX_SUPPLY, EExceededMaxSupply);

        treasury.minted = treasury.minted + amount;

        let coins = coin::mint(&mut treasury.cap, (amount as u64), ctx);
        transfer::public_transfer(coins, recipient);

        event::emit(TokensMinted {
            admin: tx_context::sender(ctx),
            amount,
            recipient,
            remaining_supply: MAX_SUPPLY - treasury.minted,
            timestamp: clock::timestamp_ms(clock),
        });
    }

    public fun burn(
        coins: Coin<JABLIXCOIN>,
        treasury: &mut JXCTreasury,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(!treasury.paused, ETreasuryPaused);

        let amount = coin::value(&coins) as u128;

        assert!(amount > 0, EZeroAmount);
        assert!(amount <= MAX_BURN_PER_TX, EExceededBurnPerTx);
        assert!(amount <= treasury.minted, EBurnExceedsMinted);

        treasury.minted = treasury.minted - amount;

        coin::burn(&mut treasury.cap, coins);

        event::emit(TokensBurned {
            burner: tx_context::sender(ctx),
            amount,
            remaining_supply: MAX_SUPPLY - treasury.minted,
            timestamp: clock::timestamp_ms(clock),
        });
    }

    #[allow(lint(custom_state_change))]
    public fun transfer_admin_cap(cap: AdminCap, to: address, clock: &Clock, ctx: &mut TxContext) {
        let from = tx_context::sender(ctx);
        transfer::transfer(cap, to);

        event::emit(AdminCapTransferred {
            from,
            to,
            timestamp: clock::timestamp_ms(clock)
        });
    }

    // ========== GETTER FUNCTIONS ==========
    public fun get_treasury_info(treasury: &JXCTreasury): (u128, u128, bool) {
        (treasury.minted, MAX_SUPPLY, treasury.paused)
    }

    public fun remaining_supply(treasury: &JXCTreasury): u128 {
        MAX_SUPPLY - treasury.minted
    }

    public fun is_paused(treasury: &JXCTreasury): bool {
        treasury.paused
    }

    public fun max_supply(): u128 {
        MAX_SUPPLY
    }

    public fun max_mint_per_tx(): u128 {
        MAX_MINT_PER_TX
    }

    public fun max_burn_per_tx(): u128 {
        MAX_BURN_PER_TX
    }

    public fun decimals(): u8 {
        DECIMALS
    }

    public fun circulating_supply(treasury: &JXCTreasury): u128 {
        treasury.minted
    }
}