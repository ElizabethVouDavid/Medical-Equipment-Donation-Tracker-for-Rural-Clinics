(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-STATUS (err u101))
(define-constant ERR-INVALID-DONATION (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-CONDITION-RATING (err u104))

(define-data-var admin principal tx-sender)
(define-map donations 
    { donation-id: uint }
    {
        donor: principal,
        equipment-type: (string-ascii 64),
        serial-number: (string-ascii 64),
        status: (string-ascii 20),
        recipient: principal,
        timestamp: uint,
        qr-code: (string-ascii 128)
    }
)

(define-map donation-milestones
    { donation-id: uint }
    {
        donation-date: uint,
        transit-date: uint,
        receipt-date: uint,
        current-location: (string-ascii 64),
        verified-by: principal
    }
)

(define-map authorized-verifiers principal bool)
(define-data-var donation-counter uint u0)

(define-map condition-assessments
    { assessment-id: uint }
    {
        donation-id: uint,
        assessor: principal,
        condition-rating: uint,
        condition-notes: (string-ascii 256),
        assessment-stage: (string-ascii 20),
        assessment-timestamp: uint
    }
)

(define-data-var assessment-counter uint u0)

(define-public (initialize-contract (verifier principal))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

(define-public (add-verifier (new-verifier principal))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (map-set authorized-verifiers new-verifier true)
        (ok true)
    )
)

(define-public (create-donation (equipment-type (string-ascii 64)) (serial-number (string-ascii 64)) (recipient principal))
    (let 
        (
            (donation-id (+ (var-get donation-counter) u1))

            (qr-code (concat "DON-" serial-number))
        )
        (asserts! (is-none (map-get? donations {donation-id: donation-id})) ERR-ALREADY-EXISTS)
        (var-set donation-counter donation-id)
        (map-set donations
            {donation-id: donation-id}
            {
                donor: tx-sender,
                equipment-type: equipment-type,
                serial-number: serial-number,
                status: "donated",
                recipient: recipient,
                timestamp: stacks-block-height,
                qr-code: qr-code
            }
        )
        (map-set donation-milestones
            {donation-id: donation-id}
            {
                donation-date: stacks-block-height,
                transit-date: u0,
                receipt-date: u0,
                current-location: "donor-facility",
                verified-by: tx-sender
            }
        )
        (ok donation-id)
    )
)

(define-public (update-status (donation-id uint) (new-status (string-ascii 20)) (location (string-ascii 64)))
    (let 
        ((donation (unwrap! (map-get? donations {donation-id: donation-id}) ERR-INVALID-DONATION))
         (milestone (unwrap! (map-get? donation-milestones {donation-id: donation-id}) ERR-INVALID-DONATION)))
        (asserts! (default-to false (map-get? authorized-verifiers tx-sender)) ERR-NOT-AUTHORIZED)
        (map-set donations
            {donation-id: donation-id}
            (merge donation {status: new-status})
        )
        (map-set donation-milestones
            {donation-id: donation-id}
            (merge milestone 
                {
                    current-location: location,
                    verified-by: tx-sender,
                    transit-date: (if (is-eq new-status "in-transit") stacks-block-height (get transit-date milestone)),
                    receipt-date: (if (is-eq new-status "received") stacks-block-height (get receipt-date milestone))
                }
            )
        )
        (ok true)
    )
)

(define-read-only (get-donation-details (donation-id uint))
    (map-get? donations {donation-id: donation-id})
)

(define-read-only (get-donation-milestones (donation-id uint))
    (map-get? donation-milestones {donation-id: donation-id})
)

(define-read-only (verify-qr-code (donation-id uint) (qr-code (string-ascii 128)))
    (let ((donation (unwrap! (map-get? donations {donation-id: donation-id}) ERR-INVALID-DONATION)))
        (ok (is-eq (get qr-code donation) qr-code))
    )
)

(define-public (record-condition-assessment (donation-id uint) (condition-rating uint) (condition-notes (string-ascii 256)) (assessment-stage (string-ascii 20)))
    (let 
        (
            (assessment-id (+ (var-get assessment-counter) u1))
            (donation (unwrap! (map-get? donations {donation-id: donation-id}) ERR-INVALID-DONATION))
        )
        (asserts! (default-to false (map-get? authorized-verifiers tx-sender)) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= condition-rating u1) (<= condition-rating u5)) ERR-INVALID-CONDITION-RATING)
        (var-set assessment-counter assessment-id)
        (map-set condition-assessments
            {assessment-id: assessment-id}
            {
                donation-id: donation-id,
                assessor: tx-sender,
                condition-rating: condition-rating,
                condition-notes: condition-notes,
                assessment-stage: assessment-stage,
                assessment-timestamp: stacks-block-height
            }
        )
        (ok assessment-id)
    )
)

