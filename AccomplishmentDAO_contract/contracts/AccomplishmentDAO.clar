;; title: AccomplishmentDAO
;; version: 1.0.0
;; summary: Achievement recognition protocol enabling peer-driven voting for professional accomplishments
;; description: This contract enables users to submit accomplishments, vote on them, and earn reputation tokens
;;              based on peer recognition. It implements a DAO mechanism for achievement validation.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for reputation points
(define-fungible-token reputation-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-voting-closed (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-already-claimed (err u105))
(define-constant err-invalid-threshold (err u106))

;; Voting parameters
(define-constant voting-period u144) ;; ~24 hours in blocks (assuming 10 min blocks)
(define-constant min-votes-required u3)
(define-constant approval-threshold u66) ;; 66% approval needed

;; Reputation rewards
(define-constant reward-per-approved-accomplishment u100)
(define-constant reward-per-valid-vote u10)

;; data vars
(define-data-var accomplishment-nonce uint u0)
(define-data-var total-reputation-distributed uint u0)

;; data maps

;; Store accomplishment details
(define-map accomplishments
    { accomplishment-id: uint }
    {
        submitter: principal,
        title: (string-ascii 256),
        description: (string-ascii 1024),
        submission-height: uint,
        votes-for: uint,
        votes-against: uint,
        total-votes: uint,
        status: (string-ascii 20), ;; "pending", "approved", "rejected"
        reward-claimed: bool
    }
)

;; Track who voted on which accomplishment
(define-map votes
    { accomplishment-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

;; Track user reputation
(define-map user-reputation
    { user: principal }
    {
        total-reputation: uint,
        accomplishments-submitted: uint,
        accomplishments-approved: uint,
        votes-cast: uint
    }
)

;; Track voting participation rewards
(define-map voting-rewards-claimed
    { accomplishment-id: uint, voter: principal }
    { claimed: bool }
)

;; public functions

;; Submit a new accomplishment for peer review
(define-public (submit-accomplishment (title (string-ascii 256)) (description (string-ascii 1024)))
    (let
        (
            (accomplishment-id (var-get accomplishment-nonce))
            (current-height stacks-block-height)
        )
        ;; Create new accomplishment record
        (map-set accomplishments
            { accomplishment-id: accomplishment-id }
            {
                submitter: tx-sender,
                title: title,
                description: description,
                submission-height: current-height,
                votes-for: u0,
                votes-against: u0,
                total-votes: u0,
                status: "pending",
                reward-claimed: false
            }
        )

        ;; Initialize or update submitter's reputation record
        (match (map-get? user-reputation { user: tx-sender })
            existing-rep (map-set user-reputation
                { user: tx-sender }
                (merge existing-rep { accomplishments-submitted: (+ (get accomplishments-submitted existing-rep) u1) })
            )
            (map-set user-reputation
                { user: tx-sender }
                {
                    total-reputation: u0,
                    accomplishments-submitted: u1,
                    accomplishments-approved: u0,
                    votes-cast: u0
                }
            )
        )

        ;; Increment nonce
        (var-set accomplishment-nonce (+ accomplishment-id u1))

        (ok accomplishment-id)
    )
)

;; Vote on an accomplishment
(define-public (vote-on-accomplishment (accomplishment-id uint) (vote-for bool))
    (let
        (
            (accomplishment (unwrap! (map-get? accomplishments { accomplishment-id: accomplishment-id }) err-not-found))
            (current-height stacks-block-height)
            (voting-deadline (+ (get submission-height accomplishment) voting-period))
        )
        ;; Verify voting is still open
        (asserts! (< current-height voting-deadline) err-voting-closed)

        ;; Verify status is pending
        (asserts! (is-eq (get status accomplishment) "pending") err-voting-closed)

        ;; Verify voter hasn't voted yet
        (asserts! (is-none (map-get? votes { accomplishment-id: accomplishment-id, voter: tx-sender })) err-already-voted)

        ;; Verify voter is not the submitter
        (asserts! (not (is-eq tx-sender (get submitter accomplishment))) err-unauthorized)

        ;; Record the vote
        (map-set votes
            { accomplishment-id: accomplishment-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update accomplishment vote counts
        (map-set accomplishments
            { accomplishment-id: accomplishment-id }
            (merge accomplishment {
                votes-for: (if vote-for (+ (get votes-for accomplishment) u1) (get votes-for accomplishment)),
                votes-against: (if vote-for (get votes-against accomplishment) (+ (get votes-against accomplishment) u1)),
                total-votes: (+ (get total-votes accomplishment) u1)
            })
        )

        ;; Update voter's reputation record
        (match (map-get? user-reputation { user: tx-sender })
            existing-rep (map-set user-reputation
                { user: tx-sender }
                (merge existing-rep { votes-cast: (+ (get votes-cast existing-rep) u1) })
            )
            (map-set user-reputation
                { user: tx-sender }
                {
                    total-reputation: u0,
                    accomplishments-submitted: u0,
                    accomplishments-approved: u0,
                    votes-cast: u1
                }
            )
        )

        (ok true)
    )
)

;; Finalize voting and determine outcome
(define-public (finalize-voting (accomplishment-id uint))
    (let
        (
            (accomplishment (unwrap! (map-get? accomplishments { accomplishment-id: accomplishment-id }) err-not-found))
            (current-height stacks-block-height)
            (voting-deadline (+ (get submission-height accomplishment) voting-period))
            (total-votes (get total-votes accomplishment))
            (votes-for (get votes-for accomplishment))
            (approval-percentage (if (> total-votes u0) (/ (* votes-for u100) total-votes) u0))
        )
        ;; Verify voting period has ended
        (asserts! (>= current-height voting-deadline) err-voting-closed)

        ;; Verify status is still pending
        (asserts! (is-eq (get status accomplishment) "pending") err-voting-closed)

        ;; Verify minimum votes received
        (asserts! (>= total-votes min-votes-required) err-invalid-threshold)

        ;; Determine outcome
        (let
            (
                (is-approved (>= approval-percentage approval-threshold))
                (new-status (if is-approved "approved" "rejected"))
            )
            ;; Update accomplishment status
            (map-set accomplishments
                { accomplishment-id: accomplishment-id }
                (merge accomplishment { status: new-status })
            )

            ;; Update submitter's reputation if approved
            (if is-approved
                (match (map-get? user-reputation { user: (get submitter accomplishment) })
                    existing-rep (map-set user-reputation
                        { user: (get submitter accomplishment) }
                        (merge existing-rep { accomplishments-approved: (+ (get accomplishments-approved existing-rep) u1) })
                    )
                    false
                )
                true
            )

            (ok is-approved)
        )
    )
)

;; Claim reputation tokens for approved accomplishment
(define-public (claim-accomplishment-reward (accomplishment-id uint))
    (let
        (
            (accomplishment (unwrap! (map-get? accomplishments { accomplishment-id: accomplishment-id }) err-not-found))
        )
        ;; Verify caller is the submitter
        (asserts! (is-eq tx-sender (get submitter accomplishment)) err-unauthorized)

        ;; Verify accomplishment is approved
        (asserts! (is-eq (get status accomplishment) "approved") err-voting-closed)

        ;; Verify reward hasn't been claimed
        (asserts! (not (get reward-claimed accomplishment)) err-already-claimed)

        ;; Mark reward as claimed
        (map-set accomplishments
            { accomplishment-id: accomplishment-id }
            (merge accomplishment { reward-claimed: true })
        )

        ;; Mint reputation tokens to submitter
        (try! (ft-mint? reputation-token reward-per-approved-accomplishment tx-sender))

        ;; Update total reputation distributed
        (var-set total-reputation-distributed (+ (var-get total-reputation-distributed) reward-per-approved-accomplishment))

        ;; Update user's reputation record
        (match (map-get? user-reputation { user: tx-sender })
            existing-rep (map-set user-reputation
                { user: tx-sender }
                (merge existing-rep { total-reputation: (+ (get total-reputation existing-rep) reward-per-approved-accomplishment) })
            )
            false
        )

        (ok reward-per-approved-accomplishment)
    )
)

;; Claim voting participation reward
(define-public (claim-voting-reward (accomplishment-id uint))
    (let
        (
            (accomplishment (unwrap! (map-get? accomplishments { accomplishment-id: accomplishment-id }) err-not-found))
            (user-vote (unwrap! (map-get? votes { accomplishment-id: accomplishment-id, voter: tx-sender }) err-unauthorized))
            (already-claimed (default-to false (get claimed (map-get? voting-rewards-claimed { accomplishment-id: accomplishment-id, voter: tx-sender }))))
        )
        ;; Verify voting is finalized
        (asserts! (or (is-eq (get status accomplishment) "approved") (is-eq (get status accomplishment) "rejected")) err-voting-closed)

        ;; Verify reward hasn't been claimed
        (asserts! (not already-claimed) err-already-claimed)

        ;; Mark reward as claimed
        (map-set voting-rewards-claimed
            { accomplishment-id: accomplishment-id, voter: tx-sender }
            { claimed: true }
        )

        ;; Mint reputation tokens to voter
        (try! (ft-mint? reputation-token reward-per-valid-vote tx-sender))

        ;; Update total reputation distributed
        (var-set total-reputation-distributed (+ (var-get total-reputation-distributed) reward-per-valid-vote))

        ;; Update user's reputation record
        (match (map-get? user-reputation { user: tx-sender })
            existing-rep (map-set user-reputation
                { user: tx-sender }
                (merge existing-rep { total-reputation: (+ (get total-reputation existing-rep) reward-per-valid-vote) })
            )
            false
        )

        (ok reward-per-valid-vote)
    )
)

;; read only functions

;; Get accomplishment details
(define-read-only (get-accomplishment (accomplishment-id uint))
    (map-get? accomplishments { accomplishment-id: accomplishment-id })
)

;; Get user's vote on an accomplishment
(define-read-only (get-vote (accomplishment-id uint) (voter principal))
    (map-get? votes { accomplishment-id: accomplishment-id, voter: voter })
)

;; Get user reputation data
(define-read-only (get-user-reputation (user principal))
    (map-get? user-reputation { user: user })
)

;; Get reputation token balance
(define-read-only (get-reputation-balance (user principal))
    (ok (ft-get-balance reputation-token user))
)

;; Get total reputation distributed
(define-read-only (get-total-reputation-distributed)
    (ok (var-get total-reputation-distributed))
)

;; Get current accomplishment nonce
(define-read-only (get-accomplishment-count)
    (ok (var-get accomplishment-nonce))
)

;; Check if voting is still open for an accomplishment
(define-read-only (is-voting-open (accomplishment-id uint))
    (match (map-get? accomplishments { accomplishment-id: accomplishment-id })
        accomplishment (let
            (
                (voting-deadline (+ (get submission-height accomplishment) voting-period))
            )
            (ok (and (< stacks-block-height voting-deadline) (is-eq (get status accomplishment) "pending")))
        )
        err-not-found
    )
)

;; Check if user has claimed voting reward
(define-read-only (has-claimed-voting-reward (accomplishment-id uint) (voter principal))
    (ok (default-to false (get claimed (map-get? voting-rewards-claimed { accomplishment-id: accomplishment-id, voter: voter }))))
)

;; private functions
;;
