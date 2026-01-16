#[allow(unused_const, duplicate_alias, unused_use, unused_variable, lint(public_entry))]
module jablixnft::battle {
    use sui::object::{Self, UID, ID};
    use sui::tx_context::{Self, TxContext};
    use sui::clock::{Self, Clock};
    use sui::event;
    use sui::transfer;
    use sui::coin::{Self, Coin};
    use sui::balance::{Self, Balance, value as balance_value, join, split, zero};
    use sui::ed25519;
    use std::vector;
    use std::string::{Self, utf8};
    use sui::address;
    use jablixnft::jablixcoin::{JABLIXCOIN, AdminCap};
    use jablixnft::jablix_special::{JablixSpecial};
    use jablixnft::jablix_elemental::{JablixElemental};

    // ──────────────────────────────────────────────
    // Constantes
    // ──────────────────────────────────────────────
    const BET_LOW: u64 = 3000000000000;
    const BET_HIGH: u64 = 5000000000000;
    const COMMISSION_PCT: u64 = 3;
    const BATTLE_TIMEOUT: u64 = 600000;
    const COMMISSION_WALLET: address = @0x554a2392980b0c3e4111c9a0e8897e632d41847d04cbd41f9e081e49ba2eb04a;

    const EInvalidBetLevel: u64 = 1;
    const ENotEnoughBet: u64 = 2;
    const ESessionNotFound: u64 = 3;
    const EInvalidState: u64 = 4;
    const ESignatureInvalid: u64 = 6;
    const ETimeoutNotReached: u64 = 7;
    const ENotParticipant: u64 = 9;

    const STATE_PENDING: u8 = 0;
    const STATE_READY: u8 = 1;
    const STATE_ACTIVE: u8 = 2;
    const STATE_FINISHED: u8 = 3;
    const STATE_CANCELLED: u8 = 4;

    // ──────────────────────────────────────────────
    // Estructuras
    // ──────────────────────────────────────────────
    public struct BattleSession has key, store {
        id: UID,
        player1: address,
        player2: address,
        bet_amount: u64,
        bet1: Balance<JABLIXCOIN>,
        bet2: Balance<JABLIXCOIN>,
        start_time: u64,
        state: u8,
        p1_jablix_ids: vector<ID>,
        p2_jablix_ids: vector<ID>,
    }

    public struct BattleAuthority has key {
        id: UID,
        server_pubkey: vector<u8>,
    }

    public struct BattleResolved has copy, drop {
        session_id: ID,
        winner: address,
        timestamp: u64,
    }

    public struct BattleForfeited has copy, drop {
        session_id: ID,
        forfeiter: address,
        winner: address,
        timestamp: u64
    }

    // ──────────────────────────────────────────────
    // Inicializar autoridad
    // ──────────────────────────────────────────────

    public entry fun initialize_authority(
        _admin: &AdminCap,
        server_pubkey: vector<u8>,
        ctx: &mut TxContext
    ) {
        let authority = BattleAuthority {
            id: object::new(ctx),
            server_pubkey,
        };
        transfer::share_object(authority);
    }

    // ──────────────────────────────────────────────
    // Crear batalla - Versión para JablixSpecial
    // ──────────────────────────────────────────────

    public entry fun start_battle_special(
        opponent: address,
        bet_amount: u64,
        p1_jablix_0: &JablixSpecial,
        p1_jablix_1: &JablixSpecial,
        p1_jablix_2: &JablixSpecial,
        p1_bet: Coin<JABLIXCOIN>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(bet_amount == BET_LOW || bet_amount == BET_HIGH, EInvalidBetLevel);
        assert!(coin::value(&p1_bet) == bet_amount, ENotEnoughBet);

        let mut p1_ids = vector::empty<ID>();
        vector::push_back(&mut p1_ids, object::id(p1_jablix_0));
        vector::push_back(&mut p1_ids, object::id(p1_jablix_1));
        vector::push_back(&mut p1_ids, object::id(p1_jablix_2));

        let session = BattleSession {
            id: object::new(ctx),
            player1: sender,
            player2: opponent,
            bet_amount,
            bet1: coin::into_balance(p1_bet),
            bet2: zero<JABLIXCOIN>(),
            start_time: clock::timestamp_ms(clock),
            state: STATE_PENDING,
            p1_jablix_ids: p1_ids,
            p2_jablix_ids: vector::empty(),
        };
        transfer::public_share_object(session);
    }

    // ──────────────────────────────────────────────
    // Crear batalla - Versión para JablixElemental
    // ──────────────────────────────────────────────