(define-read-only (get-condition-assessment (assessment-id uint))
    (map-get? condition-assessments {assessment-id: assessment-id})
)

(define-read-only (get-latest-condition-rating (donation-id uint))
    (let 
        (
            (current-counter (var-get assessment-counter))
        )
        (fold get-latest-assessment-for-donation 
            (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20)
            {latest-rating: u0, latest-timestamp: u0, target-donation: donation-id, counter: current-counter}
        )
    )
)

(define-private (get-latest-assessment-for-donation (index uint) (acc {latest-rating: uint, latest-timestamp: uint, target-donation: uint, counter: uint}))
    (let
        (
            (assessment-id (- (get counter acc) (- index u1)))
            (assessment (map-get? condition-assessments {assessment-id: assessment-id}))
        )
        (match assessment
            assessment-data
            (if (and
                    (is-eq (get donation-id assessment-data) (get target-donation acc))
                    (> (get assessment-timestamp assessment-data) (get latest-timestamp acc)))
                (merge acc {
                    latest-rating: (get condition-rating assessment-data),
                    latest-timestamp: (get assessment-timestamp assessment-data)
                })
                acc)
            acc
        )
    )
)

(define-read-only (get-donor-donations (donor principal))
    (let ((current-counter (var-get donation-counter)))
        (get donations (fold collect-donor-donation
            (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20)
            {donations: (list u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0), index: u0, donor: donor, counter: current-counter}
        ))
    )
)

(define-private (collect-donor-donation (donation-id uint) (acc {donations: (list 20 uint), index: uint, donor: principal, counter: uint}))
    (let ((donation (map-get? donations {donation-id: donation-id})))
        (match donation
            donation-data
            (if (and (is-eq (get donor donation-data) (get donor acc)) (< (get index acc) u20))
                {donations: (unwrap-panic (replace-at? (get donations acc) (get index acc) donation-id)), index: (+ (get index acc) u1), donor: (get donor acc), counter: (get counter acc)}
                acc)
            acc
        )
    )
)

(define-read-only (get-recipient-donations (recipient principal))
    (let ((current-counter (var-get donation-counter)))
        (get donations (fold collect-recipient-donation
            (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20)
            {donations: (list u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0 u0), index: u0, recipient: recipient, counter: current-counter}
        ))
    )
)

(define-private (collect-recipient-donation (donation-id uint) (acc {donations: (list 20 uint), index: uint, recipient: principal, counter: uint}))
    (let ((donation (map-get? donations {donation-id: donation-id})))
        (match donation
            donation-data
            (if (and (is-eq (get recipient donation-data) (get recipient acc)) (< (get index acc) u20))
                {donations: (unwrap-panic (replace-at? (get donations acc) (get index acc) donation-id)), index: (+ (get index acc) u1), recipient: (get recipient acc), counter: (get counter acc)}
                acc)
            acc
        )
    )
)

(define-public (recall-donation (donation-id uint))
     (let ((donation (unwrap! (map-get? donations {donation-id: donation-id}) ERR-INVALID-DONATION)))
         (asserts! (is-eq tx-sender (get donor donation)) ERR-NOT-AUTHORIZED)
         (asserts! (not (is-eq (get status donation) "received")) ERR-INVALID-STATUS)
         (map-set donations
             {donation-id: donation-id}
             (merge donation {status: "recalled"})
         )
         (ok true)
     )
 )

(define-public (transfer-donation (donation-id uint) (new-recipient principal))
     (let ((donation (unwrap! (map-get? donations {donation-id: donation-id}) ERR-INVALID-DONATION)))
         (asserts! (is-eq tx-sender (get recipient donation)) ERR-NOT-AUTHORIZED)
         (asserts! (is-eq (get status donation) "received") ERR-INVALID-STATUS)
         (map-set donations
             {donation-id: donation-id}
             (merge donation {recipient: new-recipient, status: "transferred"})
         )
         (ok true)
     )
 )