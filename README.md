
TreeX is a blockchain-based tree planting verification system that leverages satellite imagery to provide immutable proof of reforestation efforts. This smart contract platform enables transparent tracking of tree planting initiatives, verification of growth progress, and rewards for successful reforestation projects.

## Overview

TreeX connects environmental organizations, validators, and sponsors through a decentralized system that ensures accountability in reforestation projects. Using satellite data as proof, the platform creates an auditable trail of environmental impact.

## Core Features

### Project Registration
- Organizations can register reforestation projects with location coordinates
- Each project includes metadata: area size, target tree count, and timeline
- Projects are assigned unique identifiers for tracking

### Satellite Verification
- Authorized validators submit satellite imagery proofs
- Multi-stage verification process (planted, growing, mature)
- Timestamped verification records with coordinate validation

### Milestone Tracking
- Projects progress through defined stages: registered, verified-planted, verified-growing, verified-mature
- Each milestone requires validator confirmation
- Automated status updates based on verification submissions

### Reward Distribution
- Sponsors can fund reforestation projects with STX tokens
- Rewards unlock at different milestones
- Transparent fund distribution to project owners

### Validator Management
- Decentralized validator network
- Reputation system based on verification accuracy
- Authority management by contract administrator

## Technical Architecture

### Data Structures
- **Projects**: Comprehensive project metadata and status tracking
- **Verifications**: Satellite proof submissions with coordinates and timestamps
- **Validators**: Authorized verifier registry with reputation scores
- **Sponsorships**: Funding allocations tied to project milestones

### Security Features
- Role-based access control (admin, validators, project owners)
- Coordinate boundary validation
- Double-verification prevention
- Immutable audit trail

## Smart Contract Functions

### Administrative
- `initialize-validator`: Add authorized satellite data verifiers
- `update-validator-reputation`: Adjust validator standing
- `deactivate-validator`: Remove validator authorization

### Project Management
- `register-project`: Create new reforestation initiative
- `update-project-status`: Modify project state
- `get-project-details`: Query project information

### Verification Workflow
- `submit-verification`: Validators submit satellite proofs
- `verify-tree-planting`: Confirm initial planting completion
- `verify-growth-milestone`: Validate tree growth progress
- `verify-maturity`: Confirm project completion

### Financial Operations
- `sponsor-project`: Fund reforestation efforts
- `release-milestone-reward`: Distribute earned rewards
- `get-project-funding`: Query sponsorship amounts

## Usage

### For Environmental Organizations
1. Register your reforestation project with precise coordinates
2. Provide detailed project specifications and timeline
3. Submit periodic updates and local verification data
4. Receive milestone-based rewards as verification progresses

### For Satellite Data Validators
1. Obtain validator authorization from platform administrators
2. Access registered projects requiring verification
3. Submit satellite imagery proofs with accurate coordinates
4. Build reputation through consistent, accurate verifications

### For Sponsors
1. Browse active reforestation projects
2. Fund projects aligned with environmental goals
3. Track verification progress transparently
4. Support global reforestation through blockchain technology

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for transaction signing

### Development Setup

```bash
# Verify contract syntax
clarinet check

# Run test suite
clarinet test

# Launch local devnet
clarinet integrate
```

## Project Status Lifecycle

1. **Registered** - Project created, awaiting initial verification
2. **Verified-Planted** - Satellite confirms tree planting activity
3. **Verified-Growing** - Growth milestone achieved and confirmed
4. **Verified-Mature** - Trees reach maturity, project complete
5. **Cancelled** - Project discontinued or failed verification

## Environmental Impact

TreeX creates transparent accountability for reforestation efforts by:
- Preventing fraudulent tree planting claims
- Providing verifiable proof of environmental impact
- Enabling global participation in reforestation funding
- Creating permanent records of ecological restoration

## Contributing

This project demonstrates blockchain applications in environmental conservation. Feedback and contributions supporting transparent, verifiable reforestation efforts are welcome.

## License

MIT License - Supporting open-source environmental technology

---

**Building a verifiable future, one tree at a time.**