    public entry fun start_battle_elemental(
        opponent: address,
        bet_amount: u64,
        p1_jablix_0: &JablixElemental,
        p1_jablix_1: &JablixElemental,
        p1_jablix_2: &JablixElemental,
        p1_bet: Coin<JABLIXCOIN>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(bet_amount == BET_LOW || bet_amount == BET_HIGH, EInvalidBetLevel);
        assert!(coin::value(&p1_bet) == bet_amount, ENotEnoughBet);

        let mut p1_ids = vector::empty<ID>();
        vector::push_back(&mut p1_ids, object::id(p1_jablix_0));
        vector::push_back(&mut p1_ids, object::id(p1_jablix_1));
        vector::push_back(&mut p1_ids, object::id(p1_jablix_2));

        let session = BattleSession {
            id: object::new(ctx),
            player1: sender,
            player2: opponent,
            bet_amount,
            bet1: coin::into_balance(p1_bet),
            bet2: zero<JABLIXCOIN>(),
            start_time: clock::timestamp_ms(clock),
            state: STATE_PENDING,
            p1_jablix_ids: p1_ids,
            p2_jablix_ids: vector::empty(),
        };
        transfer::public_share_object(session);
    }

    // ──────────────────────────────────────────────
    // Unirse a la batalla - Versión para JablixSpecial
    // ──────────────────────────────────────────────

    public entry fun join_battle_special(
        session: &mut BattleSession,
        p2_jablix_0: &JablixSpecial,
        p2_jablix_1: &JablixSpecial,
        p2_jablix_2: &JablixSpecial,
        p2_bet: Coin<JABLIXCOIN>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == session.player2, ENotParticipant);
        assert!(session.state == STATE_PENDING, EInvalidState);
        assert!(coin::value(&p2_bet) == session.bet_amount, ENotEnoughBet);

        let p2_bet_balance = coin::into_balance(p2_bet);
        balance::join(&mut session.bet2, p2_bet_balance);

        let mut p2_ids = vector::empty<ID>();
        vector::push_back(&mut p2_ids, object::id(p2_jablix_0));
        vector::push_back(&mut p2_ids, object::id(p2_jablix_1));
        vector::push_back(&mut p2_ids, object::id(p2_jablix_2));
        session.p2_jablix_ids = p2_ids;

