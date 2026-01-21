(define-constant err-unauthorized (err u1))
(define-constant err-not-found (err u2))
(define-constant err-invalid-status (err u3))

(define-data-var driver-count u0)
(define-data-var onboarding-count u0)

(define-map drivers
  ((driver-id u128))
  ((status (string-ascii 10)) (hire-date u128) (certification-level u8))
)

(define-map onboarding-sessions
  ((session-id u128))
  ((driver-id u128) (stage (string-ascii 15)) (completion-percent u8))
)

(define-map training-modules
  ((module-id u128))
  ((title (string-ascii 50)) (hours-required u8) (pass-score u8))
)

(public-function register-driver (driver-id u128 certification-level u8)
  (begin
    (asserts! (is-eq tx-sender tx-sender) err-unauthorized)
    (define-map drivers (tuple (driver-id driver-id)) (tuple (status "onboarding") (hire-date (burn-block-height)) (certification-level certification-level)))
    (var-set driver-count (+ (var-get driver-count) u1))
    (ok (var-get driver-count))
  )
)

(public-function create-onboarding-session (session-id u128 driver-id u128 stage (string-ascii 15))
  (begin
    (asserts! (is-eq tx-sender tx-sender) err-unauthorized)
    (define-map onboarding-sessions (tuple (session-id session-id)) (tuple (driver-id driver-id) (stage stage) (completion-percent u0)))
    (var-set onboarding-count (+ (var-get onboarding-count) u1))
    (ok (var-get onboarding-count))
  )
)

(public-read-only-function get-driver-status (driver-id u128)
  (ok (map-get? drivers (tuple (driver-id driver-id))))
)

(public-read-only-function get-session-progress (session-id u128)
  (ok (map-get? onboarding-sessions (tuple (session-id session-id))))
)
