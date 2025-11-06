;; Energy Management Technology Platform
;; Manages system design, hardware installation, software configuration, and optimization

;; Constants
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))

;; Data Variables
(define-data-var system-counter uint u0)
(define-data-var component-counter uint u0)

;; Data Maps
(define-map systems
  { system-id: uint }
  {
    client: principal,
    facility-name: (string-ascii 100),
    design-date: uint,
    designer: principal,
    total-capacity: uint,
    status: (string-ascii 20)
  }
)

(define-map hardware-components
  { component-id: uint }
  {
    system-id: uint,
    component-type: (string-ascii 50),
    manufacturer: (string-ascii 50),
    installation-date: uint,
    installer: principal,
    operational: bool
  }
)

(define-map software-config
  { system-id: uint }
  {
    config-version: (string-ascii 20),
    configuration-data: (string-ascii 500),
    configured-date: uint,
    configurator: principal
  }
)

(define-map optimization-metrics
  { system-id: uint, period: uint }
  {
    efficiency-score: uint,
    energy-savings: uint,
    cost-reduction: uint,
    recorded-date: uint
  }
)

;; Public Functions

(define-public (design-system (facility-name (string-ascii 100)) (total-capacity uint))
  (let
    (
      (system-id (+ (var-get system-counter) u1))
    )
    (map-set systems
      { system-id: system-id }
      {
        client: tx-sender,
        facility-name: facility-name,
        design-date: stacks-block-height,
        designer: tx-sender,
        total-capacity: total-capacity,
        status: "designed"
      }
    )
    (var-set system-counter system-id)
    (ok system-id)
  )
)

(define-public (install-hardware (system-id uint) (component-type (string-ascii 50)) (manufacturer (string-ascii 50)))
  (let
    (
      (component-id (+ (var-get component-counter) u1))
      (system (map-get? systems { system-id: system-id }))
    )
    (asserts! (is-some system) err-not-found)
    (map-set hardware-components
      { component-id: component-id }
      {
        system-id: system-id,
        component-type: component-type,
        manufacturer: manufacturer,
        installation-date: stacks-block-height,
        installer: tx-sender,
        operational: true
      }
    )
    (var-set component-counter component-id)
    (ok component-id)
  )
)

(define-public (configure-software (system-id uint) (config-version (string-ascii 20)) (configuration-data (string-ascii 500)))
  (let
    (
      (system (map-get? systems { system-id: system-id }))
    )
    (asserts! (is-some system) err-not-found)
    (asserts! (is-eq (get client (unwrap-panic system)) tx-sender) err-unauthorized)
    (map-set software-config
      { system-id: system-id }
      {
        config-version: config-version,
        configuration-data: configuration-data,
        configured-date: stacks-block-height,
        configurator: tx-sender
      }
    )
    (map-set systems
      { system-id: system-id }
      (merge (unwrap-panic system) { status: "configured" })
    )
    (ok true)
  )
)

(define-public (record-optimization (system-id uint) (period uint) (efficiency-score uint) (energy-savings uint) (cost-reduction uint))
  (let
    (
      (system (map-get? systems { system-id: system-id }))
    )
    (asserts! (is-some system) err-not-found)
    (map-set optimization-metrics
      { system-id: system-id, period: period }
      {
        efficiency-score: efficiency-score,
        energy-savings: energy-savings,
        cost-reduction: cost-reduction,
        recorded-date: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (update-system-status (system-id uint) (new-status (string-ascii 20)))
  (let
    (
      (system (map-get? systems { system-id: system-id }))
    )
    (asserts! (is-some system) err-not-found)
    (map-set systems
      { system-id: system-id }
      (merge (unwrap-panic system) { status: new-status })
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-system (system-id uint))
  (ok (map-get? systems { system-id: system-id }))
)

(define-read-only (get-hardware-component (component-id uint))
  (ok (map-get? hardware-components { component-id: component-id }))
)

(define-read-only (get-software-config (system-id uint))
  (ok (map-get? software-config { system-id: system-id }))
)

(define-read-only (get-optimization-metrics (system-id uint) (period uint))
  (ok (map-get? optimization-metrics { system-id: system-id, period: period }))
)

(define-read-only (get-system-count)
  (ok (var-get system-counter))
)

(define-read-only (get-component-count)
  (ok (var-get component-counter))
)