        session.state = STATE_READY;
    }

    // ──────────────────────────────────────────────
    // Unirse a la batalla - Versión para JablixElemental
    // ──────────────────────────────────────────────

    public entry fun join_battle_elemental(
        session: &mut BattleSession,
        p2_jablix_0: &JablixElemental,
        p2_jablix_1: &JablixElemental,
        p2_jablix_2: &JablixElemental,
        p2_bet: Coin<JABLIXCOIN>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == session.player2, ENotParticipant);
        assert!(session.state == STATE_PENDING, EInvalidState);
        assert!(coin::value(&p2_bet) == session.bet_amount, ENotEnoughBet);

        let p2_bet_balance = coin::into_balance(p2_bet);
        balance::join(&mut session.bet2, p2_bet_balance);

        let mut p2_ids = vector::empty<ID>();
        vector::push_back(&mut p2_ids, object::id(p2_jablix_0));
        vector::push_back(&mut p2_ids, object::id(p2_jablix_1));
        vector::push_back(&mut p2_ids, object::id(p2_jablix_2));
        session.p2_jablix_ids = p2_ids;

        session.state = STATE_READY;
    }

    // ──────────────────────────────────────────────
    // Activar batalla
    // ──────────────────────────────────────────────

    public entry fun activate_battle_signed(
        authority: &BattleAuthority,
        session: &mut BattleSession,
        server_signature: vector<u8>,
        clock: &Clock,
        _ctx: &mut TxContext
    ) {
        assert!(session.state == STATE_READY, EInvalidState);

        let mut message = object::uid_to_bytes(&session.id);
        vector::append(&mut message, b"activate");
        vector::append(&mut message, u64_to_bytes(clock::timestamp_ms(clock)));

        assert!(ed25519::ed25519_verify(&server_signature, &authority.server_pubkey, &message), ESignatureInvalid);

        session.state = STATE_ACTIVE;
    }

    // ──────────────────────────────────────────────
    // Resolver batalla
    // ──────────────────────────────────────────────

    public entry fun resolve_battle_signed(
        authority: &BattleAuthority,
        session: &mut BattleSession,
        winner: address,
        battle_log_hash: vector<u8>,
        server_signature: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        assert!(session.state == STATE_ACTIVE, EInvalidState);
        assert!(winner == session.player1 || winner == session.player2 || winner == @0x0, ENotParticipant);

        let session_id = object::uid_to_inner(&session.id);
        let player1 = session.player1;
        let player2 = session.player2;

        let mut message = object::uid_to_bytes(&session.id);
        vector::append(&mut message, address::to_bytes(winner));
        vector::append(&mut message, battle_log_hash);
        vector::append(&mut message, u64_to_bytes(clock::timestamp_ms(clock)));

        assert!(ed25519::ed25519_verify(&server_signature, &authority.server_pubkey, &message), ESignatureInvalid);

        session.state = STATE_FINISHED;

        let mut total = balance::zero<JABLIXCOIN>();

        let bet1_val = balance_value(&session.bet1);
        if (bet1_val > 0) {
            let bet1_taken = split(&mut session.bet1, bet1_val);
            join(&mut total, bet1_taken);
        };

        let bet2_val = balance_value(&session.bet2);
        if (bet2_val > 0) {
            let bet2_taken = split(&mut session.bet2, bet2_val);
            join(&mut total, bet2_taken);
        };

        let comm_value = balance_value(&total) * COMMISSION_PCT / 100;
        let commission = coin::from_balance(split(&mut total, comm_value), ctx);
        transfer::public_transfer(commission, COMMISSION_WALLET);

        if (winner == @0x0) {
            let half = balance_value(&total) / 2;
            let refund1 = coin::from_balance(split(&mut total, half), ctx);
            let refund2 = coin::from_balance(total, ctx);
            transfer::public_transfer(refund1, player1);
            transfer::public_transfer(refund2, player2);
        } else {
            transfer::public_transfer(coin::from_balance(total, ctx), winner);
        };
        event::emit(BattleResolved {
            session_id: object::uid_to_inner(&session.id),
            winner,
            timestamp: clock::timestamp_ms(clock)
        });
    }

    // ──────────────────────────────────────────────
    // Rendirse (forfeit)
    // ──────────────────────────────────────────────

    public entry fun forfeit_battle(
        session: &mut BattleSession,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == session.player1 || sender == session.player2, ENotParticipant);
        assert!(session.state == STATE_ACTIVE, EInvalidState);

        let winner = if (sender == session.player1) session.player2 else session.player1;
        let session_id = object::uid_to_inner(&session.id);

        session.state = STATE_FINISHED;

        let mut total = balance::zero<JABLIXCOIN>();

        let bet1_val = balance_value(&session.bet1);
        if (bet1_val > 0) {
            let bet1_taken = split(&mut session.bet1, bet1_val);
            join(&mut total, bet1_taken);
        };

        let bet2_val = balance_value(&session.bet2);
        if (bet2_val > 0) {
            let bet2_taken = split(&mut session.bet2, bet2_val);
            join(&mut total, bet2_taken);
        };

        let comm_value = balance_value(&total) * COMMISSION_PCT / 100;
        let commission = coin::from_balance(split(&mut total, comm_value), ctx);
        transfer::public_transfer(commission, COMMISSION_WALLET);

        transfer::public_transfer(coin::from_balance(total, ctx), winner);

        event::emit(BattleForfeited {
            session_id,
            forfeiter: sender,
            winner,
            timestamp: clock::timestamp_ms(clock)
        });
    }

    // ──────────────────────────────────────────────
    // Cancelar por timeout
    // ──────────────────────────────────────────────

    public entry fun emergency_cancel(
        session: &mut BattleSession,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let elapsed = clock::timestamp_ms(clock) - session.start_time;
        assert!(elapsed > BATTLE_TIMEOUT, ETimeoutNotReached);
        assert!(session.state == STATE_PENDING || session.state == STATE_READY, EInvalidState);

        session.state = STATE_CANCELLED;

        let player1 = session.player1;
        let player2 = session.player2;

        let bet1_val = balance_value(&session.bet1);
        if (bet1_val > 0) {
            let refund1 = coin::from_balance(split(&mut session.bet1, bet1_val), ctx);
            transfer::public_transfer(refund1, player1);
        };

        let bet2_val = balance_value(&session.bet2);
        if (bet2_val > 0) {
            let refund2 = coin::from_balance(split(&mut session.bet2, bet2_val), ctx);
            transfer::public_transfer(refund2, player2);
        };

        // Nota: objetos shared no se eliminan (ya lo tenías comentado)
        // session se queda con state CANCELLED
    }

    // ──────────────────────────────────────────────
    // Utilidad: u64 → bytes
    // ──────────────────────────────────────────────

    fun u64_to_bytes(n: u64): vector<u8> {
        let mut bytes = vector::empty<u8>();
        let mut i = 0;
        while (i < 8) {
            vector::push_back(&mut bytes, ((n >> (i * 8)) & 0xFF) as u8);
            i = i + 1;
        };
        bytes
    }
}