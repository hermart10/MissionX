MissionX 🚀
Decentralized Interstellar Mission Funding Platform

MissionX is a smart contract platform built on Stacks that enables space agencies and organizations to collaboratively fund and execute interstellar missions. The platform creates a decentralized ecosystem where mission commanders can propose expeditions, sponsors can fund them, and successful research delivery is incentivized through bonus rewards.

🌟 Features
Mission Planning: Mission commanders can propose new interstellar expeditions with custom funding requirements
Decentralized Sponsorship: Any agency can sponsor missions by providing the required funding
Research Incentives: Successful mission completion rewards both commanders and sponsors
Treasury Management: Built-in treasury system for managing agency funds
Mission Tracking: Complete lifecycle tracking from planning to completion
📋 Contract Overview
Mission Lifecycle
PLANNING → Mission commander creates a new mission proposal
ACTIVE → A sponsor funds the mission and it launches
COMPLETED → Commander delivers research and claims rewards
Key Components
Mission Commanders: Create and execute missions
Space Sponsors: Provide funding for missions
Agency Treasuries: Store and manage funds for each participating agency
Research Bonuses: Additional rewards for successful mission completion
🛠 Contract Functions
Public Functions
plan-mission
(plan-mission (funding-required uint) (research-bonus uint) (mission-cycles uint))
Creates a new interstellar mission proposal.

Parameters:

funding-required: Amount of funding needed for the mission
research-bonus: Bonus percentage (e.g., 20 = 20% bonus)
mission-cycles: Number of blocks required to complete the mission
Returns: Mission ID if successful

Example:

(contract-call? .missionx plan-mission u1000 u25 u144) ;; 1000 units funding, 25% bonus, 144 blocks duration
sponsor-mission
(sponsor-mission (mission-id uint))
Sponsors an existing mission, providing the required funding and launching it.

Parameters:

mission-id: ID of the mission to sponsor
Returns: true if sponsorship successful

Requirements:

Mission must not already be sponsored
Sponsor must have sufficient treasury balance
Mission must be in PLANNING phase
deliver-research
(deliver-research (mission-id uint))
Delivers research results and claims rewards after mission completion.

Parameters:

mission-id: ID of the completed mission
Returns: true if research delivery successful

Requirements:

Must be called by the mission commander
Mission must be in ACTIVE phase
Required mission cycles must have passed
Commander must have sufficient funds for the research payout
fund-treasury
(fund-treasury (amount uint))
Adds funds to the caller's agency treasury.

Parameters:

amount: Amount to add to treasury
Returns: true if successful

Read-Only Functions
get-mission-details
(get-mission-details (mission-id uint))
Retrieves complete details of a specific mission.

Returns: Mission object containing:

mission-commander: Principal who created the mission
space-sponsor: Principal who sponsored the mission (optional)
funding-required: Required funding amount
research-bonus: Bonus percentage for completion
mission-cycles: Duration in blocks
launch-block: Block when mission was launched (optional)
mission-phase: Current phase (PLANNING/ACTIVE/COMPLETED)
get-treasury-balance
(get-treasury-balance (agency principal))
Gets the treasury balance for a specific agency.

Parameters:

agency: Principal address of the agency
Returns: Treasury balance

get-mission-count
(get-mission-count)
Gets the total number of missions created.

Returns: Current highest mission ID

💰 Economic Model
Funding Flow
Mission Creation: Commander proposes mission with funding requirements
Sponsorship: Sponsor transfers funding to commander's treasury
Research Delivery: Commander pays back funding + bonus to sponsor
Bonus Calculation
Research payout = funding-required + (funding-required * research-bonus / 100)

Example:

