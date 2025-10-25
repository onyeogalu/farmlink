;; FarmLink - Agricultural Supply Chain Transparency Platform

;; Error Definitions
(define-constant ERR_UNAUTHORIZED_ACCESS (err u400))
(define-constant ERR_ADMIN_PRIVILEGE_REQUIRED (err u401))
(define-constant ERR_ALREADY_REGISTERED (err u402))
(define-constant ERR_NOT_REGISTERED (err u403))
(define-constant ERR_INVALID_PARAMETERS (err u404))
(define-constant ERR_SYSTEM_SUSPENDED (err u405))
(define-constant ERR_BATCH_LIMIT_EXCEEDED (err u406))

(define-constant SYSTEM_ADMIN tx-sender)
(define-constant TRACEABILITY_FEE u75)
(define-constant MAX_BATCHES_PER_FARMER u600)

;; Platform State
(define-data-var treasury-balance uint u0)
(define-data-var batch-id-tracker uint u0)
(define-data-var shipment-id-tracker uint u0)
(define-data-var system-operational bool true)

;; Participant Registries
(define-map farmers principal
    {
        certified: bool,
        batches-produced: uint,
        quality-score: uint,
        operating: bool,
        enrolled-at: uint,
        last-harvest: uint,
        accumulated-earnings: uint
    }
)

(define-map quality-inspectors principal
    {
        inspecting: bool,
        current-inspection: uint,
        specialization: (string-ascii 64),
        inspection-fee: uint,
        inspections-completed: uint,
        inspector-rating: uint
    }
)

(define-map produce-batches uint
    {
        farmer-principal: principal,
        crop-variety: (string-ascii 64),
        unit-price: uint,
        batch-quantity: uint,
        market-ready: bool,
        inspections-count: uint,
        harvest-block: uint,
        harvest-date: uint,
        expiration-date: uint,
        batch-notes: (string-ascii 256),
        origin-farm: (string-ascii 128),
        organic-certified: bool
    }
)

(define-map shipment-logs uint
    {
        buyer-principal: principal,
        transaction-value: uint,
        shipment-status: (string-ascii 20),
        shipped-at: uint,
        tracking-info: (string-ascii 256),
        carrier: (optional principal),
        weight-kg: uint,
        destination: (string-ascii 128)
    }
)

;; Utility Functions
(define-private (is-system-admin)
    (is-eq tx-sender SYSTEM_ADMIN)
)

(define-private (check-price (price uint))
    (>= price TRACEABILITY_FEE)
)

(define-private (check-quantity (qty uint))
    (and (> qty u0) (<= qty u1000000))
)

(define-private (check-string (text (string-ascii 64)))
    (let ((length (len text)))
        (and (> length u0) (<= length u64))
    )
)

(define-private (compute-platform-fee (value uint))
    (/ (* value u150) u10000)
)

;; Query Functions
(define-read-only (fetch-farmer (addr principal))
    (map-get? farmers addr)
)

(define-read-only (fetch-inspector (addr principal))
    (map-get? quality-inspectors addr)
)

(define-read-only (fetch-batch (id uint))
    (map-get? produce-batches id)
)

(define-read-only (fetch-shipment (id uint))
    (map-get? shipment-logs id)
)

(define-read-only (get-treasury)
    (var-get treasury-balance)
)

(define-read-only (system-status)
    (var-get system-operational)
)

;; Core Functions
(define-public (enroll-farmer)
    (let ((existing (map-get? farmers tx-sender)))
    (asserts! (var-get system-operational) ERR_SYSTEM_SUSPENDED)
    (asserts! (is-none existing) ERR_ALREADY_REGISTERED)
    (map-set farmers tx-sender
        {
            certified: true,
            batches-produced: u0,
            quality-score: u100,
            operating: true,
            enrolled-at: block-height,
            last-harvest: block-height,
            accumulated-earnings: u0
        }
    )
    (ok true))
)

(define-public (enroll-inspector (specialization (string-ascii 64)))
    (let ((existing (map-get? quality-inspectors tx-sender)))
    (asserts! (var-get system-operational) ERR_SYSTEM_SUSPENDED)
    (asserts! (is-none existing) ERR_ALREADY_REGISTERED)
    (map-set quality-inspectors tx-sender
        {
            inspecting: false,
            current-inspection: u0,
            specialization: specialization,
            inspection-fee: u0,
            inspections-completed: u0,
            inspector-rating: u300
        }
    )
    (ok true))
)

(define-public (register-produce-batch
    (crop-variety (string-ascii 64))
    (unit-price uint)
    (batch-quantity uint)
    (harvest-date uint)
    (expiration-date uint)
    (batch-notes (string-ascii 256))
    (origin-farm (string-ascii 128))
    (organic-certified bool)
)
    (let (
        (farmer-data (unwrap! (map-get? farmers tx-sender) ERR_NOT_REGISTERED))
        (batch-id (var-get batch-id-tracker))
    )
    (asserts! (var-get system-operational) ERR_SYSTEM_SUSPENDED)
    (asserts! (get certified farmer-data) ERR_UNAUTHORIZED_ACCESS)
    (asserts! (get operating farmer-data) ERR_UNAUTHORIZED_ACCESS)
    (asserts! (< (get batches-produced farmer-data) MAX_BATCHES_PER_FARMER) ERR_BATCH_LIMIT_EXCEEDED)
    (asserts! (check-price unit-price) ERR_INVALID_PARAMETERS)
    (asserts! (check-quantity batch-quantity) ERR_INVALID_PARAMETERS)
    (asserts! (>= expiration-date harvest-date) ERR_INVALID_PARAMETERS)
    (asserts! (check-string crop-variety) ERR_INVALID_PARAMETERS)
    
    (map-set produce-batches batch-id
        {
            farmer-principal: tx-sender,
            crop-variety: crop-variety,
            unit-price: unit-price,
            batch-quantity: batch-quantity,
            market-ready: true,
            inspections-count: u0,
            harvest-block: block-height,
            harvest-date: harvest-date,
            expiration-date: expiration-date,
            batch-notes: batch-notes,
            origin-farm: origin-farm,
            organic-certified: organic-certified
        }
    )
    
    (map-set farmers tx-sender
        (merge farmer-data { 
            batches-produced: (+ (get batches-produced farmer-data) u1),
            last-harvest: block-height
        })
    )
    
    (var-set batch-id-tracker (+ batch-id u1))
    (ok batch-id))
)

(define-public (pause-system (status bool))
    (begin
        (asserts! (is-system-admin) ERR_ADMIN_PRIVILEGE_REQUIRED)
        (var-set system-operational status)
        (ok true)
    )
)