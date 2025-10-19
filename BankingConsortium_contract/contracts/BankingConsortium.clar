;; title: BankingConsortium
;; version: 1.0.0
;; summary: Multi-signature wallet for consortium banking
;; description: A smart contract that requires multiple bank partner approvals for large transactions

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-bank-partner (err u101))
(define-constant err-already-partner (err u102))
(define-constant err-invalid-threshold (err u103))
(define-constant err-transaction-not-found (err u104))
(define-constant err-already-approved (err u105))
(define-constant err-insufficient-approvals (err u106))
(define-constant err-transaction-executed (err u107))
(define-constant err-transaction-expired (err u108))
(define-constant err-insufficient-balance (err u109))
(define-constant err-transfer-failed (err u110))
(define-constant err-invalid-amount (err u111))

;; data vars
(define-data-var approval-threshold uint u3)
(define-data-var transaction-counter uint u0)
(define-data-var partner-count uint u0)

;; data maps
;; Track bank partners
(define-map bank-partners principal bool)

;; Transaction structure
(define-map transactions
  uint
  {
    recipient: principal,
    amount: uint,
    description: (string-ascii 256),
    created-at: uint,
    expires-at: uint,
    executed: bool,
    approval-count: uint,
    initiator: principal
  }
)

;; Track individual approvals
(define-map transaction-approvals
  { tx-id: uint, approver: principal }
  bool
)

;; private functions

;; Check if caller is a bank partner
(define-private (is-bank-partner (account principal))
  (default-to false (map-get? bank-partners account))
)

;; Check if transaction has expired
(define-private (is-transaction-expired (tx-id uint) (current-height uint))
  (match (map-get? transactions tx-id)
    transaction (> current-height (get expires-at transaction))
    true
  )
)

;; Check if approver has already approved
(define-private (has-approved (tx-id uint) (approver principal))
  (default-to false (map-get? transaction-approvals { tx-id: tx-id, approver: approver }))
)

;; public functions

;; Initialize the contract with founding bank partners
(define-public (add-bank-partner (partner principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-bank-partner partner)) err-already-partner)
    (map-set bank-partners partner true)
    (var-set partner-count (+ (var-get partner-count) u1))
    (ok true)
  )
)

;; Remove a bank partner
(define-public (remove-bank-partner (partner principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-bank-partner partner) err-not-bank-partner)
    (map-delete bank-partners partner)
    (var-set partner-count (- (var-get partner-count) u1))
    (ok true)
  )
)

;; Update approval threshold
(define-public (set-approval-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> new-threshold u0) (<= new-threshold (var-get partner-count))) err-invalid-threshold)
    (var-set approval-threshold new-threshold)
    (ok true)
  )
)

;; Propose a new transaction
(define-public (propose-transaction (recipient principal) (amount uint) (description (string-ascii 256)) (expiry-blocks uint))
  (let
    (
      (tx-id (+ (var-get transaction-counter) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-bank-partner tx-sender) err-not-bank-partner)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Create the transaction
    (map-set transactions tx-id
      {
        recipient: recipient,
        amount: amount,
        description: description,
        created-at: current-block,
        expires-at: (+ current-block expiry-blocks),
        executed: false,
        approval-count: u0,
        initiator: tx-sender
      }
    )

    (var-set transaction-counter tx-id)
    (ok tx-id)
  )
)

;; Approve a transaction
(define-public (approve-transaction (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) err-transaction-not-found))
    )
    (asserts! (is-bank-partner tx-sender) err-not-bank-partner)
    (asserts! (not (get executed transaction)) err-transaction-executed)
    (asserts! (not (is-transaction-expired tx-id stacks-block-height)) err-transaction-expired)
    (asserts! (not (has-approved tx-id tx-sender)) err-already-approved)

    ;; Record the approval
    (map-set transaction-approvals { tx-id: tx-id, approver: tx-sender } true)

    ;; Update approval count
    (map-set transactions tx-id
      (merge transaction { approval-count: (+ (get approval-count transaction) u1) })
    )

    (ok true)
  )
)

;; Execute a transaction after sufficient approvals
(define-public (execute-transaction (tx-id uint))
  (let
    (
      (transaction (unwrap! (map-get? transactions tx-id) err-transaction-not-found))
      (approval-count (get approval-count transaction))
      (threshold (var-get approval-threshold))
    )
    (asserts! (is-bank-partner tx-sender) err-not-bank-partner)
    (asserts! (not (get executed transaction)) err-transaction-executed)
    (asserts! (not (is-transaction-expired tx-id stacks-block-height)) err-transaction-expired)
    (asserts! (>= approval-count threshold) err-insufficient-approvals)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) (get amount transaction)) err-insufficient-balance)

    ;; Mark as executed
    (map-set transactions tx-id
      (merge transaction { executed: true })
    )

    ;; Transfer funds
    (match (as-contract (stx-transfer? (get amount transaction) tx-sender (get recipient transaction)))
      success (ok true)
      error err-transfer-failed
    )
  )
)

;; Deposit STX to the consortium wallet
(define-public (deposit (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (stx-transfer? amount tx-sender (as-contract tx-sender))
  )
)

;; read only functions

;; Get transaction details
(define-read-only (get-transaction (tx-id uint))
  (map-get? transactions tx-id)
)

;; Check if an address is a bank partner
(define-read-only (get-bank-partner-status (account principal))
  (is-bank-partner account)
)

;; Get current approval threshold
(define-read-only (get-approval-threshold)
  (ok (var-get approval-threshold))
)

;; Get total number of partners
(define-read-only (get-partner-count)
  (ok (var-get partner-count))
)

;; Get transaction counter
(define-read-only (get-transaction-count)
  (ok (var-get transaction-counter))
)

;; Get consortium wallet balance
(define-read-only (get-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

;; Check if a partner has approved a specific transaction
(define-read-only (get-approval-status (tx-id uint) (approver principal))
  (ok (has-approved tx-id approver))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)
