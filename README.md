# AccomplishmentDAO

A decentralized achievement recognition protocol built on the Stacks blockchain that enables peer-driven voting for professional accomplishments with tokenized acknowledgment and reputation accumulation mechanics.

## Overview

AccomplishmentDAO is a Clarity smart contract that empowers communities to validate and recognize professional achievements through democratic voting. Users can submit accomplishments, participate in peer reviews, and earn reputation tokens based on community recognition. The protocol implements a DAO mechanism for transparent achievement validation with built-in incentives for active participation.

## Features

### Accomplishment Management
- Submit professional accomplishments with title and description
- Track submission metadata including timestamp and unique identifiers
- Support for accomplishments up to 256 characters (title) and 1024 characters (description)
- Immutable record of all submissions on the blockchain

### Democratic Voting System
- Community-driven peer review mechanism
- Time-bound voting periods (approximately 24 hours)
- Anti-gaming measures: no self-voting allowed
- One vote per user per accomplishment to prevent manipulation
- Binary voting (for/against) with transparent tallying
- Configurable approval thresholds (default: 66% approval required)

### Tokenized Reputation System
- SIP-010 compliant fungible reputation token
- Rewards for approved accomplishments (100 tokens)
- Incentives for voting participation (10 tokens per vote)
- Prevention of double-claiming mechanisms
- Cumulative reputation tracking across all user activities

### Comprehensive Analytics
- Track total accomplishments submitted per user
- Monitor approval rates and voting patterns
- View aggregate reputation distribution across the network
- Query individual user statistics and reputation history

### Automated Finalization
- Anyone can trigger vote finalization after the voting period
- Automatic calculation of approval percentages
- Status updates (pending, approved, rejected)
- Enforcement of minimum vote thresholds

## Technical Specifications

### Smart Contract Details
- **Language**: Clarity
- **Blockchain**: Stacks
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Token Standard**: SIP-010 (Fungible Token)

### Configuration Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `voting-period` | 144 blocks | Approximately 24 hours (10-minute block time) |
| `min-votes-required` | 3 votes | Minimum votes needed to finalize |
| `approval-threshold` | 66% | Percentage approval required for success |
| `reward-per-approved-accomplishment` | 100 tokens | Reward for approved submissions |
| `reward-per-valid-vote` | 10 tokens | Reward for voting participation |

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u100` | `err-owner-only` | Action restricted to contract owner |
| `u101` | `err-not-found` | Accomplishment does not exist |
| `u102` | `err-already-voted` | User has already voted on this accomplishment |
| `u103` | `err-voting-closed` | Voting period has ended or not applicable |
| `u104` | `err-unauthorized` | User not authorized for this action |
| `u105` | `err-already-claimed` | Reward has already been claimed |
| `u106` | `err-invalid-threshold` | Minimum vote threshold not met |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- Node.js v18 or higher
- npm or yarn package manager

### Setup Instructions

1. Clone the repository:
```bash
git clone https://github.com/yourusername/AccomplishmentDAO.git
cd AccomplishmentDAO
```

2. Navigate to the contract directory:
```bash
cd AccomplishmentDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Submit an Accomplishment

```clarity
(contract-call? .AccomplishmentDAO submit-accomplishment
  "Completed Full-Stack Web3 Course"
  "Successfully completed a comprehensive 12-week Web3 development course covering Solidity, Clarity, and dApp architecture")
```

**Returns**: `(ok u0)` where `u0` is the accomplishment ID

### Vote on an Accomplishment

```clarity
;; Vote in favor
(contract-call? .AccomplishmentDAO vote-on-accomplishment u0 true)

;; Vote against
(contract-call? .AccomplishmentDAO vote-on-accomplishment u0 false)
```

**Returns**: `(ok true)` on successful vote

### Finalize Voting

```clarity
(contract-call? .AccomplishmentDAO finalize-voting u0)
```

**Returns**: `(ok true)` if approved, `(ok false)` if rejected

### Claim Rewards

```clarity
;; Claim accomplishment reward (submitter only)
(contract-call? .AccomplishmentDAO claim-accomplishment-reward u0)

;; Claim voting participation reward
(contract-call? .AccomplishmentDAO claim-voting-reward u0)
```

**Returns**: `(ok u100)` or `(ok u10)` indicating tokens minted

### Query Information

```clarity
;; Get accomplishment details
(contract-call? .AccomplishmentDAO get-accomplishment u0)

;; Check user reputation
(contract-call? .AccomplishmentDAO get-user-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get reputation token balance
(contract-call? .AccomplishmentDAO get-reputation-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check if voting is open
(contract-call? .AccomplishmentDAO is-voting-open u0)
```

## Contract Functions Documentation

### Public Functions

#### `submit-accomplishment`
Submits a new accomplishment for peer review.

