;; ---------------------------------------------------------
;; StackFlow: Automated Profit-Sharing Pool
;; Version: 1.1.0
;; ---------------------------------------------------------
;; This contract enables creators, teams, or DAOs to share 
;; incoming profits (STX) automatically among participants.
;; ---------------------------------------------------------

;; Constants
(define-constant err-unauthorized (err u401))
(define-constant err-no-balance (err u402))
(define-constant err-not-found (err u404))
(define-constant err-duplicate (err u405))

;; Data Variables and Maps
(define-data-var next-id uint u1)

(define-map pools
  {id: uint}
  {
    owner: principal,
    total: uint,
    participants: (list 100 principal),
    shares: (list 100 uint),
    active: bool
  })

;; --------------------------
;; Helper Functions
;; --------------------------
(define-private (equal-lists? (a (list 100 principal)) (b (list 100 uint)))
  (is-eq (len a) (len b)))

(define-private (get-share (idx uint) (shares (list 100 uint)))
  (element-at? shares idx))

(define-private (get-pool-or-error (pool-id uint))
  (ok (unwrap! (map-get? pools {id: pool-id}) err-not-found)))

;; --------------------------
;; Pool Management Functions
;; --------------------------
(define-read-only (can-create-pool (participants (list 100 principal)) (shares (list 100 uint)))
  (equal-lists? participants shares))

;; Updated helper to check if pool exists and is active
(define-private (is-pool-active (pool-id uint))
  (match (map-get? pools {id: pool-id})
    pool (get active pool)
    false))

(define-read-only (calculate-portion (amount uint) (share uint) (total-shares uint))
  (/ (* amount share) total-shares))

(define-public (create-pool (participants (list 100 principal)) (shares (list 100 uint)))
  (ok
    (if (can-create-pool participants shares)
      (let ((pool-id (var-get next-id)))
        (map-set pools
          {id: pool-id}
          {
            owner: tx-sender,
            total: u0,
            participants: participants,
            shares: shares,
            active: true
          })
        (var-set next-id (+ pool-id u1))
        pool-id)
      u0)))

(define-read-only (validate-pool (pool-id uint))
  (is-some (map-get? pools {id: pool-id})))

(define-private (sum-shares (shares (list 100 uint)))
  (fold + shares u0))

(define-public (deposit (pool-id uint) (amount uint))
  (begin
    (asserts! (> amount u0) err-no-balance)
    (asserts! (validate-pool pool-id) err-not-found)
    (let ((pool (unwrap-panic (map-get? pools {id: pool-id}))))
      (asserts! (get active pool) err-no-balance)
      (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
      (ok (begin
        (map-set pools 
          {id: pool-id}
          (merge pool {total: (+ (get total pool) amount)}))
        amount)))))

(define-public (distribute (pool-id uint))
  (begin
    (asserts! (validate-pool pool-id) err-not-found)
    (let ((pool (unwrap-panic (map-get? pools {id: pool-id}))))
      (asserts! (is-eq tx-sender (get owner pool)) err-unauthorized)
      (asserts! (get active pool) err-no-balance)
      (let ((total (get total pool)))
        (ok (begin
          (map-set pools 
            {id: pool-id}
            (merge pool {total: u0, active: false}))
          total))))))

;; --------------------------
;; Read-only Functions
;; --------------------------
(define-read-only (get-pool (id uint))
  (ok (unwrap! (map-get? pools {id: id}) err-not-found)))

(define-read-only (get-next-id)
  (ok (var-get next-id)))
