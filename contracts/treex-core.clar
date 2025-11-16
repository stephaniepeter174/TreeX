;; TreeX - Satellite-Verified Reforestation Platform
;; A decentralized system for tracking and verifying tree planting initiatives using satellite data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-project-not-found (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-verified (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-invalid-coordinates (err u106))
(define-constant err-validator-not-found (err u107))
(define-constant err-validator-inactive (err u108))
(define-constant err-invalid-project-id (err u109))
(define-constant err-project-already-exists (err u110))
(define-constant err-invalid-area (err u111))
(define-constant err-invalid-tree-count (err u112))
(define-constant err-transfer-failed (err u113))
(define-constant err-no-rewards-available (err u114))
(define-constant err-milestone-not-reached (err u115))

;; Project status constants
(define-constant status-registered u1)
(define-constant status-verified-planted u2)
(define-constant status-verified-growing u3)
(define-constant status-verified-mature u4)
(define-constant status-cancelled u5)

;; Verification type constants
(define-constant verification-type-planting u1)
(define-constant verification-type-growth u2)
(define-constant verification-type-maturity u3)

;; Data Variables
(define-data-var project-id-nonce uint u0)
(define-data-var verification-id-nonce uint u0)
(define-data-var total-trees-planted uint u0)
(define-data-var total-area-reforested uint u0)

;; Data Maps

;; Projects: Stores all reforestation project data
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 200),
    latitude: int,
    longitude: int,
    area-hectares: uint,
    target-trees: uint,
    actual-trees: uint,
    status: uint,
    registered-at: uint,
    last-verified-at: uint,
    verification-count: uint,
    total-funding: uint,
    rewards-claimed: uint
  }
)

;; Validators: Authorized satellite data verifiers
(define-map validators
  { validator: principal }
  {
    name: (string-ascii 100),
    authorized-at: uint,
    verification-count: uint,
    reputation-score: uint,
    is-active: bool
  }
)

;; Verifications: Individual satellite verification records
(define-map verifications
  { verification-id: uint }
  {
    project-id: uint,
    validator: principal,
    verification-type: uint,
    satellite-proof-hash: (string-ascii 64),
    verified-at: uint,
    latitude: int,
    longitude: int,
    tree-count-observed: uint,
    notes: (string-ascii 500)
  }
)

;; Project verifications: Links projects to their verifications
(define-map project-verifications
  { project-id: uint, verification-type: uint }
  { verification-id: uint, verified: bool }
)

;; Sponsorships: Funding allocated to projects
(define-map sponsorships
  { project-id: uint, sponsor: principal }
  {
    amount: uint,
    sponsored-at: uint,
    milestone-rewards: uint
  }
)

;; Project sponsors list
(define-map project-total-funding
  { project-id: uint }
  { total-amount: uint }
)

;; Read-only functions

;; Get project details by ID
(define-read-only (get-project-details (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get validator information
(define-read-only (get-validator-info (validator principal))
  (map-get? validators { validator: validator })
)

;; Get verification details
(define-read-only (get-verification (verification-id uint))
  (map-get? verifications { verification-id: verification-id })
)

;; Check if project has specific verification type
(define-read-only (is-project-verified (project-id uint) (verification-type uint))
  (default-to false
    (get verified (map-get? project-verifications 
      { project-id: project-id, verification-type: verification-type }))
  )
)

;; Get project funding amount
(define-read-only (get-project-funding (project-id uint))
  (default-to u0
    (get total-amount (map-get? project-total-funding { project-id: project-id }))
  )
)

;; Get sponsorship details
(define-read-only (get-sponsorship (project-id uint) (sponsor principal))
  (map-get? sponsorships { project-id: project-id, sponsor: sponsor })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-projects: (var-get project-id-nonce),
    total-verifications: (var-get verification-id-nonce),
    total-trees-planted: (var-get total-trees-planted),
    total-area-reforested: (var-get total-area-reforested)
  }
)

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Check if caller is authorized validator
(define-private (is-authorized-validator (validator principal))
  (match (map-get? validators { validator: validator })
    validator-data (and (get is-active validator-data) true)
    false
  )
)

;; Validate coordinates are within reasonable bounds
(define-private (validate-coordinates (latitude int) (longitude int))
  (and
    (and (>= latitude -90000000) (<= latitude 90000000))
    (and (>= longitude -180000000) (<= longitude 180000000))
  )
)

;; Public functions

;; Initialize a new validator
(define-public (initialize-validator (validator principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set validators
      { validator: validator }
      {
        name: name,
        authorized-at: stacks-block-height,
        verification-count: u0,
        reputation-score: u100,
        is-active: true
      }
    ))
  )
)

;; Update validator reputation score
(define-public (update-validator-reputation (validator principal) (new-score uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? validators { validator: validator })
      validator-data
        (ok (map-set validators
          { validator: validator }
          (merge validator-data { reputation-score: new-score })
        ))
      err-validator-not-found
    )
  )
)

;; Deactivate a validator
(define-public (deactivate-validator (validator principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? validators { validator: validator })
      validator-data
        (ok (map-set validators
          { validator: validator }
          (merge validator-data { is-active: false })
        ))
      err-validator-not-found
    )
  )
)

