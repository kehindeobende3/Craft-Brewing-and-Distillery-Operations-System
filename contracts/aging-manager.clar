;; Aging Manager Contract
;; Manages barrel inventory and aging processes

;; Data Variables
(define-data-var contract-owner principal tx-sender)
(define-data-var next-barrel-id uint u1)
(define-data-var next-aging-id uint u1)

;; Data Maps
(define-map barrels uint {
    barrel-type: (string-ascii 50),
    capacity: uint,
    wood-type: (string-ascii 30),
    char-level: uint,
    previous-contents: (string-ascii 100),
    location: (string-ascii 100),
    status: (string-ascii 20),
    acquisition-date: uint
})

(define-map aging-records uint {
    batch-id: uint,
    barrel-id: uint,
    start-date: uint,
    planned-duration: uint,
    current-volume: uint,
    entry-proof: uint,
    target-proof: uint,
    status: (string-ascii 20)
})

(define-map aging-inspections uint {
    aging-id: uint,
    inspection-date: uint,
    volume-remaining: uint,
    proof: uint,
    color-rating: uint,
    taste-notes: (string-ascii 300),
    inspector: principal,
    angel-share-loss: uint
})

(define-map barrel-maintenance uint {
    barrel-id: uint,
    maintenance-date: uint,
    maintenance-type: (string-ascii 50),
    cost: uint,
    notes: (string-ascii 200),
    next-maintenance: uint
})

;; Error Constants
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-BARREL-NOT-FOUND (err u301))
(define-constant ERR-AGING-NOT-FOUND (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-BARREL-OCCUPIED (err u304))
(define-constant ERR-INSUFFICIENT-CAPACITY (err u305))

;; Authorization Check
(define-private (is-contract-owner)
    (is-eq tx-sender (var-get contract-owner)))

;; Barrel Management Functions
(define-public (register-barrel (barrel-type (string-ascii 50)) (capacity uint) (wood-type (string-ascii 30)) (char-level uint) (previous-contents (string-ascii 100)) (location (string-ascii 100)))
    (let ((barrel-id (var-get next-barrel-id)))
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (> capacity u0) ERR-INVALID-INPUT)
        (asserts! (<= char-level u4) ERR-INVALID-INPUT)
        (asserts! (> (len barrel-type) u0) ERR-INVALID-INPUT)
        (map-set barrels barrel-id {
            barrel-type: barrel-type,
            capacity: capacity,
            wood-type: wood-type,
            char-level: char-level,
            previous-contents: previous-contents,
            location: location,
            status: "available",
            acquisition-date: block-height
        })
        (var-set next-barrel-id (+ barrel-id u1))
        (ok barrel-id)))

(define-public (update-barrel-status (barrel-id uint) (status (string-ascii 20)))
    (let ((barrel (unwrap! (map-get? barrels barrel-id) ERR-BARREL-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (map-set barrels barrel-id (merge barrel { status: status }))
        (ok true)))

;; Aging Process Functions
(define-public (start-aging (batch-id uint) (barrel-id uint) (volume uint) (entry-proof uint) (planned-duration uint))
    (let (
        (barrel (unwrap! (map-get? barrels barrel-id) ERR-BARREL-NOT-FOUND))
        (aging-id (var-get next-aging-id))
    )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status barrel) "available") ERR-BARREL-OCCUPIED)
        (asserts! (<= volume (get capacity barrel)) ERR-INSUFFICIENT-CAPACITY)
        (asserts! (> volume u0) ERR-INVALID-INPUT)
        (asserts! (and (>= entry-proof u40) (<= entry-proof u80)) ERR-INVALID-INPUT)
        (asserts! (> planned-duration u0) ERR-INVALID-INPUT)

        ;; Update barrel status
        (map-set barrels barrel-id (merge barrel { status: "occupied" }))

        ;; Create aging record
        (map-set aging-records aging-id {
            batch-id: batch-id,
            barrel-id: barrel-id,
            start-date: block-height,
            planned-duration: planned-duration,
            current-volume: volume,
            entry-proof: entry-proof,
            target-proof: u43,
            status: "aging"
        })
        (var-set next-aging-id (+ aging-id u1))
        (ok aging-id)))

(define-public (inspect-aging (aging-id uint) (volume-remaining uint) (proof uint) (color-rating uint) (taste-notes (string-ascii 300)) (angel-share-loss uint))
    (let ((aging-record (unwrap! (map-get? aging-records aging-id) ERR-AGING-NOT-FOUND)))
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (<= volume-remaining (get current-volume aging-record)) ERR-INVALID-INPUT)
        (asserts! (and (>= proof u40) (<= proof u80)) ERR-INVALID-INPUT)
        (asserts! (<= color-rating u10) ERR-INVALID-INPUT)

        ;; Update aging record with current volume
        (map-set aging-records aging-id (merge aging-record {
            current-volume: volume-remaining
        }))

        ;; Log inspection
        (map-set aging-inspections (+ (* aging-id u1000) block-height) {
            aging-id: aging-id,
            inspection-date: block-height,
            volume-remaining: volume-remaining,
            proof: proof,
            color-rating: color-rating,
            taste-notes: taste-notes,
            inspector: tx-sender,
            angel-share-loss: angel-share-loss
        })
        (ok true)))

(define-public (complete-aging (aging-id uint))
    (let (
        (aging-record (unwrap! (map-get? aging-records aging-id) ERR-AGING-NOT-FOUND))
        (barrel (unwrap! (map-get? barrels (get barrel-id aging-record)) ERR-BARREL-NOT-FOUND))
    )
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status aging-record) "aging") ERR-INVALID-INPUT)

        ;; Update aging status
        (map-set aging-records aging-id (merge aging-record { status: "completed" }))

        ;; Free up barrel
        (map-set barrels (get barrel-id aging-record) (merge barrel { status: "available" }))
        (ok true)))

;; Barrel Maintenance Functions
(define-public (log-barrel-maintenance (barrel-id uint) (maintenance-type (string-ascii 50)) (cost uint) (notes (string-ascii 200)) (next-maintenance uint))
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? barrels barrel-id)) ERR-BARREL-NOT-FOUND)
        (asserts! (> (len maintenance-type) u0) ERR-INVALID-INPUT)
        (asserts! (> next-maintenance block-height) ERR-INVALID-INPUT)
        (map-set barrel-maintenance (+ (* barrel-id u1000) block-height) {
            barrel-id: barrel-id,
            maintenance-date: block-height,
            maintenance-type: maintenance-type,
            cost: cost,
            notes: notes,
            next-maintenance: next-maintenance
        })
        (ok true)))

;; Read-only Functions
(define-read-only (get-barrel (barrel-id uint))
    (map-get? barrels barrel-id))

(define-read-only (get-aging-record (aging-id uint))
    (map-get? aging-records aging-id))

(define-read-only (get-aging-inspection (aging-id uint) (inspection-date uint))
    (map-get? aging-inspections (+ (* aging-id u1000) inspection-date)))

(define-read-only (get-barrel-maintenance (barrel-id uint) (maintenance-date uint))
    (map-get? barrel-maintenance (+ (* barrel-id u1000) maintenance-date)))

(define-read-only (get-contract-owner)
    (var-get contract-owner))
