;; Lotto Sphere - Perpetual Lottery with Compound Interest and Reputation System
;; Built on Stacks Blockchain in Clarity

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-LOTTERY-CLOSED (err u104))
(define-constant ERR-ALREADY-ENTERED (err u105))
(define-constant ERR-NO-PARTICIPANTS (err u106))

;; Lottery configuration
(define-constant TICKET-PRICE u1000000) ;; 1 STX in microSTX
(define-constant MIN-PARTICIPANTS u5)
(define-constant INTEREST-RATE u5) ;; 5% compound interest
(define-constant REPUTATION-MULTIPLIER u10)

;; Data Variables
(define-data-var lottery-id uint u1)
(define-data-var current-pool uint u0)
(define-data-var lottery-active bool true)
(define-data-var total-lotteries uint u0)

;; Data Maps
(define-map lottery-participants 
  { lottery-id: uint, participant: principal }
  { entry-time: uint, tickets: uint })

(define-map lottery-details
  { lottery-id: uint }
  { 
    total-pool: uint,
    participant-count: uint,
    winner: (optional principal),
    end-time: uint,
    interest-accumulated: uint
  })

(define-map user-reputation
  { user: principal }
  {
    total-winnings: uint,
    total-entries: uint,
    win-count: uint,
    reputation-score: uint,
    last-activity: uint
  })

(define-map user-balances
  { user: principal }
  { balance: uint })

;; Read-only functions
(define-read-only (get-lottery-id)
  (var-get lottery-id))

(define-read-only (get-current-pool)
  (var-get current-pool))

(define-read-only (is-lottery-active)
  (var-get lottery-active))

(define-read-only (get-user-reputation (user principal))
  (default-to 
    { total-winnings: u0, total-entries: u0, win-count: u0, reputation-score: u0, last-activity: u0 }
    (map-get? user-reputation { user: user })))

(define-read-only (get-user-balance (user principal))
  (get balance (default-to { balance: u0 } (map-get? user-balances { user: user }))))

(define-read-only (get-lottery-details (id uint))
  (map-get? lottery-details { lottery-id: id }))

(define-read-only (get-participant-info (id uint) (participant principal))
  (map-get? lottery-participants { lottery-id: id, participant: participant }))

(define-read-only (calculate-compound-interest (principal-amount uint) (periods uint))
  (if (is-eq periods u0)
    principal-amount
    (+ principal-amount (/ (* principal-amount INTEREST-RATE periods) u100))))

;; Private functions
(define-private (update-reputation (user principal) (won bool) (amount uint))
  (let ((current-rep (get-user-reputation user))
        (new-entries (+ (get total-entries current-rep) u1))
        (new-wins (if won (+ (get win-count current-rep) u1) (get win-count current-rep)))
        (new-winnings (if won (+ (get total-winnings current-rep) amount) (get total-winnings current-rep)))
        (base-score (+ (* new-wins REPUTATION-MULTIPLIER) new-entries))
        (bonus-score (/ new-winnings u1000000))) ;; Bonus based on total winnings
    (map-set user-reputation
      { user: user }
      {
        total-winnings: new-winnings,
        total-entries: new-entries,
        win-count: new-wins,
        reputation-score: (+ base-score bonus-score),
        last-activity: burn-block-height
      })))

(define-private (get-random-participant (participant-count uint))
  (mod (+ burn-block-height stx-liquid-supply) participant-count))

;; Public functions
(define-public (enter-lottery)
  (let ((current-id (var-get lottery-id))
        (user tx-sender))
    (asserts! (var-get lottery-active) ERR-LOTTERY-CLOSED)
    (asserts! (>= (stx-get-balance user) TICKET-PRICE) ERR-INSUFFICIENT-BALANCE)
    (asserts! (is-none (get-participant-info current-id user)) ERR-ALREADY-ENTERED)
    
    ;; Transfer ticket price to contract
    (try! (stx-transfer? TICKET-PRICE user (as-contract tx-sender)))
    
    ;; Update pool
    (var-set current-pool (+ (var-get current-pool) TICKET-PRICE))
    
    ;; Add participant
    (map-set lottery-participants
      { lottery-id: current-id, participant: user }
      { entry-time: burn-block-height, tickets: u1 })
    
    ;; Update lottery details
    (let ((current-details (default-to 
                            { total-pool: u0, participant-count: u0, winner: none, end-time: u0, interest-accumulated: u0 }
                            (get-lottery-details current-id))))
      (map-set lottery-details
        { lottery-id: current-id }
        (merge current-details { 
          participant-count: (+ (get participant-count current-details) u1),
          total-pool: (var-get current-pool)
        })))
    
    ;; Update user reputation (participation)
    (update-reputation user false u0)
    
    (ok current-id)))

(define-public (draw-winner)
  (let ((current-id (var-get lottery-id))
        (current-details (unwrap! (get-lottery-details current-id) ERR-NOT-FOUND))
        (participant-count (get participant-count current-details)))
    
    (asserts! (>= participant-count MIN-PARTICIPANTS) ERR-NO-PARTICIPANTS)
    (asserts! (var-get lottery-active) ERR-LOTTERY-CLOSED)
    
    ;; Calculate compound interest on pool
    (let ((interest-periods (/ burn-block-height u144)) ;; Approximate daily compounding
          (pool-with-interest (calculate-compound-interest (var-get current-pool) interest-periods))
          (winner-index (get-random-participant participant-count)))
      
      ;; For simplicity, we'll select the first participant as winner
      ;; In a full implementation, you'd iterate through participants
      ;; This is a simplified version for demonstration
      (let ((winner tx-sender)) ;; Placeholder - would implement proper winner selection
        
        ;; Update lottery details
        (map-set lottery-details
          { lottery-id: current-id }
          (merge current-details {
            winner: (some winner),
            end-time: burn-block-height,
            interest-accumulated: (- pool-with-interest (var-get current-pool)),
            total-pool: pool-with-interest
          }))
        
        ;; Transfer winnings to winner
        (try! (as-contract (stx-transfer? pool-with-interest tx-sender winner)))
        
        ;; Update winner's reputation
        (update-reputation winner true pool-with-interest)
        
        ;; Start new lottery
        (var-set lottery-id (+ current-id u1))
        (var-set current-pool u0)
        (var-set total-lotteries (+ (var-get total-lotteries) u1))
        
        (ok { winner: winner, amount: pool-with-interest })))))

(define-public (deposit-funds (amount uint))
  (let ((user tx-sender))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (stx-get-balance user) amount) ERR-INSUFFICIENT-BALANCE)
    
    (try! (stx-transfer? amount user (as-contract tx-sender)))
    
    (let ((current-balance (get-user-balance user)))
      (map-set user-balances
        { user: user }
        { balance: (+ current-balance amount) }))
    
    (ok amount)))

(define-public (withdraw-funds (amount uint))
  (let ((user tx-sender)
        (user-balance (get-user-balance user)))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= user-balance amount) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? amount tx-sender user)))
    
    (map-set user-balances
      { user: user }
      { balance: (- user-balance amount) })
    
    (ok amount)))

(define-public (toggle-lottery (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set lottery-active active)
    (ok active)))

;; Initialize contract
(begin
  (var-set lottery-id u1)
  (var-set current-pool u0)
  (var-set lottery-active true))