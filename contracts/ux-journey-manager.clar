(define-map customer-journeys
  { customer-id: principal }
  {
    current-stage: (string-ascii 100),
    satisfaction-score: uint,
    touchpoint-count: uint,
    interface-feedback: (string-ascii 500),
    last-interaction: uint
  }
)

(define-map usability-tests
  { test-id: uint }
  {
    test-name: (string-ascii 256),
    completion-rate: uint,
    avg-time-minutes: uint,
    issue-count: uint,
    status: (string-ascii 50)
  }
)

(define-map interface-elements
  { element-id: (string-ascii 100) }
  {
    element-name: (string-ascii 256),
    usability-score: uint,
    user-feedback-count: uint,
    last-updated: uint
  }
)

(define-data-var total-journeys uint u0)
(define-data-var total-tests uint u0)
(define-data-var manager-principal principal tx-sender)

(define-public (register-customer-journey (customer principal) (initial-stage (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (is-none (map-get? customer-journeys { customer-id: customer })) (err u101))
    (map-set customer-journeys
      { customer-id: customer }
      {
        current-stage: initial-stage,
        satisfaction-score: u0,
        touchpoint-count: u0,
        interface-feedback: "",
        last-interaction: u0
      }
    )
    (var-set total-journeys (+ (var-get total-journeys) u1))
    (ok customer)
  )
)

(define-public (update-customer-stage (customer principal) (new-stage (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? customer-journeys { customer-id: customer })
      journey
        (begin
          (map-set customer-journeys
            { customer-id: customer }
            (merge journey { current-stage: new-stage })
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (record-satisfaction (customer principal) (score uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (<= score u100) (err u102))
    (match (map-get? customer-journeys { customer-id: customer })
      journey
        (begin
          (map-set customer-journeys
            { customer-id: customer }
            (merge journey { satisfaction-score: score })
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (log-touchpoint (customer principal))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? customer-journeys { customer-id: customer })
      journey
        (begin
          (map-set customer-journeys
            { customer-id: customer }
            (merge journey { touchpoint-count: (+ (get touchpoint-count journey) u1) })
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (record-interface-feedback (customer principal) (feedback (string-ascii 500)))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? customer-journeys { customer-id: customer })
      journey
        (begin
          (map-set customer-journeys
            { customer-id: customer }
            (merge journey { interface-feedback: feedback })
          )
          (ok true)
        )
      (err u103)
    )
  )
)

(define-public (create-usability-test (test-name (string-ascii 256)) (expected-completion-rate uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (let ((test-id (var-get total-tests)))
      (map-set usability-tests
        { test-id: test-id }
        {
          test-name: test-name,
          completion-rate: expected-completion-rate,
          avg-time-minutes: u0,
          issue-count: u0,
          status: "planning"
        }
      )
      (var-set total-tests (+ (var-get total-tests) u1))
      (ok test-id)
    )
  )
)

(define-public (record-test-result (test-id uint) (completion-rate uint) (avg-time uint) (issues uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (match (map-get? usability-tests { test-id: test-id })
      test
        (begin
          (map-set usability-tests
            { test-id: test-id }
            (merge test
              {
                completion-rate: completion-rate,
                avg-time-minutes: avg-time,
                issue-count: issues,
                status: "completed"
              }
            )
          )
          (ok true)
        )
      (err u104)
    )
  )
)

(define-public (rate-interface-element (element-id (string-ascii 100)) (element-name (string-ascii 256)) (usability-score uint))
  (begin
    (asserts! (is-eq tx-sender (var-get manager-principal)) (err u100))
    (asserts! (<= usability-score u100) (err u102))
    (map-set interface-elements
      { element-id: element-id }
      {
        element-name: element-name,
        usability-score: usability-score,
        user-feedback-count: u0,
        last-updated: u0
      }
    )
    (ok true)
  )
)

(define-read-only (get-customer-journey (customer principal))
  (map-get? customer-journeys { customer-id: customer })
)

(define-read-only (get-usability-test (test-id uint))
  (map-get? usability-tests { test-id: test-id })
)

(define-read-only (get-interface-element (element-id (string-ascii 100)))
  (map-get? interface-elements { element-id: element-id })
)

(define-read-only (get-total-journeys)
  (var-get total-journeys)
)

(define-read-only (get-total-tests)
  (var-get total-tests)
)

