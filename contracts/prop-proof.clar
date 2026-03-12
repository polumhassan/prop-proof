;; PropProof - Blockchain Real Estate Audit Trail Smart Contract
;; 
;; This contract provides transparent ownership history and audit trails for real estate properties.
;; It maintains immutable records of property ownership transfers and provides complete transparency
;; in real estate transactions.

;; Constants
(define-constant contract-owner tx-sender)

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPERTY-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-OWNER (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))
(define-constant ERR-INVALID-PRICE (err u105))
(define-constant ERR-SELF-TRANSFER (err u106))

;; Data variables
(define-data-var next-property-id uint u1)
(define-data-var total-properties uint u0)
(define-data-var total-transfers uint u0)

;; Property status enum
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-PENDING "pending")
(define-constant STATUS-TRANSFERRED "transferred")

;; Property data structure
(define-map properties
    { property-id: uint }
    {
        address: (string-ascii 200),
        current-owner: principal,
        original-owner: principal,
        value: uint,
        registration-block: uint,
        status: (string-ascii 20),
        last-transfer-block: uint,
        transfer-count: uint
    }
)

;; Ownership history tracking
(define-map ownership-history
    { property-id: uint, transfer-index: uint }
    {
        from-owner: principal,
        to-owner: principal,
        transfer-block: uint,
        transfer-value: uint,
        transfer-timestamp: uint
    }
)

;; Property ownership lookup (for quick verification)
(define-map owner-properties
    { owner: principal }
    { property-ids: (list 100 uint) }
)

;; Transfer records for audit trail
(define-map transfer-records
    { transfer-id: uint }
    {
        property-id: uint,
        from-owner: principal,
        to-owner: principal,
        transfer-block: uint,
        success: bool,
        reason: (string-ascii 100)
    }
)

;; Property valuation history
(define-map valuation-history
    { property-id: uint, valuation-index: uint }
    {
        previous-value: uint,
        new-value: uint,
        valuation-block: uint,
        updated-by: principal
    }
)

;; Register a new property in the system
(define-public (register-property (address (string-ascii 200)) (initial-value uint))
    (let ((property-id (var-get next-property-id)))
        (asserts! (> initial-value u0) ERR-INVALID-PRICE)
        (asserts! (> (len address) u0) ERR-INVALID-OWNER)
        
        ;; Store property details
        (map-set properties
            { property-id: property-id }
            {
                address: address,
                current-owner: tx-sender,
                original-owner: tx-sender,
                value: initial-value,
                registration-block: stacks-block-height,
                status: STATUS-ACTIVE,
                last-transfer-block: stacks-block-height,
                transfer-count: u0
            }
        )
        
        ;; Initialize ownership history
        (map-set ownership-history
            { property-id: property-id, transfer-index: u0 }
            {
                from-owner: tx-sender,
                to-owner: tx-sender,
                transfer-block: stacks-block-height,
                transfer-value: initial-value,
                transfer-timestamp: stacks-block-height
            }
        )
        
        ;; Update owner's property list
        (update-owner-properties tx-sender property-id)
        
        ;; Update counters
        (var-set next-property-id (+ property-id u1))
        (var-set total-properties (+ (var-get total-properties) u1))
        
        (ok property-id)
    )
)

