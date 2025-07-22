(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-STATUS (err u101))
(define-constant ERR-INVALID-DONATION (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))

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