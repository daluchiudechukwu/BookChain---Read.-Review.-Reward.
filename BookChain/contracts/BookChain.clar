;; BookChain - Decentralized Reading Platform
;; A comprehensive blockchain-based reading platform that tracks progress,
;; enables community reviews, and rewards literary engagement

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-tokens (err u105))
(define-constant err-already-reviewed (err u106))
(define-constant err-invalid-rating (err u107))

;; Token constants
(define-constant token-name "BookChain Knowledge Token")
(define-constant token-symbol "BKT")
(define-constant token-decimals u6)
(define-constant token-max-supply u1000000000000) ;; 1 million tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-book-completion u100000000) ;; 100 BKT
(define-constant reward-milestone u25000000) ;; 25 BKT
(define-constant reward-review u50000000) ;; 50 BKT
(define-constant reward-daily-reading u10000000) ;; 10 BKT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-book-id uint u1)
(define-data-var next-review-id uint u1)
(define-data-var platform-fee-rate uint u250) ;; 2.5% in basis points

;; Token balances
(define-map token-balances principal uint)

;; Book registry
(define-map books
  uint
  {
    title: (string-ascii 256),
    author: (string-ascii 128),
    isbn: (string-ascii 32),
    total-pages: uint,
    category: (string-ascii 64),
    added-by: principal,
    verified: bool,
    total-readers: uint,
    average-rating: uint,
    total-reviews: uint
  }
)

;; Reading progress tracking
(define-map reading-progress
  { reader: principal, book-id: uint }
  {
    current-page: uint,
    start-date: uint,
    last-update: uint,
    completed: bool,
    completion-date: (optional uint),
    reading-streak: uint,
    total-time-spent: uint
  }
)

;; User profiles
(define-map user-profiles
  principal
  {
    username: (string-ascii 32),
    books-completed: uint,
    total-pages-read: uint,
    current-streak: uint,
    longest-streak: uint,
    total-reviews: uint,
    reputation-score: uint,
    join-date: uint,
    last-activity: uint
  }
)

;; Book reviews
(define-map book-reviews
  uint
  {
    book-id: uint,
    reviewer: principal,
    rating: uint, ;; 1-5 stars
    review-text: (string-ascii 1000),
    timestamp: uint,
    helpful-votes: uint,
    verified-read: bool
  }
)

;; Track user reviews per book to prevent duplicates
(define-map user-book-reviews
  { reviewer: principal, book-id: uint }
  bool
)

;; Reading milestones
(define-map reading-milestones
  { reader: principal, milestone-type: (string-ascii 32) }
  {
    achieved: bool,
    achievement-date: uint,
    milestone-value: uint
  }
)

;; Daily reading goals
(define-map daily-goals
  { reader: principal, date: uint }
  {
    pages-goal: uint,
    pages-read: uint,
    goal-met: bool,
    bonus-earned: bool
  }
)

;; Helper function to get or create user profile
(define-private (get-or-create-profile (user principal))
  (match (map-get? user-profiles user)
    profile profile
    {
      username: "",
      books-completed: u0,
      total-pages-read: u0,
      current-streak: u0,
      longest-streak: u0,
      total-reviews: u0,
      reputation-score: u100,
      join-date: stacks-block-height,
      last-activity: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (let (
    (sender-balance (default-to u0 (map-get? token-balances sender)))
  )
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (try! (mint-tokens recipient amount))
    (map-set token-balances sender (- sender-balance amount))
    (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
    (ok true)
  )
)

;; Book management functions
(define-public (add-book (title (string-ascii 256)) (author (string-ascii 128)) 
                       (isbn (string-ascii 32)) (total-pages uint) (category (string-ascii 64)))
  (let (
    (book-id (var-get next-book-id))
  )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len author) u0) err-invalid-input)
    (asserts! (> total-pages u0) err-invalid-input)
    
    (map-set books book-id {
      title: title,
      author: author,
      isbn: isbn,
      total-pages: total-pages,
      category: category,
      added-by: tx-sender,
      verified: false,
      total-readers: u0,
      average-rating: u0,
      total-reviews: u0
    })
    
    (var-set next-book-id (+ book-id u1))
    (print {action: "book-added", book-id: book-id, title: title, author: author})
    (ok book-id)
  )
)

