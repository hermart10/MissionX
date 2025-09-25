
;; MissionX - Interstellar Mission Funding Platform
;; A decentralized platform for space agencies to fund and execute interstellar missions
;; Contract Name: missionx

;; Define error constants
(define-constant ERR-NOT-MISSION-COMMANDER (err u100))
(define-constant ERR-MISSION-ALREADY-SPONSORED (err u101))
(define-constant ERR-INSUFFICIENT-RESOURCES (err u102))
(define-constant ERR-MISSION-NOT-LAUNCHED (err u103))
(define-constant ERR-MISSION-NOT-COMPLETE (err u104))

;; Define data maps
(define-map space-missions 
  { mission-id: uint }
  {
    mission-commander: principal,
    space-sponsor: (optional principal),
    funding-required: uint,
    research-bonus: uint,
    mission-cycles: uint,
    launch-block: (optional uint),
    mission-phase: (string-ascii 20)
  }
)

(define-map agency-treasuries principal uint)

;; Define data variables
(define-data-var mission-tracker uint u0)

;; Public functions

;; @desc Plan a new interstellar mission
;; @param funding-required: Amount of funding needed for the mission
;; @param research-bonus: Bonus percentage for successful research delivery
;; @param mission-cycles: Number of blocks required to complete the mission
;; @returns: Mission ID if successful
(define-public (plan-mission (funding-required uint) (research-bonus uint) (mission-cycles uint))
  (let ((mission-id (+ (var-get mission-tracker) u1)))
    (map-set space-missions 
      { mission-id: mission-id }
      {
        mission-commander: tx-sender,
        space-sponsor: none,
        funding-required: funding-required,
        research-bonus: research-bonus,
        mission-cycles: mission-cycles,
        launch-block: none,
        mission-phase: "PLANNING"
      }
    )
    (var-set mission-tracker mission-id)
    (ok mission-id)
  )
)

;; @desc Sponsor an existing mission and activate it
;; @param mission-id: ID of the mission to sponsor
;; @returns: True if sponsorship successful
(define-public (sponsor-mission (mission-id uint))
  (let (
    (mission (unwrap! (map-get? space-missions { mission-id: mission-id }) ERR-MISSION-NOT-LAUNCHED))
    (sponsor-treasury (default-to u0 (map-get? agency-treasuries tx-sender)))
  )
    (asserts! (is-none (get space-sponsor mission)) ERR-MISSION-ALREADY-SPONSORED)
    (asserts! (>= sponsor-treasury (get funding-required mission)) ERR-INSUFFICIENT-RESOURCES)
    
    (map-set space-missions { mission-id: mission-id }
      (merge mission { 
        space-sponsor: (some tx-sender),
        launch-block: (some block-height),
        mission-phase: "ACTIVE"
      })
    )
    (map-set agency-treasuries tx-sender (- sponsor-treasury (get funding-required mission)))
    (map-set agency-treasuries (get mission-commander mission) 
      (+ (default-to u0 (map-get? agency-treasuries (get mission-commander mission))) 
         (get funding-required mission)))
    (ok true)
  )
)

;; @desc Deliver research results and claim rewards
;; @param mission-id: ID of the completed mission
;; @returns: True if research delivery successful
(define-public (deliver-research (mission-id uint))
  (let (
    (mission (unwrap! (map-get? space-missions { mission-id: mission-id }) ERR-MISSION-NOT-LAUNCHED))
    (commander-treasury (default-to u0 (map-get? agency-treasuries tx-sender)))
    (research-payout (+ (get funding-required mission) 
                      (/ (* (get funding-required mission) (get research-bonus mission)) u100)))
  )
    (asserts! (is-eq (get mission-commander mission) tx-sender) ERR-NOT-MISSION-COMMANDER)
    (asserts! (is-eq (get mission-phase mission) "ACTIVE") ERR-MISSION-NOT-LAUNCHED)
    (asserts! (>= (- block-height (unwrap! (get launch-block mission) ERR-MISSION-NOT-LAUNCHED)) 
                  (get mission-cycles mission)) ERR-MISSION-NOT-COMPLETE)
    (asserts! (>= commander-treasury research-payout) ERR-INSUFFICIENT-RESOURCES)
    
    (map-set agency-treasuries tx-sender (- commander-treasury research-payout))
    (map-set agency-treasuries 
      (unwrap! (get space-sponsor mission) ERR-MISSION-NOT-LAUNCHED) 
      (+ (default-to u0 (map-get? agency-treasuries 
                                  (unwrap! (get space-sponsor mission) ERR-MISSION-NOT-LAUNCHED))) 
         research-payout))
    (map-set space-missions { mission-id: mission-id } 
      (merge mission { mission-phase: "COMPLETED" }))
    (ok true)
  )
)

;; @desc Add funds to an agency's treasury
;; @param amount: Amount to add to treasury
;; @returns: True if successful
(define-public (fund-treasury (amount uint))
  (let ((current-balance (default-to u0 (map-get? agency-treasuries tx-sender))))
    (map-set agency-treasuries tx-sender (+ current-balance amount))
    (ok true)
  )
)

;; Read-only functions

;; @desc Get details of a specific mission
;; @param mission-id: ID of the mission to query
;; @returns: Mission details or none if not found
(define-read-only (get-mission-details (mission-id uint))
  (map-get? space-missions { mission-id: mission-id })
)

;; @desc Get treasury balance for a specific agency
;; @param agency: Principal address of the agency
;; @returns: Treasury balance
(define-read-only (get-treasury-balance (agency principal))
  (default-to u0 (map-get? agency-treasuries agency))
)

;; @desc Get the current mission tracker value
;; @returns: Current highest mission ID
(define-read-only (get-mission-count)
  (var-get mission-tracker)
)
