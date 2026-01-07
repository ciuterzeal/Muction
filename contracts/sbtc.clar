(impl-trait .sip010-ft-trait.sip010-ft-trait)

(define-fungible-token sbtc)

(define-constant ERR_UNAUTHORIZED u400)

(define-data-var owner principal tx-sender)

(define-constant TOKEN-NAME "sBTC")
(define-constant TOKEN-SYMBOL "sBTC")
(define-constant TOKEN-DECIMALS u8)

(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) (err ERR_UNAUTHORIZED))
        (try! (ft-transfer? sbtc amount sender recipient))
        (ok true)
    )
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance sbtc account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply sbtc))
)

(define-read-only (get-name)
    (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
    (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
    (ok TOKEN-DECIMALS)
)

(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender (var-get owner)) (err ERR_UNAUTHORIZED))
        (try! (ft-mint? sbtc amount recipient))
        (ok true)
    )
)
