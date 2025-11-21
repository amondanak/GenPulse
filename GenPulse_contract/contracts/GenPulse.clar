;; GenPulse - Youth Behavior Tracking Protocol
;; A smart contract for minting synthetic tokens tied to Gen Z consumption patterns,
;; digital preferences, and emerging market trends

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var token-counter uint u0)
(define-data-var trend-counter uint u0)
(define-data-var protocol-paused bool false)

;; Define SIP-010 Fungible Token Trait
(define-fungible-token genpulse-token)

;; Data Maps

;; Store behavior patterns for each user
(define-map user-behavior-profile
  principal
  {
    total-interactions: uint,
    preference-score: uint,
    last-activity: uint,
    reputation: uint
  }
)

;; Store market trends with metadata
(define-map market-trends
  uint ;; trend-id
  {
    trend-name: (string-ascii 50),
    category: (string-ascii 30),
    engagement-score: uint,
    creator: principal,
    timestamp: uint,
    active: bool
  }
)

;; Map users to their tracked trends
(define-map user-trend-engagement
  { user: principal, trend-id: uint }
  {
    engagement-level: uint,
    tokens-earned: uint,
    last-interaction: uint
  }
)

;; Store consumption pattern data
(define-map consumption-patterns
  principal
  {
    digital-spending: uint,
    social-activity: uint,
    content-creation: uint,
    timestamp: uint
  }
)

;; Public Functions

;; Initialize user profile
(define-public (initialize-profile)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? user-behavior-profile caller)) err-already-exists)
    (map-set user-behavior-profile caller
      {
        total-interactions: u0,
        preference-score: u0,
        last-activity: stacks-block-height,
        reputation: u100
      }
    )
    (ok true)
  )
)

;; Record consumption pattern and mint tokens based on activity
(define-public (record-consumption (digital-spending uint) (social-activity uint) (content-creation uint))
  (let
    (
      (caller tx-sender)
      (activity-score (+ (+ digital-spending social-activity) content-creation))
      (tokens-to-mint (/ activity-score u10))
    )
    (asserts! (not (var-get protocol-paused)) err-unauthorized)
    (asserts! (> activity-score u0) err-invalid-amount)

    ;; Update consumption patterns
    (map-set consumption-patterns caller
      {
        digital-spending: digital-spending,
        social-activity: social-activity,
        content-creation: content-creation,
        timestamp: stacks-block-height
      }
    )

    ;; Update user profile
    (match (map-get? user-behavior-profile caller)
      profile (map-set user-behavior-profile caller
        (merge profile {
          total-interactions: (+ (get total-interactions profile) u1),
          preference-score: (+ (get preference-score profile) activity-score),
          last-activity: stacks-block-height
        })
      )
      (map-set user-behavior-profile caller
        {
          total-interactions: u1,
          preference-score: activity-score,
          last-activity: stacks-block-height,
          reputation: u100
        }
      )
    )

    ;; Mint tokens based on activity
    (if (> tokens-to-mint u0)
      (try! (ft-mint? genpulse-token tokens-to-mint caller))
      true
    )

    (ok tokens-to-mint)
  )
)

;; Create a new market trend
(define-public (create-trend (trend-name (string-ascii 50)) (category (string-ascii 30)))
  (let
    (
      (trend-id (+ (var-get trend-counter) u1))
      (caller tx-sender)
    )
    (asserts! (not (var-get protocol-paused)) err-unauthorized)

    (map-set market-trends trend-id
      {
        trend-name: trend-name,
        category: category,
        engagement-score: u0,
        creator: caller,
        timestamp: stacks-block-height,
        active: true
      }
    )

    (var-set trend-counter trend-id)
    (ok trend-id)
  )
)

;; Engage with a trend and earn tokens
(define-public (engage-with-trend (trend-id uint) (engagement-level uint))
  (let
    (
      (caller tx-sender)
      (tokens-to-mint (/ engagement-level u5))
    )
    (asserts! (not (var-get protocol-paused)) err-unauthorized)
    (asserts! (> engagement-level u0) err-invalid-amount)
    (asserts! (is-some (map-get? market-trends trend-id)) err-not-found)

    ;; Update or create engagement record
    (match (map-get? user-trend-engagement { user: caller, trend-id: trend-id })
      existing-engagement (map-set user-trend-engagement { user: caller, trend-id: trend-id }
        {
          engagement-level: (+ (get engagement-level existing-engagement) engagement-level),
          tokens-earned: (+ (get tokens-earned existing-engagement) tokens-to-mint),
          last-interaction: stacks-block-height
        }
      )
      (map-set user-trend-engagement { user: caller, trend-id: trend-id }
        {
          engagement-level: engagement-level,
          tokens-earned: tokens-to-mint,
          last-interaction: stacks-block-height
        }
      )
    )

    ;; Update trend engagement score
    (match (map-get? market-trends trend-id)
      trend (map-set market-trends trend-id
        (merge trend { engagement-score: (+ (get engagement-score trend) engagement-level) })
      )
      false
    )

    ;; Mint tokens
    (if (> tokens-to-mint u0)
      (try! (ft-mint? genpulse-token tokens-to-mint caller))
      true
    )

    (ok tokens-to-mint)
  )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? genpulse-token amount sender recipient))
    (ok true)
  )
)

;; Update user reputation (owner only)
(define-public (update-reputation (user principal) (new-reputation uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? user-behavior-profile user)
      profile (begin
        (map-set user-behavior-profile user (merge profile { reputation: new-reputation }))
        (ok true)
      )
      err-not-found
    )
  )
)

;; Toggle protocol pause state (owner only)
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-paused (not (var-get protocol-paused)))
    (ok (var-get protocol-paused))
  )
)

;; Deactivate a trend (owner or creator only)
(define-public (deactivate-trend (trend-id uint))
  (match (map-get? market-trends trend-id)
    trend (begin
      (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get creator trend))) err-unauthorized)
      (map-set market-trends trend-id (merge trend { active: false }))
      (ok true)
    )
    err-not-found
  )
)

;; Read-Only Functions

;; Get token balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance genpulse-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply genpulse-token))
)

;; Get user behavior profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-behavior-profile user))
)

;; Get consumption pattern
(define-read-only (get-consumption-pattern (user principal))
  (ok (map-get? consumption-patterns user))
)

;; Get trend details
(define-read-only (get-trend (trend-id uint))
  (ok (map-get? market-trends trend-id))
)

;; Get user engagement with specific trend
(define-read-only (get-user-trend-engagement (user principal) (trend-id uint))
  (ok (map-get? user-trend-engagement { user: user, trend-id: trend-id }))
)

;; Get current trend counter
(define-read-only (get-trend-counter)
  (ok (var-get trend-counter))
)

;; Check if protocol is paused
(define-read-only (is-paused)
  (ok (var-get protocol-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Calculate user influence score based on activity and reputation
(define-read-only (calculate-influence-score (user principal))
  (match (map-get? user-behavior-profile user)
    profile (ok (* (get preference-score profile) (get reputation profile)))
    err-not-found
  )
)
