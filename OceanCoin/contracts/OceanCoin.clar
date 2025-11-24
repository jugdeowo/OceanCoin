;; OceanCoin - SIP-010 Compliant Fungible Token
;; A marine-themed fungible token for the Stacks ecosystem

;; SIP-010 Trait Definition
(define-trait sip-010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; Constants
(define-constant captain tx-sender)
(define-constant err-captain-only (err u200))
(define-constant err-not-wave-owner (err u201))
(define-constant err-insufficient-waves (err u202))
(define-constant err-invalid-depth (err u203))

;; Ocean Configuration
(define-constant ocean-name "OceanCoin")
(define-constant ocean-symbol "OCEAN")
(define-constant ocean-decimals u6)
(define-constant ocean-uri (some u"https://oceancoin.io/marine-metadata.json"))

;; Total waves: 5,000,000,000 OCEAN (with 6 decimals)
(define-constant total-waves u5000000000000000)

;; Data Variables
(define-data-var ocean-total-waves uint total-waves)

;; Data Maps
(define-map wave-holdings principal uint)
(define-map wave-permissions {sailor: principal, navigator: principal} uint)

;; Initialize ocean with total waves to captain
(map-set wave-holdings captain total-waves)

;; SIP-010 Functions

;; Send waves across the ocean
(define-public (transfer (depth uint) (sailor principal) (destination principal) (message (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sailor) err-not-wave-owner)
    (asserts! (> depth u0) err-invalid-depth)
    (let
      (
        (sailor-waves (check-wave-balance sailor))
      )
      (asserts! (>= sailor-waves depth) err-insufficient-waves)
      (map-set wave-holdings sailor (- sailor-waves depth))
      (map-set wave-holdings destination (+ (check-wave-balance destination) depth))
      (print {type: "wave-transfer", sailor: sailor, destination: destination, depth: depth, message: message})
      (ok true)
    )
  )
)

;; Get ocean name
(define-read-only (get-name)
  (ok ocean-name)
)

;; Get ocean symbol
(define-read-only (get-symbol)
  (ok ocean-symbol)
)

;; Get ocean decimals
(define-read-only (get-decimals)
  (ok ocean-decimals)
)

;; Get wave balance
(define-read-only (get-balance (sailor principal))
  (ok (check-wave-balance sailor))
)

;; Get total waves
(define-read-only (get-total-supply)
  (ok (var-get ocean-total-waves))
)

;; Get ocean URI
(define-read-only (get-token-uri)
  (ok ocean-uri)
)

;; Helper Functions

;; Internal function to check wave balance
(define-private (check-wave-balance (sailor principal))
  (default-to u0 (map-get? wave-holdings sailor))
)

;; Create new waves (only captain)
(define-public (mint (depth uint) (destination principal))
  (begin
    (asserts! (is-eq tx-sender captain) err-captain-only)
    (asserts! (> depth u0) err-invalid-depth)
    (map-set wave-holdings destination (+ (check-wave-balance destination) depth))
    (var-set ocean-total-waves (+ (var-get ocean-total-waves) depth))
    (print {type: "wave-creation", destination: destination, depth: depth})
    (ok true)
  )
)

;; Evaporate waves
(define-public (burn (depth uint))
  (let
    (
      (sailor-waves (check-wave-balance tx-sender))
    )
    (asserts! (> depth u0) err-invalid-depth)
    (asserts! (>= sailor-waves depth) err-insufficient-waves)
    (map-set wave-holdings tx-sender (- sailor-waves depth))
    (var-set ocean-total-waves (- (var-get ocean-total-waves) depth))
    (print {type: "wave-evaporation", sailor: tx-sender, depth: depth})
    (ok true)
  )
)

;; Navigate waves from permission
(define-public (transfer-from (depth uint) (sailor principal) (destination principal))
  (let
    (
      (permission-depth (check-navigation-rights sailor tx-sender))
      (sailor-waves (check-wave-balance sailor))
    )
    (asserts! (> depth u0) err-invalid-depth)
    (asserts! (>= permission-depth depth) err-insufficient-waves)
    (asserts! (>= sailor-waves depth) err-insufficient-waves)
    (map-set wave-permissions {sailor: sailor, navigator: tx-sender} (- permission-depth depth))
    (map-set wave-holdings sailor (- sailor-waves depth))
    (map-set wave-holdings destination (+ (check-wave-balance destination) depth))
    (print {type: "wave-navigation", sailor: sailor, navigator: tx-sender, destination: destination, depth: depth})
    (ok true)
  )
)

;; Grant navigation rights
(define-public (approve (navigator principal) (depth uint))
  (begin
    (asserts! (> depth u0) err-invalid-depth)
    (map-set wave-permissions {sailor: tx-sender, navigator: navigator} depth)
    (print {type: "navigation-grant", sailor: tx-sender, navigator: navigator, depth: depth})
    (ok true)
  )
)

;; Check navigation rights
(define-read-only (get-allowance (sailor principal) (navigator principal))
  (default-to u0 (map-get? wave-permissions {sailor: sailor, navigator: navigator}))
)

;; Get captain address
(define-read-only (get-contract-owner)
  (ok captain)
)

;; Internal helper to check navigation rights
(define-private (check-navigation-rights (sailor principal) (navigator principal))
  (default-to u0 (map-get? wave-permissions {sailor: sailor, navigator: navigator}))
)