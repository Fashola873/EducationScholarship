;; education-scholarship-program.clar - Secure educational scholarship distribution system
;; Enhanced with performance tracking, fund allocation, and recipient verification

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_STATE (err u102))
(define-constant ERR_INSUFFICIENT_FUNDS (err u103))
(define-constant ERR_INVALID_INPUT (err u104))
(define-constant ERR_DUPLICATE_ENTRY (err u105))
(define-constant ERR_AMOUNT_EXCEEDS_LIMIT (err u106))
(define-constant ERR_PERFORMANCE_REQUIREMENT_NOT_MET (err u107))

;; Constants
(define-constant INSTITUTION_TYPES {university: u1, foundation: u2, auditor: u3})
(define-constant PROGRAM_STATUS {active: u1, suspended: u2, completed: u3})
(define-constant MAX_SCHOLARSHIP_AMOUNT u500000000) ;; 500 million STX max per scholarship
(define-constant MIN_GPA_REQUIREMENT u300) ;; 3.0 GPA requirement (represented as 300)
(define-constant ZERO_ADDRESS 'SP000000000000000000002Q6VF78)

;; Data variables
(define-data-var program-admin principal tx-sender)
(define-data-var program-counter uint u0)
(define-data-var total-awarded uint u0)
(define-data-var total-recipients uint u0)

;; Data maps
(define-map institutions principal {
  institution-type: uint,
  verified: bool,
  name: (string-utf8 50),
  accredited: bool,
  created-at: uint
})

(define-map scholarship-programs uint {
  name: (string-utf8 50),
  administrator: principal,
  total-budget: uint,
  allocated-amount: uint,
  awarded-amount: uint,
  status: uint,
  field-of-study: (string-utf8 50),
  created-at: uint,
  updated-at: uint
})

(define-map scholarship-recipients {program-id: uint, recipient-id: (string-utf8 30)} {
  name: (string-utf8 50),
  institution: principal,
  scholarship-amount: uint,
  awarded-amount: uint,
  gpa: uint,
  verified: bool,
  created-at: uint
})

(define-map disbursement-records {program-id: uint, disbursement-id: uint} {
  recipient-id: (string-utf8 30),
  amount: uint,
  gpa-verified: bool,
  timestamp: uint
})

(define-data-var disbursement-counter uint u0)

;; Read-only functions
(define-read-only (get-institution (institution principal))
  (map-get? institutions institution))

(define-read-only (get-scholarship-program (program-id uint))
  (map-get? scholarship-programs program-id))

(define-read-only (get-recipient (program-id uint) (recipient-id (string-utf8 30)))
  (map-get? scholarship-recipients {program-id: program-id, recipient-id: recipient-id}))

(define-read-only (get-total-awarded)
  (var-get total-awarded))

(define-read-only (get-total-recipients)
  (var-get total-recipients))

;; Helper functions
(define-private (is-admin)
  (is-eq tx-sender (var-get program-admin)))

(define-private (is-verified-institution)
  (match (get-institution tx-sender)
    inst (and (is-eq (get institution-type inst) (get university INSTITUTION_TYPES))
              (get verified inst)
              (get accredited inst))
    false))

(define-private (validate-string-50 (input (string-utf8 50)))
  (and (> (len input) u0) (<= (len input) u50)))

(define-private (validate-string-30 (input (string-utf8 30)))
  (and (> (len input) u0) (<= (len input) u30)))

(define-private (validate-principal-address (input principal))
  (not (is-eq input ZERO_ADDRESS)))

(define-private (validate-amount (amount uint))
  (and (> amount u0) (<= amount MAX_SCHOLARSHIP_AMOUNT)))

(define-private (validate-gpa (gpa uint))
  (and (>= gpa MIN_GPA_REQUIREMENT) (<= gpa u400)))

;; Public functions
(define-public (register-institution (institution-type uint) (name (string-utf8 50)))
  (begin
    (asserts! (and (>= institution-type (get university INSTITUTION_TYPES))
                   (<= institution-type (get auditor INSTITUTION_TYPES)))
              ERR_UNAUTHORIZED)
    (asserts! (validate-string-50 name) ERR_INVALID_INPUT)
    (asserts! (is-none (get-institution tx-sender)) ERR_DUPLICATE_ENTRY)
    (map-set institutions tx-sender {
      institution-type: institution-type,
      verified: false,
      name: name,
      accredited: false,
      created-at: stacks-block-height
    })
    (ok true)))

(define-public (create-scholarship-program (name (string-utf8 50)) (budget uint) (field-of-study (string-utf8 50)))
  (begin
    (asserts! (is-verified-institution) ERR_UNAUTHORIZED)
    (asserts! (validate-string-50 name) ERR_INVALID_INPUT)
    (asserts! (validate-amount budget) ERR_INVALID_INPUT)
    (asserts! (validate-string-50 field-of-study) ERR_INVALID_INPUT)
    (let ((program-id (+ (var-get program-counter) u1)))
      (var-set program-counter program-id)
      (map-set scholarship-programs program-id {
        name: name,
        administrator: tx-sender,
        total-budget: budget,
        allocated-amount: u0,
        awarded-amount: u0,
        status: (get active PROGRAM_STATUS),
        field-of-study: field-of-study,
        created-at: stacks-block-height,
        updated-at: stacks-block-height
      })
      (ok program-id))))

(define-public (fund-scholarship-program (program-id uint) (amount uint))
  (let ((program (unwrap! (get-scholarship-program program-id) ERR_NOT_FOUND)))
    (asserts! (is-eq (get status program) (get active PROGRAM_STATUS)) ERR_INVALID_STATE)
    (asserts! (validate-amount amount) ERR_INVALID_INPUT)
    (asserts! (<= (+ (get allocated-amount program) amount) (get total-budget program)) ERR_AMOUNT_EXCEEDS_LIMIT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set scholarship-programs program-id (merge program {
      allocated-amount: (+ (get allocated-amount program) amount),
      updated-at: stacks-block-height
    }))
    (ok true)))

(define-public (register-scholarship-recipient 
                (program-id uint)
                (recipient-id (string-utf8 30))
                (name (string-utf8 50))
                (scholarship-amount uint)
                (gpa uint))
  (let ((program (unwrap! (get-scholarship-program program-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get administrator program)) ERR_UNAUTHORIZED)
    (asserts! (validate-string-30 recipient-id) ERR_INVALID_INPUT)
    (asserts! (validate-string-50 name) ERR_INVALID_INPUT)
    (asserts! (validate-amount scholarship-amount) ERR_INVALID_INPUT)
    (asserts! (validate-gpa gpa) ERR_INVALID_INPUT)
    (asserts! (<= (+ (get awarded-amount program) scholarship-amount) (get allocated-amount program)) ERR_INSUFFICIENT_FUNDS)
    (asserts! (is-none (get-recipient program-id recipient-id)) ERR_DUPLICATE_ENTRY)
    (map-set scholarship-recipients {program-id: program-id, recipient-id: recipient-id} {
      name: name,
      institution: tx-sender,
      scholarship-amount: scholarship-amount,
      awarded-amount: u0,
      gpa: gpa,
      verified: false,
      created-at: stacks-block-height
    })
    (var-set total-recipients (+ (var-get total-recipients) u1))
    (ok true)))

(define-public (disburse-scholarship 
                (program-id uint)
                (recipient-id (string-utf8 30))
                (amount uint)
                (gpa-verified bool))
  (let ((program (unwrap! (get-scholarship-program program-id) ERR_NOT_FOUND))
        (recipient (unwrap! (get-recipient program-id recipient-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get administrator program)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status program) (get active PROGRAM_STATUS)) ERR_INVALID_STATE)
    (asserts! (validate-amount amount) ERR_INVALID_INPUT)
    (asserts! (or gpa-verified (>= (get gpa recipient) MIN_GPA_REQUIREMENT)) ERR_PERFORMANCE_REQUIREMENT_NOT_MET)
    (asserts! (<= amount (- (get scholarship-amount recipient) (get awarded-amount recipient))) ERR_INSUFFICIENT_FUNDS)
    
    ;; Update recipient record
    (map-set scholarship-recipients {program-id: program-id, recipient-id: recipient-id}
      (merge recipient {awarded-amount: (+ (get awarded-amount recipient) amount)}))
    
    ;; Update program record
    (map-set scholarship-programs program-id
      (merge program {
        awarded-amount: (+ (get awarded-amount program) amount),
        updated-at: stacks-block-height
      }))
    
    ;; Log disbursement
    (let ((disbursement-id (+ (var-get disbursement-counter) u1)))
      (var-set disbursement-counter disbursement-id)
      (map-set disbursement-records {program-id: program-id, disbursement-id: disbursement-id} {
        recipient-id: recipient-id,
        amount: amount,
        gpa-verified: gpa-verified,
        timestamp: stacks-block-height
      })
      (var-set total-awarded (+ (var-get total-awarded) amount))
      (ok true))))

(define-public (complete-scholarship-program (program-id uint))
  (let ((program (unwrap! (get-scholarship-program program-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get administrator program)) ERR_UNAUTHORIZED)
    (map-set scholarship-programs program-id
      (merge program {
        status: (get completed PROGRAM_STATUS),
        updated-at: stacks-block-height
      }))
    (ok true)))

;; Admin functions
(define-public (verify-institution (institution principal))
  (begin
    (asserts! (is-admin) ERR_UNAUTHORIZED)
    (asserts! (validate-principal-address institution) ERR_INVALID_INPUT)
    (let ((inst-data (unwrap! (get-institution institution) ERR_NOT_FOUND)))
      (map-set institutions institution (merge inst-data {verified: true}))
      (ok true))))

(define-public (accredit-institution (institution principal))
  (begin
    (asserts! (is-admin) ERR_UNAUTHORIZED)
    (asserts! (validate-principal-address institution) ERR_INVALID_INPUT)
    (let ((inst-data (unwrap! (get-institution institution) ERR_NOT_FOUND)))
      (asserts! (get verified inst-data) ERR_INVALID_STATE)
      (map-set institutions institution (merge inst-data {accredited: true}))
      (ok true))))

(define-public (transfer-program-admin (new-admin principal))
  (begin
    (asserts! (is-admin) ERR_UNAUTHORIZED)
    (asserts! (validate-principal-address new-admin) ERR_INVALID_INPUT)
    (var-set program-admin new-admin)
    (ok true)))
