
;; title: DevelopVote
;; version: 1.0.0
;; summary: A voting system smart contract for community development project approval
;; description: This contract enables the community to propose, vote on, and approve development projects

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u404))
(define-constant ERR_PROPOSAL_EXPIRED (err u410))
(define-constant ERR_PROPOSAL_NOT_ACTIVE (err u411))
(define-constant ERR_ALREADY_VOTED (err u409))
(define-constant ERR_INVALID_PROPOSAL_DURATION (err u400))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var voting-period-blocks uint u1440) ;; ~24 hours in blocks (assuming 1 minute blocks)

;; data maps
(define-map proposals 
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    created-at: uint,
    end-block: uint,
    status: (string-ascii 20), ;; "active", "approved", "rejected", "expired"
    yes-votes: uint,
    no-votes: uint,
    budget-requested: uint
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voted-at: uint }
)

(define-map voter-registry
  { voter: principal }
  { registered: bool, registration-block: uint }
)

;; public functions

;; Register as a voter (anyone can register)
(define-public (register-voter)
  (begin
    (map-set voter-registry
      { voter: tx-sender }
      { registered: true, registration-block: block-height }
    )
    (ok true)
  )
)

;; Create a new development proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (budget-requested uint))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (end-block (+ block-height (var-get voting-period-blocks)))
    )
    (begin
      ;; Store the proposal
      (map-set proposals
        { proposal-id: proposal-id }
        {
          title: title,
          description: description,
          proposer: tx-sender,
          created-at: block-height,
          end-block: end-block,
          status: "active",
          yes-votes: u0,
          no-votes: u0,
          budget-requested: budget-requested
        }
      )
      ;; Increment proposal counter
      (var-set proposal-counter proposal-id)
      (ok proposal-id)
    )
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (voter-info (default-to { registered: false, registration-block: u0 } 
                                (map-get? voter-registry { voter: tx-sender })))
    )
    (begin
      ;; Check if voter is registered
      (asserts! (get registered voter-info) ERR_NOT_AUTHORIZED)
      
      ;; Check if proposal is active
      (asserts! (is-eq (get status proposal) "active") ERR_PROPOSAL_NOT_ACTIVE)
      
      ;; Check if voting period hasn't expired
      (asserts! (<= block-height (get end-block proposal)) ERR_PROPOSAL_EXPIRED)
      
      ;; Check if user hasn't already voted
      (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR_ALREADY_VOTED)
      
      ;; Record the vote
      (map-set votes
        { proposal-id: proposal-id, voter: tx-sender }
        { vote: vote, voted-at: block-height }
      )
      
      ;; Update vote counts
      (if vote
        ;; Yes vote
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { yes-votes: (+ (get yes-votes proposal) u1) })
        )
        ;; No vote
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { no-votes: (+ (get no-votes proposal) u1) })
        )
      )
      
      (ok true)
    )
  )
)

;; Finalize a proposal (can be called by anyone after voting period ends)
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
    )
    (begin
      ;; Check if proposal is active
      (asserts! (is-eq (get status proposal) "active") ERR_PROPOSAL_NOT_ACTIVE)
      
      ;; Check if voting period has ended
      (asserts! (> block-height (get end-block proposal)) ERR_PROPOSAL_EXPIRED)
      
      ;; Determine final status based on votes
      (let
        (
          (yes-votes (get yes-votes proposal))
          (no-votes (get no-votes proposal))
          (total-votes (+ yes-votes no-votes))
          (new-status (if (and (> total-votes u0) (> yes-votes no-votes)) "approved" "rejected"))
        )
        (begin
          ;; Update proposal status
          (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { status: new-status })
          )
          (ok new-status)
        )
      )
    )
  )
)

;; Owner function to update voting period
(define-public (set-voting-period (blocks uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (> blocks u0) ERR_INVALID_PROPOSAL_DURATION)
    (var-set voting-period-blocks blocks)
    (ok true)
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get vote for a specific voter on a specific proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Check if a user is registered to vote
(define-read-only (is-registered-voter (voter principal))
  (match (map-get? voter-registry { voter: voter })
    voter-info (get registered voter-info)
    false
  )
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Get voting period in blocks
(define-read-only (get-voting-period)
  (var-get voting-period-blocks)
)

;; Get proposal status with voting results
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
    (some {
      title: (get title proposal),
      status: (get status proposal),
      yes-votes: (get yes-votes proposal),
      no-votes: (get no-votes proposal),
      total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
      end-block: (get end-block proposal),
      budget-requested: (get budget-requested proposal)
    })
    none
  )
)

;; Check if proposal voting period is active
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
    (and 
      (is-eq (get status proposal) "active")
      (<= block-height (get end-block proposal))
    )
    false
  )
)

;; private functions
;;

