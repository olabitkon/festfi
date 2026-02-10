;; FestFi - Blockchain Music Festival Rewards System
;; A loyalty token platform for music festival attendees

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-reward-not-found (err u104))
(define-constant err-reward-unavailable (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-invalid-reward (err u107))
(define-constant err-distribution-paused (err u108))
(define-constant err-invalid-tier (err u109))
(define-constant err-attendee-not-found (err u110))

;; Token configuration
(define-constant token-name "FestFi Loyalty Token")
(define-constant token-symbol "FEST")
(define-constant token-decimals u6)
(define-constant max-supply u1000000000000) ;; 1 million tokens with 6 decimals

;; Data Variables
(define-data-var total-supply uint u0)
(define-data-var distribution-active bool true)
(define-data-var reward-id-nonce uint u0)
(define-data-var festival-season uint u1)

;; Data Maps

;; Track token balances for each attendee
(define-map token-balances principal uint)

;; Store attendee profile information
(define-map attendee-profiles
  principal
  {
    total-earned: uint,
    total-spent: uint,
    check-ins: uint,
    tier: (string-ascii 20),
    joined-at: uint
  }
)

;; Reward catalog with details
(define-map rewards
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    cost: uint,
    tier: (string-ascii 20),
    available: bool,
    total-redeemed: uint
  }
)

;; Track redemption history
(define-map redemptions
  { attendee: principal, reward-id: uint }
  {
    redeemed-at: uint,
    season: uint
  }
)

;; Track daily check-ins to prevent double claiming
(define-map daily-checkins
  { attendee: principal, day: uint }
  bool
)

;; Track early bird claims
(define-map early-bird-claimed
  { attendee: principal, season: uint }
  bool
)

;; Track merchandise purchase rewards
(define-map merch-purchases
  { attendee: principal, purchase-id: uint }
  uint
)

;; Social engagement tracking
(define-map social-engagement
  { attendee: principal, activity-type: (string-ascii 20) }
  uint
)

;; Read-only functions

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? token-balances account)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-token-name)
  (ok token-name)
)

(define-read-only (get-token-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-attendee-profile (attendee principal))
  (ok (map-get? attendee-profiles attendee))
)

(define-read-only (get-reward-details (reward-id uint))
  (ok (map-get? rewards reward-id))
)

(define-read-only (has-redeemed (attendee principal) (reward-id uint))
  (ok (is-some (map-get? redemptions { attendee: attendee, reward-id: reward-id })))
)

(define-read-only (get-daily-checkin (attendee principal) (day uint))
  (ok (default-to false (map-get? daily-checkins { attendee: attendee, day: day })))
)

(define-read-only (is-distribution-active)
  (ok (var-get distribution-active))
)

(define-read-only (get-current-season)
  (ok (var-get festival-season))
)

;; Private functions

(define-private (mint-tokens (recipient principal) (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances recipient)))
      (new-balance (+ current-balance amount))
      (new-supply (+ (var-get total-supply) amount))
    )
    (asserts! (<= new-supply max-supply) err-invalid-amount)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-supply)
    (ok true)
  )
)

(define-private (burn-tokens (account principal) (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances account)))
    )
    (asserts! (>= current-balance amount) err-insufficient-balance)
    (map-set token-balances account (- current-balance amount))
    (var-set total-supply (- (var-get total-supply) amount))
    (ok true)
  )
)

(define-private (update-attendee-earned (attendee principal) (amount uint))
  (let
    (
      (profile (default-to
        { total-earned: u0, total-spent: u0, check-ins: u0, tier: "bronze", joined-at: stacks-block-height }
        (map-get? attendee-profiles attendee)
      ))
    )
    (map-set attendee-profiles attendee (merge profile { total-earned: (+ (get total-earned profile) amount) }))
    true
  )
)

(define-private (update-attendee-spent (attendee principal) (amount uint))
  (let
    (
      (profile (default-to
        { total-earned: u0, total-spent: u0, check-ins: u0, tier: "bronze", joined-at: stacks-block-height }
        (map-get? attendee-profiles attendee)
      ))
    )
    (map-set attendee-profiles attendee (merge profile { total-spent: (+ (get total-spent profile) amount) }))
    true
  )
)

;; Public functions