Funding required: 1000 units
Research bonus: 25%
Total payout: 1000 + (1000 * 25 / 100) = 1250 units
🚨 Error Codes
Code	Error	Description
u100	ERR-NOT-MISSION-COMMANDER	Only mission commander can perform this action
u101	ERR-MISSION-ALREADY-SPONSORED	Mission has already been sponsored
u102	ERR-INSUFFICIENT-RESOURCES	Not enough funds in treasury
u103	ERR-MISSION-NOT-LAUNCHED	Mission has not been launched yet
u104	ERR-MISSION-NOT-COMPLETE	Mission cycles not yet completed
🎯 Usage Examples
Creating and Funding a Mission
;; 1. Fund your treasury
(contract-call? .missionx fund-treasury u2000)

;; 2. Plan a mission (as commander)
(contract-call? .missionx plan-mission u1000 u30 u288) ;; Returns mission-id u1

;; 3. Sponsor the mission (as different agency)
(contract-call? .missionx sponsor-mission u1)

;; 4. Wait for mission cycles to complete...

;; 5. Deliver research (as commander)
(contract-call? .missionx deliver-research u1)
Checking Mission Status
;; Get mission details
(contract-call? .missionx get-mission-details u1)

;; Check agency treasury
(contract-call? .missionx get-treasury-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get total mission count
(contract-call? .missionx get-mission-count)
🏗 Architecture
Data Structures
Space Missions Map:

{
  mission-id: uint → {
    mission-commander: principal,
    space-sponsor: (optional principal),
    funding-required: uint,
    research-bonus: uint,
    mission-cycles: uint,
    launch-block: (optional uint),
    mission-phase: (string-ascii 20)
  }
}
Agency Treasuries Map:

{
  principal → uint  ;; Agency address → Treasury balance
}
State Variables
mission-tracker: Tracks the latest mission ID for auto-incrementing
🔐 Security Considerations
Access Control: Only mission commanders can deliver research for their missions
Double Spending Prevention: Missions cannot be sponsored multiple times
Balance Validation: All fund transfers verify sufficient treasury balances
Timing Constraints: Research delivery enforces mission cycle completion
State Validation: Functions validate mission phases before execution
🚀 Deployment
Prerequisites
Stacks blockchain testnet/mainnet access
Clarity CLI or Stacks wallet for deployment
STX tokens for deployment fees
Deployment Steps
Compile Contract:

clarinet check
Deploy to Testnet:

clarinet deploy --testnet
Deploy to Mainnet:

clarinet deploy --mainnet
🧪 Testing
Unit Tests
;; Test mission creation
(define-test mission-creation-test
  (let ((mission-id (unwrap-panic (contract-call? .missionx plan-mission u1000 u20 u100))))
    (asserts! (is-eq mission-id u1) (err "Mission ID should be 1"))
  )
)

;; Test sponsorship flow
(define-test sponsorship-flow-test
  (begin
    (unwrap-panic (contract-call? .missionx fund-treasury u2000))
    (let ((mission-id (unwrap-panic (contract-call? .missionx plan-mission u1000 u25 u50))))
      (unwrap-panic (contract-call? .missionx sponsor-mission mission-id))
      (let ((mission-details (unwrap-panic (contract-call? .missionx get-mission-details mission-id))))
        (asserts! (is-eq (get mission-phase mission-details) "ACTIVE") (err "Mission should be active"))
      )
    )
  )
)
🎮 Use Cases
Space Agency Collaboration
Multiple agencies can pool resources for ambitious missions
Risk sharing between sponsors and commanders
Transparent funding and execution tracking
Research Incentivization
Bonus rewards encourage successful mission completion
Long-term commitment through mission cycles
Performance-based compensation model
Decentralized Space Exploration
No central authority controlling mission approval
Open participation for qualified agencies
Transparent mission economics
🔮 Future Enhancements
Multi-sponsor Support: Allow multiple sponsors per mission
Partial Funding: Enable partial sponsorship and funding pools
Mission Categories: Different types of missions with varying requirements
Reputation System: Track agency performance over time
NFT Integration: Mint mission completion certificates
DAO Governance: Community-driven mission approval process
📊 Metrics and Analytics
Track key platform metrics:

Total missions created
Success rate of missions
Average funding amounts
Most active agencies
Research bonus trends