;; Register a new reforestation project
(define-public (register-project
    (name (string-ascii 100))
    (location (string-ascii 200))
    (latitude int)
    (longitude int)
    (area-hectares uint)
    (target-trees uint)
  )
  (let
    (
      (new-project-id (+ (var-get project-id-nonce) u1))
    )
    (asserts! (validate-coordinates latitude longitude) err-invalid-coordinates)
    (asserts! (> area-hectares u0) err-invalid-area)
    (asserts! (> target-trees u0) err-invalid-tree-count)
    
    (map-set projects
      { project-id: new-project-id }
      {
        owner: tx-sender,
        name: name,
        location: location,
        latitude: latitude,
        longitude: longitude,
        area-hectares: area-hectares,
        target-trees: target-trees,
        actual-trees: u0,
        status: status-registered,
        registered-at: stacks-block-height,
        last-verified-at: u0,
        verification-count: u0,
        total-funding: u0,
        rewards-claimed: u0
      }
    )
    
    (var-set project-id-nonce new-project-id)
    (ok new-project-id)
  )
)

;; Submit satellite verification proof
(define-public (submit-verification
    (project-id uint)
    (verification-type uint)
    (satellite-proof-hash (string-ascii 64))
    (latitude int)
    (longitude int)
    (tree-count-observed uint)
    (notes (string-ascii 500))
  )
  (let
    (
      (new-verification-id (+ (var-get verification-id-nonce) u1))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-authorized-validator tx-sender) err-not-authorized)
    (asserts! (validate-coordinates latitude longitude) err-invalid-coordinates)
    (asserts! (not (is-project-verified project-id verification-type)) err-already-verified)
    
    (map-set verifications
      { verification-id: new-verification-id }
      {
        project-id: project-id,
        validator: tx-sender,
        verification-type: verification-type,
        satellite-proof-hash: satellite-proof-hash,
        verified-at: stacks-block-height,
        latitude: latitude,
        longitude: longitude,
        tree-count-observed: tree-count-observed,
        notes: notes
      }
    )
    
    (map-set project-verifications
      { project-id: project-id, verification-type: verification-type }
      { verification-id: new-verification-id, verified: true }
    )
    
    ;; Update validator stats
    (match (map-get? validators { validator: tx-sender })
      validator-data
        (map-set validators
          { validator: tx-sender }
          (merge validator-data 
            { verification-count: (+ (get verification-count validator-data) u1) }
          )
        )
      false
    )
    
    ;; Update project stats
    (map-set projects
      { project-id: project-id }
      (merge project
        {
          last-verified-at: stacks-block-height,
          verification-count: (+ (get verification-count project) u1),
          actual-trees: tree-count-observed
        }
      )
    )
    
    (var-set verification-id-nonce new-verification-id)
    (ok new-verification-id)
  )
)

;; Verify tree planting completion
(define-public (verify-tree-planting (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-authorized-validator tx-sender) err-not-authorized)
    (asserts! (is-eq (get status project) status-registered) err-invalid-status)
    (asserts! (is-project-verified project-id verification-type-planting) err-milestone-not-reached)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-verified-planted })
    )
    
    (var-set total-trees-planted 
      (+ (var-get total-trees-planted) (get actual-trees project))
    )
    
    (ok true)
  )
)

;; Verify growth milestone
(define-public (verify-growth-milestone (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-authorized-validator tx-sender) err-not-authorized)
    (asserts! (is-eq (get status project) status-verified-planted) err-invalid-status)
    (asserts! (is-project-verified project-id verification-type-growth) err-milestone-not-reached)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-verified-growing })
    )
    
    (ok true)
  )
)

;; Verify maturity milestone
(define-public (verify-maturity (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-authorized-validator tx-sender) err-not-authorized)
    (asserts! (is-eq (get status project) status-verified-growing) err-invalid-status)
    (asserts! (is-project-verified project-id verification-type-maturity) err-milestone-not-reached)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-verified-mature })
    )
    
    (var-set total-area-reforested 
      (+ (var-get total-area-reforested) (get area-hectares project))
    )
    
    (ok true)
  )
)

;; Sponsor a reforestation project
(define-public (sponsor-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (current-funding (get-project-funding project-id))
    )
    (asserts! (> amount u0) err-insufficient-funds)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set sponsorships
      { project-id: project-id, sponsor: tx-sender }
      {
        amount: amount,
        sponsored-at: stacks-block-height,
        milestone-rewards: u0
      }
    )
    
    (map-set project-total-funding
      { project-id: project-id }
      { total-amount: (+ current-funding amount) }
    )
    
    (map-set projects
      { project-id: project-id }
      (merge project { total-funding: (+ current-funding amount) })
    )
    
    (ok true)
  )
)

;; Release milestone reward to project owner
(define-public (release-milestone-reward (project-id uint) (milestone uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (total-funding (get total-funding project))
      (rewards-claimed (get rewards-claimed project))
      (available-rewards (- total-funding rewards-claimed))
      (reward-amount (/ available-rewards u3))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> available-rewards u0) err-no-rewards-available)
    (asserts! (>= (get status project) status-verified-planted) err-milestone-not-reached)
    
    (try! (as-contract (stx-transfer? reward-amount tx-sender (get owner project))))
    
    (map-set projects
      { project-id: project-id }
      (merge project { rewards-claimed: (+ rewards-claimed reward-amount) })
    )
    
    (ok reward-amount)
  )
)

;; Update project status (admin only)
(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (<= new-status status-cancelled) err-invalid-status)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: new-status })
    )
    
    (ok true)
  )
)

;; Cancel a project
(define-public (cancel-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner project)) (is-contract-owner)) err-not-authorized)
    
    (map-set projects
      { project-id: project-id }
      (merge project { status: status-cancelled })
    )
    
    (ok true)
  )
)

;; title: treex-core
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

