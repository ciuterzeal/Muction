# Muction (sBTC-style auction)

This workspace contains a Clarity smart contract that implements a per‑block auction system where bidders lock a SIP‑010 token (local `sbtc` stub) to win a target block’s auction, plus a minimal SIP‑010 trait and token contract for local testing.

## Contracts

- `contracts/muction.clar`: auction contract.
- `contracts/sip010-ft-trait.clar`: SIP‑010 trait definition.
- `contracts/sbtc.clar`: local SIP‑010 token stub used by the auction contract.

## Auction Contract (muction)

### Storage
- `auctions`: maps `target-height` → `{ highest-bid, bidder, settled, beneficiary }`.
- `refunds`: maps `target-height` + `bidder` → `{ amount }`.
- `owner`: admin principal.
- `beneficiary`: recipient of winning bids.
- `min-bid`: minimum allowed bid.
- `max-lead`: maximum blocks ahead a target height can be.

### Public Functions
- `bid(target-height, bid-amount)`: place or raise a bid for a future block. The bidder’s sBTC is locked in the contract. Prior highest bidders accrue refunds.
- `withdraw-refund(target-height)`: withdraw refundable sBTC from losing bids.
- `settle(target-height)`: finalize an auction once the target block is reached; transfers the winning bid to `beneficiary`.
- `set-min-bid(new-min)`, `set-max-lead(new-max)`, `set-beneficiary(new-beneficiary)`, `set-owner(new-owner)`: admin setters gated by `owner`.

### Read‑Only Functions
- `get-auction(target-height)`: returns the auction record (if any).
- `get-refund(target-height, bidder)`: returns the refundable amount for a bidder.

### Errors
Defined constants: `ERR_BID_TOO_LOW` `ERR_BID_TOO_SMALL` `ERR_TARGET_IN_PAST` `ERR_TARGET_TOO_FAR` `ERR_ALREADY_SETTLED` `ERR_AUCTION_NOT_ENDED` `ERR_NOTHING_TO_WITHDRAW` `ERR_UNAUTHORIZED` `ERR_AUCTION_NOT_FOUND` `ERR_INVALID_AMOUNT`.

## Local sBTC Stub

`contracts/sbtc.clar` implements SIP‑010:
- `transfer(amount, sender, recipient)`
- `get-balance(owner)`
- `get-total-supply()`
- `get-name()`, `get-symbol()`, `get-decimals()`
- `mint(amount, recipient)` (owner‑only)

## Clarinet

Configured in `Clarinet.toml` with Clarity 2.4 and three contracts: `muction`, `sip010-ft-trait`, `sbtc`.
