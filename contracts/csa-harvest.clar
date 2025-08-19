;; CSA Harvest & Inventory Tracking Contract
;; Handles seasonal harvest yields, inventory management, and quality assessment

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-HARVEST-NOT-FOUND (err u201))
(define-constant ERR-INVALID-QUANTITY (err u202))
(define-constant ERR-INVALID-QUALITY (err u203))
(define-constant ERR-INVENTORY-INSUFFICIENT (err u204))
(define-constant ERR-BATCH-NOT-FOUND (err u205))
(define-constant ERR-INVALID-DATE (err u206))

;; Data Variables
(define-data-var next-harvest-id uint u1)
(define-data-var next-batch-id uint u1)
(define-data-var total-harvest-weight uint u0)
(define-data-var current-season (string-ascii 20) "spring")
(define-data-var current-year uint u2024)

;; Data Maps
(define-map harvests
  { harvest-id: uint }
  {
    produce-type: (string-ascii 50), ;; tomatoes, lettuce, carrots, etc.
    variety: (string-ascii 50), ;; specific variety name
    quantity: uint, ;; in pounds
    quality-grade: (string-ascii 10), ;; A, B, C
    harvest-date: uint,
    farm-location: (string-ascii 100),
    harvester: principal,
    weather-conditions: (string-ascii 100),
    organic-certified: bool,
    batch-id: uint
  }
)

(define-map inventory
  { produce-type: (string-ascii 50), quality-grade: (string-ascii 10) }
  {
    available-quantity: uint,
    reserved-quantity: uint,
    spoiled-quantity: uint,
    last-updated: uint,
    storage-location: (string-ascii 100),
    expiry-estimate: uint
  }
)

(define-map harvest-batches
  { batch-id: uint }
  {
    batch-name: (string-ascii 50),
    harvest-date: uint,
    total-items: uint,
    batch-status: (string-ascii 20), ;; harvesting, processing, ready, distributed
    quality-notes: (string-ascii 300),
    processing-date: (optional uint),
    distribution-date: (optional uint)
  }
)

(define-map seasonal-forecasts
  { season: (string-ascii 20), year: uint, produce-type: (string-ascii 50) }
  {
    expected-yield: uint,
    actual-yield: uint,
    planting-date: uint,
    expected-harvest-date: uint,
    growing-conditions: (string-ascii 200),
    forecast-accuracy: (optional uint) ;; percentage
  }
)

(define-map produce-categories
  { produce-type: (string-ascii 50) }
  {
    category: (string-ascii 30), ;; vegetables, fruits, herbs, grains
    nutritional-info: (string-ascii 200),
    storage-requirements: (string-ascii 100),
    shelf-life-days: uint,
    peak-season: (string-ascii 20),
    growing-difficulty: uint ;; 1-5 scale
  }
)

(define-map quality-assessments
  { harvest-id: uint }
  {
    assessed-by: principal,
    assessment-date: uint,
    size-rating: uint, ;; 1-5 scale
    color-rating: uint, ;; 1-5 scale
    freshness-rating: uint, ;; 1-5 scale
    overall-score: uint, ;; 1-100 scale
    defects-noted: (string-ascii 200),
    recommended-use: (string-ascii 100) ;; fresh-market, processing, compost
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-harvester)
  ;; In a real implementation, this would check against a list of authorized farm workers
  (is-contract-owner)
)

;; Read-only Functions
(define-read-only (get-harvest (harvest-id uint))
  (map-get? harvests { harvest-id: harvest-id })
)

(define-read-only (get-inventory (produce-type (string-ascii 50)) (quality-grade (string-ascii 10)))
  (map-get? inventory { produce-type: produce-type, quality-grade: quality-grade })
)

(define-read-only (get-harvest-batch (batch-id uint))
  (map-get? harvest-batches { batch-id: batch-id })
)

(define-read-only (get-seasonal-forecast (season (string-ascii 20)) (year uint) (produce-type (string-ascii 50)))
  (map-get? seasonal-forecasts { season: season, year: year, produce-type: produce-type })
)

(define-read-only (get-produce-category (produce-type (string-ascii 50)))
  (map-get? produce-categories { produce-type: produce-type })
)

(define-read-only (get-quality-assessment (harvest-id uint))
  (map-get? quality-assessments { harvest-id: harvest-id })
)

(define-read-only (get-total-harvest-weight)
  (var-get total-harvest-weight)
)

(define-read-only (get-current-season-info)
  {
    season: (var-get current-season),
    year: (var-get current-year)
  }
)

