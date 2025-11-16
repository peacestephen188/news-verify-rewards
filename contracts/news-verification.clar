;; News Verification Smart Contract
;; A token-powered anti-fake news reward application

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-self-verification (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-low-reputation (err u108))
(define-constant err-invalid-input (err u109))

;; Token economics constants
(define-constant base-reward u100)
(define-constant penalty-amount u50)
(define-constant min-reputation u10)
(define-constant max-reputation u1000)
(define-constant initial-reputation u50)

;; Status types
(define-constant status-pending u1)
(define-constant status-verified u2)
(define-constant status-disputed u3)
(define-constant status-debunked u4)

;; Verdict types
(define-constant verdict-true u1)
(define-constant verdict-false u2)
(define-constant verdict-misleading u3)

;; Data Variables
(define-data-var news-counter uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var total-verifications uint u0)

;; Data Maps
(define-map news-submissions
  { news-id: uint }
  {
    submitter: principal,
    title: (string-ascii 200),
    content: (string-utf8 1000),
    source-url: (string-ascii 200),
    category: (string-ascii 50),
    status: uint,
    timestamp: uint,
    verification-count: uint
  }
)

(define-map verifications
  { news-id: uint, verifier: principal }
  {
    verdict: uint,
    evidence-url: (string-ascii 200),
    timestamp: uint,
    reward-claimed: bool
  }
)

(define-map user-reputation
  { user: principal }
  { score: uint }
)

(define-map user-rewards
  { user: principal }
  { balance: uint }
)

(define-map submission-stats
  { user: principal }
  {
    total-submissions: uint,
    verified-submissions: uint,
    debunked-submissions: uint,
    total-verifications: uint
  }
)

;; Private Functions

(define-private (get-reputation (user principal))
  (default-to 
    { score: initial-reputation }
    (map-get? user-reputation { user: user })
  )
)

(define-private (get-reward-balance (user principal))
  (default-to 
    { balance: u0 }
    (map-get? user-rewards { user: user })
  )
)

(define-private (get-user-stats (user principal))
  (default-to
    { total-submissions: u0, verified-submissions: u0, debunked-submissions: u0, total-verifications: u0 }
    (map-get? submission-stats { user: user })
  )
)

(define-private (update-reputation (user principal) (change int))
  (let
    (
      (current-rep (get score (get-reputation user)))
      (new-rep (if (< change 0)
                   (if (> current-rep (to-uint (* -1 change)))
                       (- current-rep (to-uint (* -1 change)))
                       u0)
                   (if (< (+ current-rep (to-uint change)) max-reputation)
                       (+ current-rep (to-uint change))
                       max-reputation)))
    )
    (map-set user-reputation { user: user } { score: new-rep })
    (ok new-rep)
  )
)

(define-private (add-reward (user principal) (amount uint))
  (let
    (
      (current-balance (get balance (get-reward-balance user)))
      (new-balance (+ current-balance amount))
    )
    (map-set user-rewards { user: user } { balance: new-balance })
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) amount))
    (ok new-balance)
  )
)

(define-private (deduct-reward (user principal) (amount uint))
  (let
    (
      (current-balance (get balance (get-reward-balance user)))
    )
    (if (>= current-balance amount)
      (begin
        (map-set user-rewards { user: user } { balance: (- current-balance amount) })
        (ok (- current-balance amount))
      )
      err-insufficient-balance
    )
  )
)

(define-private (calculate-reward (verifier principal))
  (let
    (
      (reputation (get score (get-reputation verifier)))
      (multiplier (if (>= reputation u500) u2 u1))
    )
    (* base-reward multiplier)
  )
)

;; Public Functions

(define-public (submit-news (title (string-ascii 200)) 
                           (content (string-utf8 1000))
                           (source-url (string-ascii 200))
                           (category (string-ascii 50)))
  (let
    (
      (news-id (+ (var-get news-counter) u1))
      (stats (get-user-stats tx-sender))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len content) u0) err-invalid-input)
    
    (map-set news-submissions
      { news-id: news-id }
      {
        submitter: tx-sender,
        title: title,
        content: content,
        source-url: source-url,
        category: category,
        status: status-pending,
        timestamp: stacks-block-height,
        verification-count: u0
      }
    )
    
    (map-set submission-stats
      { user: tx-sender }
      (merge stats { total-submissions: (+ (get total-submissions stats) u1) })
    )
    
    (var-set news-counter news-id)
    (ok news-id)
  )
)

