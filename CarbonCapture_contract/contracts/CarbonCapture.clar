
;; title: CarbonCapture
;; version: 1.0.0
;; summary: Synthetic assets smart contract for direct air capture and carbon removal technology exposure
;; description: This contract allows users to mint, trade, and redeem synthetic carbon capture assets backed by carbon removal credits

;; traits
(define-trait sip-010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; token definitions
(define-fungible-token carbon-capture-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_INVALID_AMOUNT (err u103))
(define-constant ERR_CARBON_PROJECT_NOT_FOUND (err u104))
(define-constant ERR_INVALID_PROJECT_ID (err u105))
(define-constant ERR_PROJECT_NOT_ACTIVE (err u106))
(define-constant ERR_INSUFFICIENT_CARBON_CREDITS (err u107))

;; Token metadata
(define-constant TOKEN_NAME "Carbon Capture Token")
(define-constant TOKEN_SYMBOL "CCT")
(define-constant TOKEN_DECIMALS u6)
(define-constant TOKEN_URI u"https://carboncapture.io/metadata.json")

;; data vars
(define-data-var total-supply uint u0)
(define-data-var contract-active bool true)
(define-data-var carbon-price-per-token uint u1000000) ;; Price in microSTX per token
(define-data-var next-project-id uint u1)

;; data maps
(define-map balances principal uint)
(define-map allowances {spender: principal, owner: principal} uint)

;; Carbon project data structure
(define-map carbon-projects
  uint
  {
    project-name: (string-ascii 64),
    location: (string-ascii 64),
    carbon-credits-available: uint,
    carbon-credits-retired: uint,
    project-owner: principal,
    is-active: bool,
    verification-status: bool,
    created-at: uint
  }
)

;; User carbon offset records
(define-map user-carbon-offsets
  principal
  {
    total-offsets: uint,
    last-offset-date: uint
  }
)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq from tx-sender) (is-eq from contract-caller)) ERR_NOT_TOKEN_OWNER)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (let
      (
        (from-balance (get-balance-uint from))
        (to-balance (get-balance-uint to))
      )
      (asserts! (>= from-balance amount) ERR_INSUFFICIENT_BALANCE)
      (map-set balances from (- from-balance amount))
      (map-set balances to (+ to-balance amount))
      (print {
        type: "transfer",
        from: from,
        to: to,
        amount: amount,
        memo: memo
      })
      (ok true)
    )
  )
)

(define-public (get-name)
  (ok TOKEN_NAME))

(define-public (get-symbol)
  (ok TOKEN_SYMBOL))

(define-public (get-decimals)
  (ok TOKEN_DECIMALS))

(define-public (get-balance (who principal))
  (ok (get-balance-uint who)))

(define-public (get-total-supply)
  (ok (var-get total-supply)))

(define-public (get-token-uri)
  (ok (some TOKEN_URI)))

;; Mint tokens (only owner can mint)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (var-get contract-active) ERR_PROJECT_NOT_ACTIVE)
    (let
      (
        (recipient-balance (get-balance-uint recipient))
        (new-total-supply (+ (var-get total-supply) amount))
      )
      (map-set balances recipient (+ recipient-balance amount))
      (var-set total-supply new-total-supply)
      (ft-mint? carbon-capture-token amount recipient)
    )
  )
)

;; Burn tokens
(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (let
      (
        (sender-balance (get-balance-uint tx-sender))
        (new-total-supply (- (var-get total-supply) amount))
      )
      (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
      (map-set balances tx-sender (- sender-balance amount))
      (var-set total-supply new-total-supply)
      (ft-burn? carbon-capture-token amount tx-sender)
    )
  )
)