;; Validation Functions
(define-private (is-valid-quality-grade (grade (string-ascii 10)))
  (or (is-eq grade "A")
      (or (is-eq grade "B")
          (is-eq grade "C")))
)

(define-private (is-valid-batch-status (status (string-ascii 20)))
  (or (is-eq status "harvesting")
      (or (is-eq status "processing")
          (or (is-eq status "ready")
              (is-eq status "distributed"))))
)

(define-private (is-valid-season (season (string-ascii 20)))
  (or (is-eq season "spring")
      (or (is-eq season "summer")
          (or (is-eq season "fall")
              (is-eq season "winter"))))
)

;; Public Functions
(define-public (create-harvest-batch (batch-name (string-ascii 50)) (quality-notes (string-ascii 300)))
  (let (
    (batch-id (var-get next-batch-id))
  )
    (asserts! (is-authorized-harvester) ERR-NOT-AUTHORIZED)

    (map-set harvest-batches
      { batch-id: batch-id }
      {
        batch-name: batch-name,
        harvest-date: block-height,
        total-items: u0,
        batch-status: "harvesting",
        quality-notes: quality-notes,
        processing-date: none,
        distribution-date: none
      })

    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

(define-public (record-harvest
  (produce-type (string-ascii 50))
  (variety (string-ascii 50))
  (quantity uint)
  (quality-grade (string-ascii 10))
  (farm-location (string-ascii 100))
  (weather-conditions (string-ascii 100))
  (organic-certified bool)
  (batch-id uint))
  (let (
    (harvest-id (var-get next-harvest-id))
    (batch-data (unwrap! (get-harvest-batch batch-id) ERR-BATCH-NOT-FOUND))
    (current-inventory (default-to
      { available-quantity: u0, reserved-quantity: u0, spoiled-quantity: u0, last-updated: u0, storage-location: "", expiry-estimate: u0 }
      (get-inventory produce-type quality-grade)))
  )
    (asserts! (is-authorized-harvester) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (is-valid-quality-grade quality-grade) ERR-INVALID-QUALITY)
    (asserts! (is-eq (get batch-status batch-data) "harvesting") ERR-BATCH-NOT-FOUND)

    ;; Record harvest
    (map-set harvests
      { harvest-id: harvest-id }
      {
        produce-type: produce-type,
        variety: variety,
        quantity: quantity,
        quality-grade: quality-grade,
        harvest-date: block-height,
        farm-location: farm-location,
        harvester: tx-sender,
        weather-conditions: weather-conditions,
        organic-certified: organic-certified,
        batch-id: batch-id
      })

    ;; Update inventory
    (map-set inventory
      { produce-type: produce-type, quality-grade: quality-grade }
      (merge current-inventory {
        available-quantity: (+ (get available-quantity current-inventory) quantity),
        last-updated: block-height,
        storage-location: farm-location,
        expiry-estimate: (+ block-height u1440) ;; ~10 days estimate
      }))

    ;; Update batch
    (map-set harvest-batches
      { batch-id: batch-id }
      (merge batch-data { total-items: (+ (get total-items batch-data) u1) }))

    ;; Update totals
    (var-set total-harvest-weight (+ (var-get total-harvest-weight) quantity))
    (var-set next-harvest-id (+ harvest-id u1))

    (ok harvest-id)
  )
)

(define-public (assess-quality
  (harvest-id uint)
  (size-rating uint)
  (color-rating uint)
  (freshness-rating uint)
  (defects-noted (string-ascii 200))
  (recommended-use (string-ascii 100)))
  (let (
    (harvest-data (unwrap! (get-harvest harvest-id) ERR-HARVEST-NOT-FOUND))
    (overall-score (/ (+ size-rating color-rating freshness-rating) u3))
  )
    (asserts! (is-authorized-harvester) ERR-NOT-AUTHORIZED)
    (asserts! (and (<= size-rating u5) (>= size-rating u1)) ERR-INVALID-QUALITY)
    (asserts! (and (<= color-rating u5) (>= color-rating u1)) ERR-INVALID-QUALITY)
    (asserts! (and (<= freshness-rating u5) (>= freshness-rating u1)) ERR-INVALID-QUALITY)

    (map-set quality-assessments
      { harvest-id: harvest-id }
      {
        assessed-by: tx-sender,
        assessment-date: block-height,
        size-rating: size-rating,
        color-rating: color-rating,
        freshness-rating: freshness-rating,
        overall-score: (* overall-score u20), ;; Convert to 1-100 scale
        defects-noted: defects-noted,
        recommended-use: recommended-use
      })

    (ok overall-score)
  )
)

(define-public (reserve-inventory
  (produce-type (string-ascii 50))
  (quality-grade (string-ascii 10))
  (quantity uint))
  (let (
    (current-inventory (unwrap! (get-inventory produce-type quality-grade) ERR-HARVEST-NOT-FOUND))
  )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (>= (get available-quantity current-inventory) quantity) ERR-INVENTORY-INSUFFICIENT)

    (map-set inventory
      { produce-type: produce-type, quality-grade: quality-grade }
      (merge current-inventory {
        available-quantity: (- (get available-quantity current-inventory) quantity),
        reserved-quantity: (+ (get reserved-quantity current-inventory) quantity),
        last-updated: block-height
      }))

    (ok true)
  )
)

(define-public (release-reservation
  (produce-type (string-ascii 50))
  (quality-grade (string-ascii 10))
  (quantity uint))
  (let (
    (current-inventory (unwrap! (get-inventory produce-type quality-grade) ERR-HARVEST-NOT-FOUND))
  )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (>= (get reserved-quantity current-inventory) quantity) ERR-INVENTORY-INSUFFICIENT)

    (map-set inventory
      { produce-type: produce-type, quality-grade: quality-grade }
      (merge current-inventory {
        available-quantity: (+ (get available-quantity current-inventory) quantity),
        reserved-quantity: (- (get reserved-quantity current-inventory) quantity),
        last-updated: block-height
      }))

    (ok true)
  )
)