(define-public (verify-news (news-id uint) 
                           (verdict uint)
                           (evidence-url (string-ascii 200)))
  (let
    (
      (news (unwrap! (map-get? news-submissions { news-id: news-id }) err-not-found))
      (verifier-rep (get score (get-reputation tx-sender)))
      (stats (get-user-stats tx-sender))
    )
    (asserts! (not (is-eq tx-sender (get submitter news))) err-self-verification)
    (asserts! (>= verifier-rep min-reputation) err-low-reputation)
    (asserts! (is-none (map-get? verifications { news-id: news-id, verifier: tx-sender })) err-already-verified)
    (asserts! (or (is-eq verdict verdict-true) 
                  (is-eq verdict verdict-false) 
                  (is-eq verdict verdict-misleading)) err-invalid-input)
    
    (map-set verifications
      { news-id: news-id, verifier: tx-sender }
      {
        verdict: verdict,
        evidence-url: evidence-url,
        timestamp: stacks-block-height,
        reward-claimed: false
      }
    )
    
    (map-set news-submissions
      { news-id: news-id }
      (merge news { verification-count: (+ (get verification-count news) u1) })
    )
    
    (map-set submission-stats
      { user: tx-sender }
      (merge stats { total-verifications: (+ (get total-verifications stats) u1) })
    )
    
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (ok true)
  )
)

(define-public (update-news-status (news-id uint) (new-status uint))
  (let
    (
      (news (unwrap! (map-get? news-submissions { news-id: news-id }) err-not-found))
      (submitter (get submitter news))
      (stats (get-user-stats submitter))
    )
    (asserts! (or (is-eq tx-sender contract-owner) 
                  (is-eq tx-sender submitter)) err-unauthorized)
    (asserts! (or (is-eq new-status status-verified)
                  (is-eq new-status status-disputed)
                  (is-eq new-status status-debunked)) err-invalid-status)
    
    (map-set news-submissions
      { news-id: news-id }
      (merge news { status: new-status })
    )
    
    (if (is-eq new-status status-verified)
      (begin
        (map-set submission-stats
          { user: submitter }
          (merge stats { verified-submissions: (+ (get verified-submissions stats) u1) })
        )
        (unwrap! (update-reputation submitter 10) err-unauthorized)
        true
      )
      (if (is-eq new-status status-debunked)
        (begin
          (map-set submission-stats
            { user: submitter }
            (merge stats { debunked-submissions: (+ (get debunked-submissions stats) u1) })
          )
          (unwrap! (update-reputation submitter -20) err-unauthorized)
          (unwrap! (deduct-reward submitter penalty-amount) err-unauthorized)
          true
        )
        true
      )
    )
    
    (ok true)
  )
)

(define-public (claim-verification-reward (news-id uint))
  (let
    (
      (verification (unwrap! (map-get? verifications { news-id: news-id, verifier: tx-sender }) err-not-found))
      (news (unwrap! (map-get? news-submissions { news-id: news-id }) err-not-found))
      (reward-amount (calculate-reward tx-sender))
    )
    (asserts! (not (get reward-claimed verification)) err-already-verified)
    (asserts! (is-eq (get status news) status-verified) err-invalid-status)
    (asserts! (is-eq (get verdict verification) verdict-true) err-invalid-status)
    
    (map-set verifications
      { news-id: news-id, verifier: tx-sender }
      (merge verification { reward-claimed: true })
    )
    
    (unwrap! (add-reward tx-sender reward-amount) err-unauthorized)
    (unwrap! (update-reputation tx-sender 5) err-unauthorized)
    
    (ok reward-amount)
  )
)

(define-public (dispute-news (news-id uint) (reason (string-utf8 500)))
  (let
    (
      (news (unwrap! (map-get? news-submissions { news-id: news-id }) err-not-found))
    )
    (asserts! (> (len reason) u0) err-invalid-input)
    (asserts! (not (is-eq (get status news) status-pending)) err-invalid-status)
    
    (map-set news-submissions
      { news-id: news-id }
      (merge news { status: status-disputed })
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-news-details (news-id uint))
  (ok (unwrap! (map-get? news-submissions { news-id: news-id }) err-not-found))
)

(define-read-only (get-verification (news-id uint) (verifier principal))
  (ok (unwrap! (map-get? verifications { news-id: news-id, verifier: verifier }) err-not-found))
)

(define-read-only (get-user-reputation-score (user principal))
  (ok (get score (get-reputation user)))
)

(define-read-only (get-user-reward-balance (user principal))
  (ok (get balance (get-reward-balance user)))
)

(define-read-only (get-user-statistics (user principal))
  (ok (get-user-stats user))
)

(define-read-only (get-total-news-count)
  (ok (var-get news-counter))
)

(define-read-only (get-total-rewards-distributed)
  (ok (var-get total-rewards-distributed))
)

(define-read-only (get-total-verifications)
  (ok (var-get total-verifications))
)

(define-read-only (get-verification-count (news-id uint))
  (match (map-get? news-submissions { news-id: news-id })
    news (ok (get verification-count news))
    err-not-found
  )
)

;; title: news-verification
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

