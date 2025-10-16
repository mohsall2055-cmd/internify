;; Internify - Employer Manager Contract
;; Simple employer registration and internship posting management

;; Constants
(define-constant ERR_UNAUTHORIZED u200)
(define-constant ERR_ALREADY_EXISTS u201)
(define-constant ERR_NOT_FOUND u202)
(define-constant ERR_INVALID_INPUT u203)
(define-constant ERR_NOT_OPEN u204)

;; Data Variables
(define-data-var admin (optional principal) none)
(define-data-var next-posting-id uint u0)

;; Data Maps
(define-map employers
  { who: principal }
  { 
    company: (string-ascii 50),
    info: (string-ascii 200),
    verified: bool,
    reputation: uint
  }
)

(define-map postings
  { id: uint }
  { 
    employer: principal,
    title: (string-ascii 100),
    requirements: (string-ascii 300),
    stipend: uint,
    open: bool
  }
)

(define-map matches
  { posting-id: uint }
  { 
    student: principal,
    employer: principal,
    approved: bool,
    stipend-paid: bool
  }
)

;; Admin Functions
(define-public (set-admin (who principal))
  (begin
    (asserts! (is-none (var-get admin)) (err ERR_UNAUTHORIZED))
    (ok (var-set admin (some who)))))

(define-private (is-admin)
  (is-eq tx-sender (unwrap! (var-get admin) false)))

;; Employer Functions
(define-public (register-employer (company (string-ascii 50)) (info (string-ascii 200)))
  (begin
    (asserts! (> (len company) u0) (err ERR_INVALID_INPUT))
    (asserts! (is-none (map-get? employers { who: tx-sender })) (err ERR_ALREADY_EXISTS))
    (ok (map-set employers 
      { who: tx-sender }
      { 
        company: company,
        info: info,
        verified: false,
        reputation: u0
      }))))

(define-public (verify-employer (who principal))
  (begin
    (asserts! (is-admin) (err ERR_UNAUTHORIZED))
    (let ((employer (unwrap! (map-get? employers { who: who }) (err ERR_NOT_FOUND))))
      (ok (map-set employers 
        { who: who }
        { 
          company: (get company employer),
          info: (get info employer),
          verified: true,
          reputation: (get reputation employer)
        })))))

(define-public (post-internship (title (string-ascii 100)) 
                               (requirements (string-ascii 300)) 
                               (stipend uint))
  (begin
    (asserts! (is-some (map-get? employers { who: tx-sender })) (err ERR_NOT_FOUND))
    (asserts! (> (len title) u0) (err ERR_INVALID_INPUT))
    (let ((new-id (+ (var-get next-posting-id) u1)))
      (var-set next-posting-id new-id)
      (ok (map-set postings 
        { id: new-id }
        { 
          employer: tx-sender,
          title: title,
          requirements: requirements,
          stipend: stipend,
          open: true
        })))))

(define-public (close-posting (id uint))
  (let ((posting (unwrap! (map-get? postings { id: id }) (err ERR_NOT_FOUND))))
    (asserts! (is-eq (get employer posting) tx-sender) (err ERR_UNAUTHORIZED))
    (ok (map-set postings 
      { id: id }
      { 
        employer: (get employer posting),
        title: (get title posting),
        requirements: (get requirements posting),
        stipend: (get stipend posting),
        open: false
      }))))

(define-public (match-student-to-internship (posting-id uint) (student principal))
  (let ((posting (unwrap! (map-get? postings { id: posting-id }) (err ERR_NOT_FOUND))))
    (asserts! (is-eq (get employer posting) tx-sender) (err ERR_UNAUTHORIZED))
    (asserts! (get open posting) (err ERR_NOT_OPEN))
    (ok (map-set matches 
      { posting-id: posting-id }
      { 
        student: student,
        employer: tx-sender,
        approved: false,
        stipend-paid: false
      }))))

(define-public (approve-match (posting-id uint))
  (let ((match-data (unwrap! (map-get? matches { posting-id: posting-id }) (err ERR_NOT_FOUND))))
    (asserts! (is-eq (get employer match-data) tx-sender) (err ERR_UNAUTHORIZED))
    (ok (map-set matches 
      { posting-id: posting-id }
      { 
        student: (get student match-data),
        employer: (get employer match-data),
        approved: true,
        stipend-paid: (get stipend-paid match-data)
      }))))

(define-public (release-stipend (posting-id uint))
  (let ((match-data (unwrap! (map-get? matches { posting-id: posting-id }) (err ERR_NOT_FOUND))))
    (asserts! (is-eq (get employer match-data) tx-sender) (err ERR_UNAUTHORIZED))
    (asserts! (get approved match-data) (err ERR_UNAUTHORIZED))
    (ok (map-set matches 
      { posting-id: posting-id }
      { 
        student: (get student match-data),
        employer: (get employer match-data),
        approved: (get approved match-data),
        stipend-paid: true
      }))))

;; Read-Only Functions
(define-read-only (get-employer (who principal))
  (map-get? employers { who: who }))

(define-read-only (get-posting (id uint))
  (map-get? postings { id: id }))

(define-read-only (get-match (posting-id uint))
  (map-get? matches { posting-id: posting-id }))

(define-read-only (is-employer-verified (who principal))
  (match (map-get? employers { who: who })
    employer-data (get verified employer-data)
    false))

(define-read-only (get-next-posting-id)
  (var-get next-posting-id))

(define-read-only (get-open-postings-count)
  ;; Simplified - in a real implementation, we'd maintain a counter
  (var-get next-posting-id))

;; Get posting title for external search
(define-read-only (get-posting-title (id uint))
  (match (map-get? postings { id: id })
    p (some (get title p))
    none))

;; Get posting requirements for external matching
(define-read-only (get-posting-requirements (id uint))
  (match (map-get? postings { id: id })
    p (some (get requirements p))
    none))
