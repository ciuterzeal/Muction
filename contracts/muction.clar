
(define-constant ERR_BID_TOO_LOW u100)
(define-constant ERR_BID_TOO_SMALL u101)
(define-constant ERR_TARGET_IN_PAST u102)
(define-constant ERR_TARGET_TOO_FAR u103)
(define-constant ERR_ALREADY_SETTLED u104)
(define-constant ERR_AUCTION_NOT_ENDED u105)
(define-constant ERR_NOTHING_TO_WITHDRAW u106)
(define-constant ERR_UNAUTHORIZED u107)
(define-constant ERR_AUCTION_NOT_FOUND u108)
(define-constant ERR_INVALID_AMOUNT u109)

(define-data-var owner principal tx-sender)
(define-data-var beneficiary principal tx-sender)
(define-data-var min-bid uint u1)
(define-data-var max-lead uint u144)

(define-map auctions
    { target-height: uint }
    { highest-bid: uint, bidder: principal, settled: bool, beneficiary: principal }
)

(define-map refunds
    { target-height: uint, bidder: principal }
    { amount: uint }
)

(define-read-only (get-auction (target-height uint))
    (map-get? auctions { target-height: target-height })
)

(define-read-only (get-refund (target-height uint) (bidder principal))
    (get amount (default-to { amount: u0 } (map-get? refunds { target-height: target-height, bidder: bidder })))
)

(define-public (bid (target-height uint) (bid-amount uint))
    (let (
        (auction-opt (map-get? auctions { target-height: target-height }))
        (auction (default-to { highest-bid: u0, bidder: tx-sender, settled: false, beneficiary: (var-get beneficiary) } auction-opt))
    )
        (asserts! (> bid-amount u0) (err ERR_INVALID_AMOUNT))
        (asserts! (>= bid-amount (var-get min-bid)) (err ERR_BID_TOO_SMALL))
        (asserts! (> target-height block-height) (err ERR_TARGET_IN_PAST))
        (asserts! (<= target-height (+ block-height (var-get max-lead))) (err ERR_TARGET_TOO_FAR))
        (asserts! (not (get settled auction)) (err ERR_ALREADY_SETTLED))
        (asserts! (> bid-amount (get highest-bid auction)) (err ERR_BID_TOO_LOW))

        (if (and (> (get highest-bid auction) u0) (not (is-eq (get bidder auction) tx-sender)))
            (let (
                (existing-refund (default-to { amount: u0 } (map-get? refunds { target-height: target-height, bidder: (get bidder auction) })))
                (refund-total (+ (get amount existing-refund) (get highest-bid auction)))
            )
                (map-set refunds { target-height: target-height, bidder: (get bidder auction) } { amount: refund-total })
            )
            true
        )

        (let ((transfer-amount (if (is-eq (get bidder auction) tx-sender)
            (- bid-amount (get highest-bid auction))
            bid-amount
        )))
            (try! (contract-call? .sbtc transfer transfer-amount tx-sender (as-contract tx-sender)))
            (ok (map-set auctions { target-height: target-height } { highest-bid: bid-amount, bidder: tx-sender, settled: false, beneficiary: (get beneficiary auction) }))
        )
    )
)

(define-public (withdraw-refund (target-height uint))
    (let ((refund (default-to { amount: u0 } (map-get? refunds { target-height: target-height, bidder: tx-sender }))))
        (asserts! (> (get amount refund) u0) (err ERR_NOTHING_TO_WITHDRAW))
        (map-delete refunds { target-height: target-height, bidder: tx-sender })
        (try! (contract-call? .sbtc transfer (get amount refund) (as-contract tx-sender) tx-sender))
        (ok (get amount refund))
    )
)

(define-public (settle (target-height uint))
    (let ((auction (unwrap! (map-get? auctions { target-height: target-height }) (err ERR_AUCTION_NOT_FOUND))))
        (asserts! (not (get settled auction)) (err ERR_ALREADY_SETTLED))
        (asserts! (>= block-height target-height) (err ERR_AUCTION_NOT_ENDED))
        (if (> (get highest-bid auction) u0)
            (try! (contract-call? .sbtc transfer (get highest-bid auction) (as-contract tx-sender) (get beneficiary auction)))
            true
        )
        (ok (map-set auctions { target-height: target-height } { highest-bid: (get highest-bid auction), bidder: (get bidder auction), settled: true, beneficiary: (get beneficiary auction) }))
    )
)

(define-public (set-min-bid (new-min uint))
    (begin
        (asserts! (is-eq tx-sender (var-get owner)) (err ERR_UNAUTHORIZED))
        (asserts! (> new-min u0) (err ERR_INVALID_AMOUNT))
        (var-set min-bid new-min)
        (ok true)
    )
)

(define-public (set-max-lead (new-max uint))
    (begin
        (asserts! (is-eq tx-sender (var-get owner)) (err ERR_UNAUTHORIZED))
        (asserts! (> new-max u0) (err ERR_INVALID_AMOUNT))
        (var-set max-lead new-max)
        (ok true)
    )
)

(define-public (set-beneficiary (new-beneficiary principal))
    (begin
        (asserts! (is-eq tx-sender (var-get owner)) (err ERR_UNAUTHORIZED))
        (var-set beneficiary new-beneficiary)
        (ok true)
    )
)

(define-public (set-owner (new-owner principal))
    (begin
        (asserts! (is-eq tx-sender (var-get owner)) (err ERR_UNAUTHORIZED))
        (var-set owner new-owner)
        (ok true)
    )
)