**Parameters**:
- `title` (string-ascii 256): Brief title of the accomplishment
- `description` (string-ascii 1024): Detailed description

**Returns**: `(ok uint)` with the new accomplishment ID

**Example**:
```clarity
(submit-accomplishment "Published Research Paper" "Published peer-reviewed research on blockchain scalability in the Journal of Distributed Systems")
```

#### `vote-on-accomplishment`
Casts a vote on a pending accomplishment.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment to vote on
- `vote-for` (bool): `true` for approval, `false` for rejection

**Returns**: `(ok true)` on success

**Constraints**:
- Voting period must be active
- User must not have already voted
- User cannot vote on their own submission

#### `finalize-voting`
Finalizes the voting period and determines the outcome.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment to finalize

**Returns**: `(ok bool)` - `true` if approved, `false` if rejected

**Constraints**:
- Voting period must have ended
- Minimum vote threshold must be met (3 votes)
- Status must be pending

#### `claim-accomplishment-reward`
Claims reputation tokens for an approved accomplishment.

**Parameters**:
- `accomplishment-id` (uint): The ID of the approved accomplishment

**Returns**: `(ok uint)` with the amount of tokens minted (100)

**Constraints**:
- Caller must be the submitter
- Accomplishment must be approved
- Reward must not have been claimed already

#### `claim-voting-reward`
Claims reputation tokens for voting participation.

**Parameters**:
- `accomplishment-id` (uint): The ID of the finalized accomplishment

**Returns**: `(ok uint)` with the amount of tokens minted (10)

**Constraints**:
- Voting must be finalized (approved or rejected)
- User must have voted on the accomplishment
- Reward must not have been claimed already

### Read-Only Functions

#### `get-accomplishment`
Retrieves complete details of an accomplishment.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment

**Returns**: `(optional {...})` with accomplishment data or `none`

#### `get-vote`
Retrieves a user's vote on a specific accomplishment.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment
- `voter` (principal): The address of the voter

**Returns**: `(optional {vote: bool})` or `none`

#### `get-user-reputation`
Retrieves comprehensive reputation statistics for a user.

**Parameters**:
- `user` (principal): The address of the user

**Returns**: `(optional {...})` containing:
- `total-reputation`: Total tokens earned
- `accomplishments-submitted`: Count of submissions
- `accomplishments-approved`: Count of approved submissions
- `votes-cast`: Number of votes cast

#### `get-reputation-balance`
Gets the reputation token balance for a user.

**Parameters**:
- `user` (principal): The address of the user

**Returns**: `(ok uint)` with the token balance

#### `get-total-reputation-distributed`
Returns the total amount of reputation tokens distributed network-wide.

**Returns**: `(ok uint)` with the total amount

#### `get-accomplishment-count`
Gets the total number of accomplishments submitted.

**Returns**: `(ok uint)` with the count

#### `is-voting-open`
Checks if voting is currently active for an accomplishment.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment

**Returns**: `(ok bool)` - `true` if voting is open, `false` otherwise

#### `has-claimed-voting-reward`
Checks if a user has claimed their voting reward.

**Parameters**:
- `accomplishment-id` (uint): The ID of the accomplishment
- `voter` (principal): The address of the voter

**Returns**: `(ok bool)` - `true` if claimed, `false` otherwise

## Data Structures

### Accomplishments Map
Stores all accomplishment data indexed by accomplishment ID.

```clarity
{
  accomplishment-id: uint,
  submitter: principal,
  title: (string-ascii 256),
  description: (string-ascii 1024),
  submission-height: uint,
  votes-for: uint,
  votes-against: uint,
  total-votes: uint,
  status: (string-ascii 20),  // "pending", "approved", or "rejected"
  reward-claimed: bool
}
```

### Votes Map
Tracks individual votes with composite key of accomplishment ID and voter address.

```clarity
{
  accomplishment-id: uint,
  voter: principal,
  vote: bool  // true = for, false = against
}
```

### User Reputation Map
Maintains cumulative statistics for each user.

```clarity
{
  user: principal,
  total-reputation: uint,
  accomplishments-submitted: uint,
  accomplishments-approved: uint,
  votes-cast: uint
}
```

### Voting Rewards Claimed Map
Prevents double-claiming of voting participation rewards.

```clarity
{
  accomplishment-id: uint,
  voter: principal,
  claimed: bool
}
```

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
::deploy_contract AccomplishmentDAO
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
deployment_fee_rate = 10
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully

4. Apply deployment:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

1. Verify contract deployment:
```bash
clarinet deployments get-status --mainnet
```

2. Test basic functionality:
```clarity
;; Submit a test accomplishment
(contract-call? .AccomplishmentDAO submit-accomplishment "Test" "Test description")

;; Query accomplishment count
(contract-call? .AccomplishmentDAO get-accomplishment-count)
```

