;; title: TeamBrink
;; version: 1.0.0
;; summary: A cooperative last-man-standing game where teams compete
;; description: Players form teams and the last team member to enter wins for the entire squad

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-game-not-active (err u101))
(define-constant err-game-already-active (err u102))
(define-constant err-already-joined (err u103))
(define-constant err-team-not-found (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-game-not-ended (err u106))
(define-constant err-already-claimed (err u107))
(define-constant err-not-team-member (err u108))

;; data vars
(define-data-var game-active bool false)
(define-data-var entry-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var prize-pool uint u0)
(define-data-var game-counter uint u0)
(define-data-var last-entry-time uint u0)
(define-data-var last-entry-player principal contract-owner)
(define-data-var winning-team (string-ascii 32) "")

;; data maps
;; Map of player to their team
(define-map player-team principal (string-ascii 32))

;; Map of player to their entry time
(define-map player-entry-time principal uint)

;; Map of team to list of members (we track count)
(define-map team-member-count (string-ascii 32) uint)

;; Map to track if a team has claimed their prize
(define-map team-claimed (string-ascii 32) bool)

;; Map to track individual player participation in current game
(define-map player-in-game principal bool)

;; read only functions

(define-read-only (get-game-status)
  {
    active: (var-get game-active),
    entry-fee: (var-get entry-fee),
    prize-pool: (var-get prize-pool),
    game-number: (var-get game-counter),
    last-entry-time: (var-get last-entry-time),
    last-entry-player: (var-get last-entry-player),
    winning-team: (var-get winning-team)
  }
)

(define-read-only (get-player-info (player principal))
  {
    team: (map-get? player-team player),
    entry-time: (map-get? player-entry-time player),
    in-game: (default-to false (map-get? player-in-game player))
  }
)

(define-read-only (get-team-member-count (team (string-ascii 32)))
  (default-to u0 (map-get? team-member-count team))
)

(define-read-only (is-team-claimed (team (string-ascii 32)))
  (default-to false (map-get? team-claimed team))
)

(define-read-only (get-entry-fee)
  (var-get entry-fee)
)

(define-read-only (get-prize-pool)
  (var-get prize-pool)
)

;; public functions

;; Start a new game (owner only)
(define-public (start-game)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get game-active)) err-game-already-active)
    (var-set game-active true)
    (var-set prize-pool u0)
    (var-set game-counter (+ (var-get game-counter) u1))
    (var-set last-entry-time u0)
    (var-set last-entry-player contract-owner)
    (var-set winning-team "")
    (ok true)
  )
)

;; End the current game (owner only)
(define-public (end-game)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get game-active) err-game-not-active)
    (var-set game-active false)
    ;; Set the winning team to the team of the last player who entered
    (var-set winning-team
      (default-to "" (map-get? player-team (var-get last-entry-player))))
    (ok true)
  )
)

;; Join the game with a team
(define-public (join-game (team-name (string-ascii 32)))
  (let
    (
      (current-entry-fee (var-get entry-fee))
      (current-time stacks-block-height)
      (already-in (default-to false (map-get? player-in-game tx-sender)))
    )
    (asserts! (var-get game-active) err-game-not-active)
    (asserts! (not already-in) err-already-joined)

    ;; Transfer entry fee to contract
    (try! (stx-transfer? current-entry-fee tx-sender (as-contract tx-sender)))

    ;; Update player info
    (map-set player-team tx-sender team-name)
    (map-set player-entry-time tx-sender current-time)
    (map-set player-in-game tx-sender true)

    ;; Update team member count
    (map-set team-member-count
      team-name
      (+ (get-team-member-count team-name) u1))

    ;; Update prize pool
    (var-set prize-pool (+ (var-get prize-pool) current-entry-fee))

    ;; Update last entry information
    (var-set last-entry-time current-time)
    (var-set last-entry-player tx-sender)

    (ok {
      team: team-name,
      entry-time: current-time,
      prize-pool: (var-get prize-pool)
    })
  )
)

;; Claim prize for winning team
(define-public (claim-prize)
  (let
    (
      (player-team-name (unwrap! (map-get? player-team tx-sender) err-not-team-member))
      (winning-team-name (var-get winning-team))
      (total-prize (var-get prize-pool))
      (team-count (get-team-member-count player-team-name))
      (already-claimed (is-team-claimed player-team-name))
    )
    (asserts! (not (var-get game-active)) err-game-not-ended)
    (asserts! (is-eq player-team-name winning-team-name) err-not-team-member)
    (asserts! (not already-claimed) err-already-claimed)
    (asserts! (> team-count u0) err-team-not-found)

    ;; Calculate share per team member
    (let
      (
        (prize-per-member (/ total-prize team-count))
      )
      ;; Mark team as claimed
      (map-set team-claimed player-team-name true)

      ;; Transfer prize share to claiming player
      (try! (as-contract (stx-transfer? prize-per-member tx-sender tx-sender)))

      (ok prize-per-member)
    )
  )
)

;; Update entry fee (owner only)
(define-public (set-entry-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set entry-fee new-fee)
    (ok true)
  )
)

;; Reset player data for new game (called by players between games)
(define-public (reset-player-data)
  (begin
    (asserts! (not (var-get game-active)) err-game-already-active)
    (map-delete player-in-game tx-sender)
    (ok true)
  )
)
