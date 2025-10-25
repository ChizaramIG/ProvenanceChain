;; ProvenanceChain - Item Authenticity and History Tracking Smart Contract
;; A decentralized item verification system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-initializer tx-sender)
(define-constant err-initializer-only (err u100))
(define-constant err-item-not-found (err u101))
(define-constant err-permission-denied (err u102))
(define-constant err-item-exists (err u103))
(define-constant err-invalid-status (err u104))

;; Data Variables
(define-data-var item-sequence uint u0)

;; Item Status Options
(define-constant STATUS-REGISTERED u0)
(define-constant STATUS-VERIFIED u1)
(define-constant STATUS-TRANSITIONED u2)
(define-constant STATUS-VALIDATED u3)

;; Data Maps
(define-map item-ledger
    { item-id: uint }
    {
        item-details: (string-ascii 100),
        creator: principal,
        active-custodian: principal,
        status: uint,
        registered-at: uint,
        updated-at: uint,
        initial-point: (string-ascii 100),
        final-point: (string-ascii 100)
    }
)

(define-map history-log
    { item-id: uint, entry-id: uint }
    {
        auditor: principal,
        status: uint,
        position: (string-ascii 100),
        timestamp: uint,
        memo: (string-ascii 256)
    }
)

(define-map entry-tracker
    { item-id: uint }
    { entry-count: uint }
)

(define-map trusted-agents
    { agent: principal, creator: principal }
    { trusted: bool }
)

;; Read-only functions
(define-read-only (fetch-item (item-id uint))
    (map-get? item-ledger { item-id: item-id })
)

(define-read-only (fetch-history-entry (item-id uint) (entry-id uint))
    (map-get? history-log { item-id: item-id, entry-id: entry-id })
)

(define-read-only (fetch-entry-count (item-id uint))
    (default-to { entry-count: u0 } (map-get? entry-tracker { item-id: item-id }))
)

(define-read-only (verify-agent-trust (agent principal) (creator principal))
    (default-to false (get trusted (map-get? trusted-agents { agent: agent, creator: creator })))
)

;; Private functions
(define-private (increment-entry (item-id uint))
    (let
        (
            (existing-entries (get entry-count (fetch-entry-count item-id)))
            (new-entry-count (+ existing-entries u1))
        )
        (map-set entry-tracker
            { item-id: item-id }
            { entry-count: new-entry-count }
        )
        new-entry-count
    )
)

;; Public functions
(define-public (register-item (item-details (string-ascii 100)) (initial-point (string-ascii 100)) (final-point (string-ascii 100)))
    (let
        (
            (item-id (var-get item-sequence))
            (current-height stacks-block-height)
        )
        ;; Create item entry
        (map-set item-ledger
            { item-id: item-id }
            {
                item-details: item-details,
                creator: tx-sender,
                active-custodian: tx-sender,
                status: STATUS-REGISTERED,
                registered-at: current-height,
                updated-at: current-height,
                initial-point: initial-point,
                final-point: final-point
            }
        )
        ;; Initialize entry tracker
        (map-set entry-tracker
            { item-id: item-id }
            { entry-count: u0 }
        )
        ;; Record initial history entry
        (map-set history-log
            { item-id: item-id, entry-id: u0 }
            {
                auditor: tx-sender,
                status: STATUS-REGISTERED,
                position: initial-point,
                timestamp: current-height,
                memo: "Item registered in system"
            }
        )
        ;; Increment entry count
        (increment-entry item-id)
        ;; Increment item sequence
        (var-set item-sequence (+ item-id u1))
        (ok item-id)
    )
)

(define-public (modify-item-status (item-id uint) (new-status uint) (position (string-ascii 100)) (memo (string-ascii 256)))
    (let
        (
            (item-info (unwrap! (fetch-item item-id) err-item-not-found))
            (following-entry (get entry-count (fetch-entry-count item-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is active custodian or trusted agent
        (asserts! (or 
            (is-eq tx-sender (get active-custodian item-info))
            (verify-agent-trust tx-sender (get creator item-info))
        ) err-permission-denied)
        
        ;; Validate status
        (asserts! (<= new-status STATUS-VALIDATED) err-invalid-status)
        
        ;; Update item
        (map-set item-ledger
            { item-id: item-id }
            (merge item-info {
                status: new-status,
                updated-at: current-height
            })
        )
        
        ;; Add history log entry
        (map-set history-log
            { item-id: item-id, entry-id: following-entry }
            {
                auditor: tx-sender,
                status: new-status,
                position: position,
                timestamp: current-height,
                memo: memo
            }
        )
        
        ;; Increment entry count
        (increment-entry item-id)
        (ok true)
    )
)

(define-public (reassign-item (item-id uint) (new-custodian principal) (position (string-ascii 100)) (memo (string-ascii 256)))
    (let
        (
            (item-info (unwrap! (fetch-item item-id) err-item-not-found))
            (following-entry (get entry-count (fetch-entry-count item-id)))
            (current-height stacks-block-height)
        )
        ;; Check if caller is active custodian or trusted agent
        (asserts! (or 
            (is-eq tx-sender (get active-custodian item-info))
            (verify-agent-trust tx-sender (get creator item-info))
        ) err-permission-denied)
        
        ;; Update item custodian
        (map-set item-ledger
            { item-id: item-id }
            (merge item-info {
                active-custodian: new-custodian,
                updated-at: current-height,
                status: STATUS-TRANSITIONED
            })
        )
        
        ;; Add history log entry
        (map-set history-log
            { item-id: item-id, entry-id: following-entry }
            {
                auditor: new-custodian,
                status: STATUS-TRANSITIONED,
                position: position,
                timestamp: current-height,
                memo: memo
            }
        )
        
        ;; Increment entry count
        (increment-entry item-id)
        (ok true)
    )
)

(define-public (approve-agent (agent principal))
    (begin
        (map-set trusted-agents
            { agent: agent, creator: tx-sender }
            { trusted: true }
        )
        (ok true)
    )
)

(define-public (remove-agent (agent principal))
    (begin
        (map-set trusted-agents
            { agent: agent, creator: tx-sender }
            { trusted: false }
        )
        (ok true)
    )
)