(define-public (record-spoilage
  (produce-type (string-ascii 50))
  (quality-grade (string-ascii 10))
  (quantity uint))
  (let (
    (current-inventory (unwrap! (get-inventory produce-type quality-grade) ERR-HARVEST-NOT-FOUND))
    (total-available (+ (get available-quantity current-inventory) (get reserved-quantity current-inventory)))
  )
    (asserts! (is-authorized-harvester) ERR-NOT-AUTHORIZED)
    (asserts! (>= total-available quantity) ERR-INVENTORY-INSUFFICIENT)

    (map-set inventory
      { produce-type: produce-type, quality-grade: quality-grade }
      (merge current-inventory {
        available-quantity: (if (>= (get available-quantity current-inventory) quantity)
                              (- (get available-quantity current-inventory) quantity)
                              u0),
        reserved-quantity: (if (< (get available-quantity current-inventory) quantity)
                             (- (get reserved-quantity current-inventory)
                                (- quantity (get available-quantity current-inventory)))
                             (get reserved-quantity current-inventory)),
        spoiled-quantity: (+ (get spoiled-quantity current-inventory) quantity),
        last-updated: block-height
      }))

    (ok true)
  )
)

(define-public (update-batch-status (batch-id uint) (new-status (string-ascii 20)))
  (let (
    (batch-data (unwrap! (get-harvest-batch batch-id) ERR-BATCH-NOT-FOUND))
  )
    (asserts! (is-authorized-harvester) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-batch-status new-status) ERR-INVALID-QUALITY)

    (map-set harvest-batches
      { batch-id: batch-id }
      (merge batch-data {
        batch-status: new-status,
        processing-date: (if (is-eq new-status "processing") (some block-height) (get processing-date batch-data)),
        distribution-date: (if (is-eq new-status "distributed") (some block-height) (get distribution-date batch-data))
      }))

    (ok true)
  )
)

(define-public (create-seasonal-forecast
  (season (string-ascii 20))
  (year uint)
  (produce-type (string-ascii 50))
  (expected-yield uint)
  (planting-date uint)
  (expected-harvest-date uint)
  (growing-conditions (string-ascii 200)))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-season season) ERR-INVALID-QUALITY)
    (asserts! (> expected-yield u0) ERR-INVALID-QUANTITY)
    (asserts! (< planting-date expected-harvest-date) ERR-INVALID-DATE)

    (map-set seasonal-forecasts
      { season: season, year: year, produce-type: produce-type }
      {
        expected-yield: expected-yield,
        actual-yield: u0,
        planting-date: planting-date,
        expected-harvest-date: expected-harvest-date,
        growing-conditions: growing-conditions,
        forecast-accuracy: none
      })

    (ok true)
  )
)

(define-public (update-season-info (season (string-ascii 20)) (year uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-season season) ERR-INVALID-QUALITY)

    (var-set current-season season)
    (var-set current-year year)

    (ok true)
  )
)