## Testing

### Running Tests

Run the complete test suite:
```bash
npm test
```

Run tests with coverage report:
```bash
npm run test:report
```

Run tests in watch mode:
```bash
npm run test:watch
```

### Test Coverage

The test suite covers:
- Accomplishment submission workflows
- Voting mechanics and constraints
- Vote finalization logic
- Reward claiming mechanisms
- Authorization and access control
- Error conditions and edge cases
- Token minting and distribution

## Security Notes

### Security Features

1. **Anti-Gaming Mechanisms**
   - Users cannot vote on their own submissions
   - One vote per user per accomplishment
   - Double-claim prevention for all rewards

2. **Time-Lock Protection**
   - Voting periods are strictly enforced
   - Finalization only after voting period ends
   - Block height-based timing for consistency

3. **Authorization Checks**
   - Reward claims verified against submitter/voter identity
   - Status checks prevent premature reward claims
   - Principal verification on all state-changing operations

4. **Threshold Enforcement**
   - Minimum vote requirements for finalization
   - Configurable approval percentages
   - Protection against low-participation attacks

### Security Considerations

1. **Token Economics**
   - Reputation tokens have no maximum supply
   - Consider implementing supply caps for production use
   - Monitor for potential inflation dynamics

2. **Voting Period**
   - 24-hour default may be too short for some communities
   - Consider adjustable voting periods based on accomplishment type
   - Block time variations on Stacks should be monitored

3. **Sybil Resistance**
   - Contract does not inherently prevent Sybil attacks
   - Consider integrating identity verification solutions
   - May benefit from stake-weighted voting mechanisms

4. **Governance**
   - Current parameters are immutable after deployment
   - Consider implementing governance mechanisms for parameter updates
   - Owner privileges are currently limited (contract-owner defined but not used)

5. **Front-Running**
   - Vote finalization is open to any caller
   - No financial incentive for finalization manipulation
   - Consider implementing finalization rewards if needed

### Audit Status

This contract has not undergone a professional security audit. It is recommended to:
- Conduct a comprehensive security audit before mainnet deployment
- Perform extensive testing on testnet with real users
- Implement bug bounty program for production deployments
- Monitor contract activity for anomalous patterns

### Best Practices for Users

1. **Submitters**
   - Provide clear, verifiable accomplishment descriptions
   - Include supporting information or links when possible
   - Monitor voting progress during the voting period

2. **Voters**
   - Review accomplishment details thoroughly before voting
   - Consider the credibility of claims
   - Participate consistently to earn reputation

3. **Integration Developers**
   - Implement proper error handling for all contract calls
   - Verify voting periods before allowing user actions
   - Cache read-only calls to minimize RPC load
   - Display clear feedback for transaction results

## Use Cases

### Professional Development
- Skill endorsements from peers and colleagues
- Certification validation and recognition
- Professional milestone tracking
- Portfolio building with verifiable achievements

### Educational Environments
- Student accomplishment verification
- Peer assessment mechanisms
- Academic achievement recognition
- Learning milestone tracking

### Open Source Communities
- Contribution recognition systems
- Maintainer endorsements
- Project milestone validation
- Community reputation building

### DAOs and Organizations
- Member achievement tracking
- Role qualification verification
- Performance-based reputation systems
- Merit-based governance participation

## Project Structure

```
AccomplishmentDAO/
├── README.md
└── AccomplishmentDAO_contract/
    ├── contracts/
    │   └── AccomplishmentDAO.clar    # Main smart contract
    ├── tests/
    │   └── AccomplishmentDAO.test.ts # Test suite
    ├── settings/
    │   ├── Devnet.toml               # Local development config
    │   ├── Testnet.toml              # Testnet deployment config
    │   └── Mainnet.toml              # Mainnet deployment config
    ├── Clarinet.toml                 # Project configuration
    ├── package.json                  # Node dependencies
    └── tsconfig.json                 # TypeScript configuration
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices and style guidelines
- Add tests for all new functionality
- Update documentation for any changes
- Ensure all tests pass before submitting PR
- Keep commit messages clear and descriptive

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Join the community discussion
- Review existing documentation

## Acknowledgments

Built with:
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks Blockchain](https://www.stacks.co/) - Bitcoin-secured smart contract platform
- [Vitest](https://vitest.dev/) - Testing framework

## Version History

### v1.0.0 (Current)
- Initial release
- Core voting and reputation mechanics
- SIP-010 token implementation
- Complete test coverage
- Documentation and deployment guides

## Roadmap

Potential future enhancements:
- Governance mechanisms for parameter updates
- Multi-tier accomplishment categories
- Delegation and proxy voting
- Integration with identity verification systems
- Advanced analytics and leaderboards
- NFT badges for milestone achievements
- Cross-chain reputation bridging