(define-public (verify-book (book-id uint))
  (let (
    (book (unwrap! (map-get? books book-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set books book-id (merge book {verified: true}))
    (print {action: "book-verified", book-id: book-id})
    (ok true)
  )
)

;; Reading progress functions
(define-public (start-reading (book-id uint))
  (let (
    (book (unwrap! (map-get? books book-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? reading-progress {reader: tx-sender, book-id: book-id})) err-already-exists)
    
    (map-set reading-progress {reader: tx-sender, book-id: book-id} {
      current-page: u0,
      start-date: stacks-block-height,
      last-update: stacks-block-height,
      completed: false,
      completion-date: none,
      reading-streak: u0,
      total-time-spent: u0
    })
    
    ;; Update book reader count
    (map-set books book-id (merge book {total-readers: (+ (get total-readers book) u1)}))
    
    ;; Update user profile
    (map-set user-profiles tx-sender (merge profile {last-activity: stacks-block-height}))
    
    (print {action: "reading-started", reader: tx-sender, book-id: book-id})
    (ok true)
  )
)

(define-public (update-reading-progress (book-id uint) (current-page uint) (time-spent uint))
  (let (
    (book (unwrap! (map-get? books book-id) err-not-found))
    (progress (unwrap! (map-get? reading-progress {reader: tx-sender, book-id: book-id}) err-not-found))
    (profile (get-or-create-profile tx-sender))
    (pages-read (- current-page (get current-page progress)))
  )
    (asserts! (<= current-page (get total-pages book)) err-invalid-input)
    (asserts! (not (get completed progress)) err-invalid-input)
    
    ;; Update progress
    (map-set reading-progress {reader: tx-sender, book-id: book-id}
      (merge progress {
        current-page: current-page,
        last-update: stacks-block-height,
        total-time-spent: (+ (get total-time-spent progress) time-spent)
      })
    )
    
    ;; Update user profile
    (map-set user-profiles tx-sender
      (merge profile {
        total-pages-read: (+ (get total-pages-read profile) pages-read),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award milestone rewards
    (if (is-eq (mod current-page u100) u0) ;; Every 100 pages
      (begin
        (try! (mint-tokens tx-sender reward-milestone))
        true
      )
      true
    )
    
    ;; Check for book completion
    (if (is-eq current-page (get total-pages book))
      (begin
        (try! (complete-book book-id))
        true
      )
      true
    )
    
    (print {action: "progress-updated", reader: tx-sender, book-id: book-id, current-page: current-page})
    (ok true)
  )
)

(define-private (complete-book (book-id uint))
  (let (
    (progress (unwrap! (map-get? reading-progress {reader: tx-sender, book-id: book-id}) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    ;; Mark book as completed
    (map-set reading-progress {reader: tx-sender, book-id: book-id}
      (merge progress {
        completed: true,
        completion-date: (some stacks-block-height)
      })
    )
    
    ;; Update user profile
    (map-set user-profiles tx-sender
      (merge profile {
        books-completed: (+ (get books-completed profile) u1),
        reputation-score: (+ (get reputation-score profile) u10)
      })
    )
    
    ;; Award completion reward
    (try! (mint-tokens tx-sender reward-book-completion))
    
    (print {action: "book-completed", reader: tx-sender, book-id: book-id})
    (ok true)
  )
)

;; Review functions
(define-public (add-review (book-id uint) (rating uint) (review-text (string-ascii 1000)))
  (let (
    (book (unwrap! (map-get? books book-id) err-not-found))
    (review-id (var-get next-review-id))
    (progress (map-get? reading-progress {reader: tx-sender, book-id: book-id}))
    (profile (get-or-create-profile tx-sender))
    (verified-read (is-some progress))
  )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (> (len review-text) u0) err-invalid-input)
    
    ;; Check if user already reviewed this book
    (asserts! (is-none (map-get? user-book-reviews {reviewer: tx-sender, book-id: book-id})) err-already-reviewed)
    
    ;; Add review
    (map-set book-reviews review-id {
      book-id: book-id,
      reviewer: tx-sender,
      rating: rating,
      review-text: review-text,
      timestamp: stacks-block-height,
      helpful-votes: u0,
      verified-read: verified-read
    })
    
    ;; Mark that user has reviewed this book
    (map-set user-book-reviews {reviewer: tx-sender, book-id: book-id} true)
    
    ;; Update book statistics
    (let (
      (total-reviews (+ (get total-reviews book) u1))
      (new-average (/ (+ (* (get average-rating book) (get total-reviews book)) rating) total-reviews))
    )
      (map-set books book-id (merge book {
        total-reviews: total-reviews,
        average-rating: new-average
      }))
    )
    
    ;; Update user profile
    (map-set user-profiles tx-sender
      (merge profile {
        total-reviews: (+ (get total-reviews profile) u1),
        reputation-score: (+ (get reputation-score profile) u5),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award review reward
    (try! (mint-tokens tx-sender reward-review))
    
    (var-set next-review-id (+ review-id u1))
    (print {action: "review-added", reviewer: tx-sender, book-id: book-id, rating: rating})
    (ok review-id)
  )
)

;; Daily goal functions
(define-public (set-daily-goal (pages-goal uint))
  (let (
    (today stacks-block-height) ;; Simplified - in real implementation, would use proper date
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> pages-goal u0) err-invalid-input)
    
    (map-set daily-goals {reader: tx-sender, date: today} {
      pages-goal: pages-goal,
      pages-read: u0,
      goal-met: false,
      bonus-earned: false
    })
    
    (print {action: "daily-goal-set", reader: tx-sender, pages-goal: pages-goal})
    (ok true)
  )
)

(define-public (update-daily-progress (pages-read uint))
  (let (
    (today stacks-block-height)
    (goal (unwrap! (map-get? daily-goals {reader: tx-sender, date: today}) err-not-found))
    (total-pages (+ (get pages-read goal) pages-read))
    (goal-met (>= total-pages (get pages-goal goal)))
  )
    (map-set daily-goals {reader: tx-sender, date: today}
      (merge goal {
        pages-read: total-pages,
        goal-met: goal-met
      })
    )
    
    ;; Award daily bonus if goal met and not already earned
    (if (and goal-met (not (get bonus-earned goal)))
      (begin
        (try! (mint-tokens tx-sender reward-daily-reading))
        (map-set daily-goals {reader: tx-sender, date: today}
          (merge goal {bonus-earned: true})
        )
        true
      )
      true
    )
    
    (print {action: "daily-progress-updated", reader: tx-sender, pages-read: total-pages})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-book (book-id uint))
  (map-get? books book-id)
)

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

(define-read-only (get-reading-progress (reader principal) (book-id uint))
  (map-get? reading-progress {reader: reader, book-id: book-id})
)

(define-read-only (get-book-review (review-id uint))
  (map-get? book-reviews review-id)
)

(define-read-only (get-daily-goal (reader principal) (date uint))
  (map-get? daily-goals {reader: reader, date: date})
)

(define-read-only (has-user-reviewed-book (reviewer principal) (book-id uint))
  (is-some (map-get? user-book-reviews {reviewer: reviewer, book-id: book-id}))
)

;; Admin functions
(define-public (set-platform-fee-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-rate u1000) err-invalid-input) ;; Max 10%
    (var-set platform-fee-rate new-rate)
    (ok true)
  )
)

(define-public (update-username (new-username (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set user-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", user: tx-sender, username: new-username})
    (ok true)
  )
)