;; Initialize attendee profile
(define-public (register-attendee)
  (let
    (
      (attendee tx-sender)
    )
    (asserts! (is-none (map-get? attendee-profiles attendee)) err-already-claimed)
    (map-set attendee-profiles attendee
      {
        total-earned: u0,
        total-spent: u0,
        check-ins: u0,
        tier: "bronze",
        joined-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Claim early bird bonus for purchasing tickets early
(define-public (claim-early-bird-bonus (bonus-amount uint))
  (let
    (
      (attendee tx-sender)
      (current-season (var-get festival-season))
    )
    (asserts! (var-get distribution-active) err-distribution-paused)
    (asserts! (> bonus-amount u0) err-invalid-amount)
    (asserts! (is-none (map-get? early-bird-claimed { attendee: attendee, season: current-season })) err-already-claimed)
    (try! (mint-tokens attendee bonus-amount))
    (update-attendee-earned attendee bonus-amount)
    (map-set early-bird-claimed { attendee: attendee, season: current-season } true)
    (ok true)
  )
)

;; Daily check-in rewards for attending festival
(define-public (claim-daily-checkin (day uint) (reward-amount uint))
  (let
    (
      (attendee tx-sender)
    )
    (asserts! (var-get distribution-active) err-distribution-paused)
    (asserts! (> reward-amount u0) err-invalid-amount)
    (asserts! (not (default-to false (map-get? daily-checkins { attendee: attendee, day: day }))) err-already-claimed)
    (try! (mint-tokens attendee reward-amount))
    (update-attendee-earned attendee reward-amount)
    (map-set daily-checkins { attendee: attendee, day: day } true)
    ;; Update check-in count in profile
    (let
      (
        (profile (unwrap! (map-get? attendee-profiles attendee) err-attendee-not-found))
      )
      (map-set attendee-profiles attendee (merge profile { check-ins: (+ (get check-ins profile) u1) }))
    )
    (ok true)
  )
)

;; Reward for merchandise purchases
(define-public (claim-merch-reward (purchase-id uint) (reward-amount uint))
  (let
    (
      (attendee tx-sender)
    )
    (asserts! (var-get distribution-active) err-distribution-paused)
    (asserts! (> reward-amount u0) err-invalid-amount)
    (asserts! (is-none (map-get? merch-purchases { attendee: attendee, purchase-id: purchase-id })) err-already-claimed)
    (try! (mint-tokens attendee reward-amount))
    (update-attendee-earned attendee reward-amount)
    (map-set merch-purchases { attendee: attendee, purchase-id: purchase-id } reward-amount)
    (ok true)
  )
)

;; Social engagement rewards
(define-public (claim-social-reward (activity-type (string-ascii 20)) (reward-amount uint))
  (let
    (
      (attendee tx-sender)
      (current-claims (default-to u0 (map-get? social-engagement { attendee: attendee, activity-type: activity-type })))
    )
    (asserts! (var-get distribution-active) err-distribution-paused)
    (asserts! (> reward-amount u0) err-invalid-amount)
    (asserts! (< current-claims u5) err-already-claimed) ;; Max 5 claims per activity type
    (try! (mint-tokens attendee reward-amount))
    (update-attendee-earned attendee reward-amount)
    (map-set social-engagement { attendee: attendee, activity-type: activity-type } (+ current-claims u1))
    (ok true)
  )
)

;; Redeem tokens for rewards
(define-public (redeem-reward (reward-id uint))
  (let
    (
      (attendee tx-sender)
      (reward (unwrap! (map-get? rewards reward-id) err-reward-not-found))
      (reward-cost (get cost reward))
      (current-season (var-get festival-season))
    )
    (asserts! (get available reward) err-reward-unavailable)
    (asserts! (is-none (map-get? redemptions { attendee: attendee, reward-id: reward-id })) err-already-claimed)
    (try! (burn-tokens attendee reward-cost))
    (update-attendee-spent attendee reward-cost)
    (map-set redemptions { attendee: attendee, reward-id: reward-id }
      {
        redeemed-at: stacks-block-height,
        season: current-season
      }
    )
    ;; Update reward redemption count
    (map-set rewards reward-id (merge reward { total-redeemed: (+ (get total-redeemed reward) u1) }))
    (ok true)
  )
)

;; Update attendee tier based on activity
(define-public (update-tier (new-tier (string-ascii 20)))
  (let
    (
      (attendee tx-sender)
      (profile (unwrap! (map-get? attendee-profiles attendee) err-attendee-not-found))
    )
    (map-set attendee-profiles attendee (merge profile { tier: new-tier }))
    (ok true)
  )
)

;; Admin functions

;; Create new reward in catalog
(define-public (create-reward (name (string-ascii 50)) (description (string-ascii 200)) (cost uint) (tier (string-ascii 20)))
  (let
    (
      (reward-id (+ (var-get reward-id-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> cost u0) err-invalid-amount)
    (map-set rewards reward-id
      {
        name: name,
        description: description,
        cost: cost,
        tier: tier,
        available: true,
        total-redeemed: u0
      }
    )
    (var-set reward-id-nonce reward-id)
    (ok reward-id)
  )
)

;; Update reward availability
(define-public (toggle-reward-availability (reward-id uint))
  (let
    (
      (reward (unwrap! (map-get? rewards reward-id) err-reward-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set rewards reward-id (merge reward { available: (not (get available reward)) }))
    (ok true)
  )
)

;; Update reward cost
(define-public (update-reward-cost (reward-id uint) (new-cost uint))
  (let
    (
      (reward (unwrap! (map-get? rewards reward-id) err-reward-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-cost u0) err-invalid-amount)
    (map-set rewards reward-id (merge reward { cost: new-cost }))
    (ok true)
  )
)

;; Toggle distribution active status
(define-public (toggle-distribution)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set distribution-active (not (var-get distribution-active)))
    (ok (var-get distribution-active))
  )
)

;; Advance to next festival season
(define-public (advance-season)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set festival-season (+ (var-get festival-season) u1))
    (ok (var-get festival-season))
  )
)

;; Admin mint for special promotions
(define-public (admin-mint (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (mint-tokens recipient amount))
    (update-attendee-earned recipient amount)
    (ok true)
  )
)

;; Transfer tokens between attendees
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (let
    (
      (sender-balance (default-to u0 (map-get? token-balances sender)))
    )
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    (map-set token-balances sender (- sender-balance amount))
    (map-set token-balances recipient (+ (default-to u0 (map-get? token-balances recipient)) amount))
    (ok true)
  )
)

;; title: festfi-rewards
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

