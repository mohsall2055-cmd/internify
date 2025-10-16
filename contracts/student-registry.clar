;; Internify - Student Registry Contract
;; Simple student registration and profile management

;; Constants
(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_ALREADY_EXISTS u101)
(define-constant ERR_NOT_FOUND u102)
(define-constant ERR_INVALID_INPUT u103)

;; Data Variables
(define-data-var admin (optional principal) none)

;; Data Maps
(define-map students
  { who: principal }
  { 
    name: (string-ascii 50),
    email: (string-ascii 100),
    skills: (string-ascii 200),
    verified: bool,
    reputation: uint
  }
)

(define-map applications
  { who: principal }
  { 
    employer: principal,
    posting-id: uint,
    status: (string-ascii 20)
  }
)

;; Admin Functions
(define-public (set-admin (who principal))
  (begin
    (asserts! (is-none (var-get admin)) (err ERR_UNAUTHORIZED))
    (ok (var-set admin (some who)))))

(define-private (is-admin)
  (is-eq tx-sender (unwrap! (var-get admin) false)))

;; Student Functions
(define-public (register-student (name (string-ascii 50)) 
                                (email (string-ascii 100)) 
                                (skills (string-ascii 200)))
  (begin
    (asserts! (> (len name) u0) (err ERR_INVALID_INPUT))
    (asserts! (> (len email) u0) (err ERR_INVALID_INPUT))
    (asserts! (is-none (map-get? students { who: tx-sender })) (err ERR_ALREADY_EXISTS))
    (ok (map-set students 
      { who: tx-sender }
      { 
        name: name,
        email: email,
        skills: skills,
        verified: false,
        reputation: u0
      }))))

(define-public (update-profile (name (string-ascii 50)) (email (string-ascii 100)))
  (let ((student (unwrap! (map-get? students { who: tx-sender }) (err ERR_NOT_FOUND))))
    (ok (map-set students 
      { who: tx-sender }
      { 
        name: name,
        email: email,
        skills: (get skills student),
        verified: (get verified student),
        reputation: (get reputation student)
      }))))

(define-public (verify-student (who principal))
  (begin
    (asserts! (is-admin) (err ERR_UNAUTHORIZED))
    (let ((student (unwrap! (map-get? students { who: who }) (err ERR_NOT_FOUND))))
      (ok (map-set students 
        { who: who }
        { 
          name: (get name student),
          email: (get email student),
          skills: (get skills student),
          verified: true,
          reputation: (get reputation student)
        })))))

(define-public (apply-internship (employer principal) (posting-id uint))
  (begin
    (asserts! (is-some (map-get? students { who: tx-sender })) (err ERR_NOT_FOUND))
    (ok (map-set applications 
      { who: tx-sender }
      { 
        employer: employer,
        posting-id: posting-id,
        status: "pending"
      }))))

;; Read-Only Functions
(define-read-only (get-student (who principal))
  (map-get? students { who: who }))

(define-read-only (get-application (who principal))
  (map-get? applications { who: who }))

(define-read-only (is-student-verified (who principal))
  (match (map-get? students { who: who })
    student-data (get verified student-data)
    false))

(define-read-only (get-student-reputation (who principal))
  (match (map-get? students { who: who })
    student-data (get reputation student-data)
    u0))

;; Simple search function - returns student skills for external matching
(define-read-only (get-student-skills (who principal))
  (match (map-get? students { who: who })
    student-data (some (get skills student-data))
    none))

;; Get all verified students (simplified - returns true if any exist)
(define-read-only (has-verified-students)
  ;; In a real implementation, we'd maintain an index of verified students
  true)