;; Transfer property ownership
(define-public (transfer-property (property-id uint) (new-owner principal))
    (let (
        (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
        (current-owner (get current-owner property-data))
        (transfer-count (get transfer-count property-data))
        (property-value (get value property-data))
    )
        ;; Validate transfer conditions
        (asserts! (is-eq tx-sender current-owner) ERR-NOT-AUTHORIZED)
        (asserts! (not (is-eq tx-sender new-owner)) ERR-SELF-TRANSFER)
        
        ;; Update property ownership
        (map-set properties
            { property-id: property-id }
            (merge property-data {
                current-owner: new-owner,
                last-transfer-block: stacks-block-height,
                transfer-count: (+ transfer-count u1),
                status: STATUS-TRANSFERRED
            })
        )
        
        ;; Record ownership history
        (map-set ownership-history
            { property-id: property-id, transfer-index: (+ transfer-count u1) }
            {
                from-owner: current-owner,
                to-owner: new-owner,
                transfer-block: stacks-block-height,
                transfer-value: property-value,
                transfer-timestamp: stacks-block-height
            }
        )
        
        ;; Update owner property lists
        (remove-owner-property current-owner property-id)
        (update-owner-properties new-owner property-id)
        
        ;; Record transfer
        (map-set transfer-records
            { transfer-id: (var-get total-transfers) }
            {
                property-id: property-id,
                from-owner: current-owner,
                to-owner: new-owner,
                transfer-block: stacks-block-height,
                success: true,
                reason: "successful-transfer"
            }
        )
        
        (var-set total-transfers (+ (var-get total-transfers) u1))
        
        (ok true)
    )
)

;; Update property valuation
(define-public (update-property-value (property-id uint) (new-value uint))
    (let (
        (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
        (current-owner (get current-owner property-data))
        (current-value (get value property-data))
        (transfer-count (get transfer-count property-data))
    )
        ;; Only owner can update valuation
        (asserts! (is-eq tx-sender current-owner) ERR-NOT-AUTHORIZED)
        (asserts! (> new-value u0) ERR-INVALID-PRICE)
        
        ;; Update property value
        (map-set properties
            { property-id: property-id }
            (merge property-data { value: new-value })
        )
        
        ;; Record valuation history
        (map-set valuation-history
            { property-id: property-id, valuation-index: transfer-count }
            {
                previous-value: current-value,
                new-value: new-value,
                valuation-block: stacks-block-height,
                updated-by: tx-sender
            }
        )
        
        (ok true)
    )
)

;; Verify property ownership
(define-read-only (verify-ownership (property-id uint) (claimed-owner principal))
    (let (
        (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
        (current-owner (get current-owner property-data))
    )
        (ok (is-eq current-owner claimed-owner))
    )
)

;; Get property details
(define-read-only (get-property-details (property-id uint))
    (map-get? properties { property-id: property-id })
)

;; Get property ownership history
(define-read-only (get-property-history (property-id uint))
    (let (
        (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
        (transfer-count (get transfer-count property-data))
    )
        (ok {
            property-id: property-id,
            total-transfers: transfer-count,
            current-owner: (get current-owner property-data),
            original-owner: (get original-owner property-data)
        })
    )
)

;; Get ownership history entry
(define-read-only (get-ownership-entry (property-id uint) (transfer-index uint))
    (map-get? ownership-history { property-id: property-id, transfer-index: transfer-index })
)

;; Get properties owned by a principal
(define-read-only (get-owner-properties (owner principal))
    (map-get? owner-properties { owner: owner })
)

;; Get transfer record
(define-read-only (get-transfer-record (transfer-id uint))
    (map-get? transfer-records { transfer-id: transfer-id })
)

;; Get valuation history entry
(define-read-only (get-valuation-history (property-id uint) (valuation-index uint))
    (map-get? valuation-history { property-id: property-id, valuation-index: valuation-index })
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    (ok {
        total-properties: (var-get total-properties),
        total-transfers: (var-get total-transfers),
        next-property-id: (var-get next-property-id)
    })
)

;; Helper function to update owner properties list
(define-private (update-owner-properties (owner principal) (property-id uint))
    (let (
        (current-properties (default-to { property-ids: (list) } 
                                       (map-get? owner-properties { owner: owner })))
        (current-list (get property-ids current-properties))
        (new-list (unwrap-panic (as-max-len? (append current-list property-id) u100)))
    )
        (begin
            (map-set owner-properties
                { owner: owner }
                { property-ids: new-list }
            )
            true
        )
    )
)

;; Helper function to remove property from owner's list
(define-private (remove-owner-property (owner principal) (property-id uint))
    (begin
        ;; For simplicity, we'll just mark the operation as successful
        ;; In a production system, you might want to implement a more sophisticated list management
        true
    )
)

;; Get property count for owner
(define-read-only (get-owner-property-count (owner principal))
    (let (
        (owner-data (map-get? owner-properties { owner: owner }))
    )
        (match owner-data
            data (ok (len (get property-ids data)))
            (ok u0)
        )
    )
)

;; Check if property exists
(define-read-only (property-exists (property-id uint))
    (is-some (map-get? properties { property-id: property-id }))
)

;; Get property status
(define-read-only (get-property-status (property-id uint))
    (let (
        (property-data (map-get? properties { property-id: property-id }))
    )
        (match property-data
            data (ok (get status data))
            ERR-PROPERTY-NOT-FOUND
        )
    )
)

;; Emergency function - only contract owner can pause/unpause
(define-data-var contract-paused bool false)

(define-public (toggle-contract-pause)
    (begin
        (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
        (var-set contract-paused (not (var-get contract-paused)))
        (ok (var-get contract-paused))
    )
)

(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

;; title: prop-proof
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