;; Create a new carbon capture project
(define-public (create-carbon-project
    (project-name (string-ascii 64))
    (location (string-ascii 64))
    (carbon-credits uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> carbon-credits u0) ERR_INVALID_AMOUNT)
    (let
      (
        (project-id (var-get next-project-id))
      )
      (map-set carbon-projects project-id {
        project-name: project-name,
        location: location,
        carbon-credits-available: carbon-credits,
        carbon-credits-retired: u0,
        project-owner: tx-sender,
        is-active: true,
        verification-status: true,
        created-at: block-height
      })
      (var-set next-project-id (+ project-id u1))
      (ok project-id)
    )
  )
)

;; Purchase carbon offsets using tokens
(define-public (purchase-carbon-offset (project-id uint) (carbon-amount uint))
  (begin
    (asserts! (> carbon-amount u0) ERR_INVALID_AMOUNT)
    (let
      (
        (project-data (unwrap! (map-get? carbon-projects project-id) ERR_CARBON_PROJECT_NOT_FOUND))
        (sender-balance (get-balance-uint tx-sender))
        (user-offsets (default-to {total-offsets: u0, last-offset-date: u0}
                      (map-get? user-carbon-offsets tx-sender)))
      )
      (asserts! (get is-active project-data) ERR_PROJECT_NOT_ACTIVE)
      (asserts! (>= (get carbon-credits-available project-data) carbon-amount) ERR_INSUFFICIENT_CARBON_CREDITS)
      (asserts! (>= sender-balance carbon-amount) ERR_INSUFFICIENT_BALANCE)

      ;; Burn tokens and retire carbon credits
      (map-set balances tx-sender (- sender-balance carbon-amount))
      (var-set total-supply (- (var-get total-supply) carbon-amount))

      ;; Update project data
      (map-set carbon-projects project-id (merge project-data {
        carbon-credits-available: (- (get carbon-credits-available project-data) carbon-amount),
        carbon-credits-retired: (+ (get carbon-credits-retired project-data) carbon-amount)
      }))

      ;; Update user offsets
      (map-set user-carbon-offsets tx-sender {
        total-offsets: (+ (get total-offsets user-offsets) carbon-amount),
        last-offset-date: block-height
      })

      (print {
        type: "carbon-offset-purchase",
        user: tx-sender,
        project-id: project-id,
        carbon-amount: carbon-amount,
        block-height: block-height
      })

      (ok true)
    )
  )
)

;; Set carbon price (owner only)
(define-public (set-carbon-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> new-price u0) ERR_INVALID_AMOUNT)
    (var-set carbon-price-per-token new-price)
    (ok true)
  )
)

;; Toggle contract active status (owner only)
(define-public (set-contract-status (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set contract-active active)
    (ok true)
  )
)

;; read only functions

;; Get user balance
(define-read-only (get-balance-uint (who principal))
  (default-to u0 (map-get? balances who)))

;; Get carbon project details
(define-read-only (get-carbon-project (project-id uint))
  (map-get? carbon-projects project-id))

;; Get user carbon offsets
(define-read-only (get-user-carbon-offsets (user principal))
  (map-get? user-carbon-offsets user))

;; Get current carbon price
(define-read-only (get-carbon-price)
  (var-get carbon-price-per-token))

;; Get contract active status
(define-read-only (get-contract-status)
  (var-get contract-active))

;; Get next project ID
(define-read-only (get-next-project-id)
  (var-get next-project-id))

;; Calculate carbon footprint offset cost
(define-read-only (calculate-offset-cost (carbon-tons uint))
  (* carbon-tons (var-get carbon-price-per-token)))

;; Check if user has sufficient balance for offset
(define-read-only (can-afford-offset (user principal) (carbon-amount uint))
  (>= (get-balance-uint user) carbon-amount))

;; Get total carbon credits retired across all projects
(define-read-only (get-total-carbon-retired)
  (fold get-project-retired-credits (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) u0))

;; private functions

;; Helper function for calculating total retired credits
(define-private (get-project-retired-credits (project-id uint) (total uint))
  (match (map-get? carbon-projects project-id)
    project-data (+ total (get carbon-credits-retired project-data))
    total
  )
)
