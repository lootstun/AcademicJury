
;; title: AcademicJury
;; version: 1.0.0
;; summary: A transparent voting system for research publication and conference presentation selection
;; description: This contract enables academic institutions to conduct transparent and fair voting processes
;;              for selecting research papers for publication or conference presentations. It manages submissions,
;;              jury members, voting processes, and results in a decentralized manner.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_VOTING_CLOSED (err u104))
(define-constant ERR_ALREADY_VOTED (err u105))
(define-constant ERR_INVALID_SCORE (err u106))
(define-constant ERR_SUBMISSION_NOT_ACTIVE (err u107))

;; Submission statuses
(define-constant STATUS_PENDING u0)
(define-constant STATUS_UNDER_REVIEW u1)
(define-constant STATUS_ACCEPTED u2)
(define-constant STATUS_REJECTED u3)

;; data vars
;;
(define-data-var submission-counter uint u0)
(define-data-var voting-open bool true)

;; data maps
;;

;; Submissions data
(define-map submissions
  { submission-id: uint }
  {
    title: (string-ascii 100),
    author: principal,
    description: (string-ascii 500),
    submission-date: uint,
    status: uint,
    total-votes: uint,
    total-score: uint,
    average-score: uint
  }
)

;; Jury members
(define-map jury-members
  { member: principal }
  {
    is-active: bool,
    specialization: (string-ascii 50),
    added-date: uint
  }
)

;; Votes tracking
(define-map votes
  { submission-id: uint, voter: principal }
  {
    score: uint,
    comments: (string-ascii 300),
    vote-date: uint
  }
)

;; Submission authors list
(define-map submission-authors
  { author: principal, submission-id: uint }
  { exists: bool }
)

;; public functions
;;

;; Add a jury member (only contract owner)
(define-public (add-jury-member (member principal) (specialization (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? jury-members { member: member })) ERR_ALREADY_EXISTS)
    (map-set jury-members
      { member: member }
      {
        is-active: true,
        specialization: specialization,
        added-date: block-height
      }
    )
    (ok true)
  )
)

;; Remove a jury member (only contract owner)
(define-public (remove-jury-member (member principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? jury-members { member: member })) ERR_NOT_FOUND)
    (map-delete jury-members { member: member })
    (ok true)
  )
)

;; Submit a research paper/presentation for review
(define-public (submit-paper (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (submission-id (+ (var-get submission-counter) u1))
    )
    (map-set submissions
      { submission-id: submission-id }
      {
        title: title,
        author: tx-sender,
        description: description,
        submission-date: block-height,
        status: STATUS_PENDING,
        total-votes: u0,
        total-score: u0,
        average-score: u0
      }
    )
    (map-set submission-authors
      { author: tx-sender, submission-id: submission-id }
      { exists: true }
    )
    (var-set submission-counter submission-id)
    (ok submission-id)
  )
)

;; Vote on a submission (only jury members)
(define-public (vote-on-submission (submission-id uint) (score uint) (comments (string-ascii 300)))
  (let
    (
      (submission (unwrap! (map-get? submissions { submission-id: submission-id }) ERR_NOT_FOUND))
      (jury-member (unwrap! (map-get? jury-members { member: tx-sender }) ERR_UNAUTHORIZED))
      (existing-vote (map-get? votes { submission-id: submission-id, voter: tx-sender }))
    )
    (asserts! (var-get voting-open) ERR_VOTING_CLOSED)
    (asserts! (get is-active jury-member) ERR_UNAUTHORIZED)
    (asserts! (is-none existing-vote) ERR_ALREADY_VOTED)
    (asserts! (and (>= score u1) (<= score u10)) ERR_INVALID_SCORE)
    (asserts! (is-eq (get status submission) STATUS_PENDING) ERR_SUBMISSION_NOT_ACTIVE)

    ;; Record the vote
    (map-set votes
      { submission-id: submission-id, voter: tx-sender }
      {
        score: score,
        comments: comments,
        vote-date: block-height
      }
    )

    ;; Update submission statistics
    (let
      (
        (new-total-votes (+ (get total-votes submission) u1))
        (new-total-score (+ (get total-score submission) score))
        (new-average-score (/ new-total-score new-total-votes))
      )
      (map-set submissions
        { submission-id: submission-id }
        (merge submission {
          total-votes: new-total-votes,
          total-score: new-total-score,
          average-score: new-average-score,
          status: STATUS_UNDER_REVIEW
        })
      )
    )
    (ok true)
  )
)

;; Finalize voting for a submission (only contract owner)
(define-public (finalize-submission (submission-id uint) (accepted bool))
  (let
    (
      (submission (unwrap! (map-get? submissions { submission-id: submission-id }) ERR_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status submission) STATUS_UNDER_REVIEW) ERR_INVALID_STATUS)

    (map-set submissions
      { submission-id: submission-id }
      (merge submission {
        status: (if accepted STATUS_ACCEPTED STATUS_REJECTED)
      })
    )
    (ok true)
  )
)

;; Toggle voting status (only contract owner)
(define-public (toggle-voting)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set voting-open (not (var-get voting-open)))
    (ok (var-get voting-open))
  )
)

;; read only functions
;;

;; Get submission details
(define-read-only (get-submission (submission-id uint))
  (map-get? submissions { submission-id: submission-id })
)

;; Get jury member details
(define-read-only (get-jury-member (member principal))
  (map-get? jury-members { member: member })
)

;; Get vote details
(define-read-only (get-vote (submission-id uint) (voter principal))
  (map-get? votes { submission-id: submission-id, voter: voter })
)

;; Get current submission counter
(define-read-only (get-submission-counter)
  (var-get submission-counter)
)

;; Check if voting is open
(define-read-only (is-voting-open)
  (var-get voting-open)
)

;; Check if user is a jury member
(define-read-only (is-jury-member (member principal))
  (match (map-get? jury-members { member: member })
    jury-data (get is-active jury-data)
    false
  )
)

;; Check if user has voted on a submission
(define-read-only (has-voted (submission-id uint) (voter principal))
  (is-some (map-get? votes { submission-id: submission-id, voter: voter }))
)

;; Get submission by author
(define-read-only (is-author-of-submission (author principal) (submission-id uint))
  (is-some (map-get? submission-authors { author: author, submission-id: submission-id }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT_OWNER
)

;; private functions
;;

