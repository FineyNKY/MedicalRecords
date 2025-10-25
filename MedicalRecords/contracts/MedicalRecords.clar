;; MedicalRecords - Healthcare Data Management Smart Contract
;; A decentralized patient record tracking system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-deployer tx-sender)
(define-constant err-deployer-only (err u100))
(define-constant err-record-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-record-exists (err u103))
(define-constant err-invalid-condition (err u104))

;; Data Variables
(define-data-var record-index uint u0)

;; Record Condition Options
(define-constant CONDITION-ADMITTED u0)
(define-constant CONDITION-TREATMENT u1)
(define-constant CONDITION-OBSERVATION u2)
(define-constant CONDITION-DISCHARGED u3)

;; Data Maps
(define-map medical-records
    { record-id: uint }
    {
        patient-identifier: (string-ascii 100),
        primary-physician: principal,
        attending-physician: principal,
        condition: uint,
        admitted-at: uint,
        last-updated: uint,
        facility-name: (string-ascii 100),
        diagnosis-code: (string-ascii 100)
    }
)

(define-map clinical-notes
    { record-id: uint, note-id: uint }
    {
        physician: principal,
        condition: uint,
        department: (string-ascii 100),
        timestamp: uint,
        observation: (string-ascii 256)
    }
)

(define-map note-tracker
    { record-id: uint }
    { total-notes: uint }
)

(define-map licensed-practitioners
    { practitioner: principal, primary-physician: principal }
    { licensed: bool }
)

;; Read-only functions
(define-read-only (get-medical-record (record-id uint))
    (map-get? medical-records { record-id: record-id })
)

(define-read-only (get-clinical-note (record-id uint) (note-id uint))
    (map-get? clinical-notes { record-id: record-id, note-id: note-id })
)

(define-read-only (get-note-count (record-id uint))
    (default-to { total-notes: u0 } (map-get? note-tracker { record-id: record-id }))
)

(define-read-only (is-practitioner-licensed (practitioner principal) (primary-physician principal))
    (default-to false (get licensed (map-get? licensed-practitioners { practitioner: practitioner, primary-physician: primary-physician })))
)

;; Private functions
(define-private (add-clinical-note (record-id uint))
    (let
        (
            (current-count (get total-notes (get-note-count record-id)))
            (updated-count (+ current-count u1))
        )
        (map-set note-tracker
            { record-id: record-id }
            { total-notes: updated-count }
        )
        updated-count
    )
)

;; Public functions
(define-public (admit-patient (patient-identifier (string-ascii 100)) (facility-name (string-ascii 100)) (diagnosis-code (string-ascii 100)))
    (let
        (
            (record-id (var-get record-index))
        )
        ;; Create medical record entry
        (map-set medical-records
            { record-id: record-id }
            {
                patient-identifier: patient-identifier,
                primary-physician: tx-sender,
                attending-physician: tx-sender,
                condition: CONDITION-ADMITTED,
                admitted-at: burn-block-height,
                last-updated: burn-block-height,
                facility-name: facility-name,
                diagnosis-code: diagnosis-code
            }
        )
        ;; Initialize note tracker
        (map-set note-tracker
            { record-id: record-id }
            { total-notes: u0 }
        )
        ;; Log initial clinical note
        (map-set clinical-notes
            { record-id: record-id, note-id: u0 }
            {
                physician: tx-sender,
                condition: CONDITION-ADMITTED,
                department: facility-name,
                timestamp: burn-block-height,
                observation: "Patient admitted to facility for treatment"
            }
        )
        ;; Increment note tracker
        (add-clinical-note record-id)
        ;; Increment record index
        (var-set record-index (+ record-id u1))
        (ok record-id)
    )
)

(define-public (update-patient-condition (record-id uint) (new-condition uint) (department (string-ascii 100)) (observation (string-ascii 256)))
    (let
        (
            (record-data (unwrap! (get-medical-record record-id) err-record-not-found))
            (next-note (get total-notes (get-note-count record-id)))
        )
        ;; Check if caller is attending physician or licensed practitioner
        (asserts! (or 
            (is-eq tx-sender (get attending-physician record-data))
            (is-practitioner-licensed tx-sender (get primary-physician record-data))
        ) err-access-denied)
        
        ;; Validate condition
        (asserts! (<= new-condition CONDITION-DISCHARGED) err-invalid-condition)
        
        ;; Update medical record
        (map-set medical-records
            { record-id: record-id }
            (merge record-data {
                condition: new-condition,
                last-updated: burn-block-height
            })
        )
        
        ;; Add clinical note entry
        (map-set clinical-notes
            { record-id: record-id, note-id: next-note }
            {
                physician: tx-sender,
                condition: new-condition,
                department: department,
                timestamp: burn-block-height,
                observation: observation
            }
        )
        
        ;; Add clinical note
        (add-clinical-note record-id)
        (ok true)
    )
)

(define-public (transfer-care (record-id uint) (new-physician principal) (department (string-ascii 100)) (observation (string-ascii 256)))
    (let
        (
            (record-data (unwrap! (get-medical-record record-id) err-record-not-found))
            (next-note (get total-notes (get-note-count record-id)))
        )
        ;; Check if caller is attending physician or licensed practitioner
        (asserts! (or 
            (is-eq tx-sender (get attending-physician record-data))
            (is-practitioner-licensed tx-sender (get primary-physician record-data))
        ) err-access-denied)
        
        ;; Update attending physician
        (map-set medical-records
            { record-id: record-id }
            (merge record-data {
                attending-physician: new-physician,
                last-updated: burn-block-height,
                condition: CONDITION-OBSERVATION
            })
        )
        
        ;; Add clinical note entry
        (map-set clinical-notes
            { record-id: record-id, note-id: next-note }
            {
                physician: new-physician,
                condition: CONDITION-OBSERVATION,
                department: department,
                timestamp: burn-block-height,
                observation: observation
            }
        )
        
        ;; Add clinical note
        (add-clinical-note record-id)
        (ok true)
    )
)

(define-public (license-practitioner (practitioner principal))
    (begin
        (map-set licensed-practitioners
            { practitioner: practitioner, primary-physician: tx-sender }
            { licensed: true }
        )
        (ok true)
    )
)

(define-public (revoke-practitioner (practitioner principal))
    (begin
        (map-set licensed-practitioners
            { practitioner: practitioner, primary-physician: tx-sender }
            { licensed: false }
        )
        (ok true)
    )
)