# AccomplishmentDAO Smart Contract

## Overview
A complete Clarity smart contract implementing an achievement recognition protocol for the Stacks blockchain. The contract enables peer-driven voting on professional accomplishments with tokenized rewards and reputation tracking.

## Key Features

### 1. **Accomplishment Submission**
- Users can submit accomplishments with a title and description
- Each submission is assigned a unique ID
- Submissions are tracked with metadata including submitter, timestamp, and voting status

### 2. **Peer-Driven Voting System**
- Community members vote on accomplishments (for/against)
- Voting period: ~24 hours (144 blocks)
- Minimum 3 votes required for finalization
- 66% approval threshold needed
- Voters cannot vote on their own submissions
- One vote per user per accomplishment

### 3. **Tokenized Reputation System**
- Fungible token (reputation-token) for tracking reputation
- Rewards structure:
  - 100 tokens for approved accomplishments
  - 10 tokens for valid voting participation
- Prevents double-claiming of rewards

### 4. **Reputation Tracking**
- Tracks comprehensive user statistics:
  - Total reputation earned
  - Accomplishments submitted
  - Accomplishments approved
  - Votes cast

### 5. **Vote Finalization**
- Anyone can finalize voting after the voting period ends
- Automatically calculates approval percentage
- Updates accomplishment status (approved/rejected)
- Enforces minimum vote threshold

## Contract Functions

### Public Functions

1. **submit-accomplishment** - Submit a new accomplishment for peer review
2. **vote-on-accomplishment** - Cast a vote (for/against) on an accomplishment
3. **finalize-voting** - Finalize voting and determine outcome
4. **claim-accomplishment-reward** - Claim reputation tokens for approved accomplishment
5. **claim-voting-reward** - Claim reputation tokens for voting participation

### Read-Only Functions

1. **get-accomplishment** - Get accomplishment details
2. **get-vote** - Get a user's vote on an accomplishment
3. **get-user-reputation** - Get user reputation data
4. **get-reputation-balance** - Get user's reputation token balance
5. **get-total-reputation-distributed** - Get total reputation distributed
6. **get-accomplishment-count** - Get total number of accomplishments
7. **is-voting-open** - Check if voting is still open
8. **has-claimed-voting-reward** - Check if user claimed voting reward

## Data Structures

### Accomplishments Map
- accomplishment-id (uint)
- submitter (principal)
- title (string-ascii 256)
- description (string-ascii 1024)
- submission-height (uint)
- votes-for (uint)
- votes-against (uint)
- total-votes (uint)
- status (string-ascii 20)
- reward-claimed (bool)

### User Reputation Map
- total-reputation (uint)
- accomplishments-submitted (uint)
- accomplishments-approved (uint)
- votes-cast (uint)

## Security Features

- Prevents double voting
- Prevents self-voting
- Prevents double claiming of rewards
- Time-locked voting periods
- Minimum vote thresholds
- Authorization checks on all reward claims

## Configuration Parameters

- **voting-period**: 144 blocks (~24 hours)
- **min-votes-required**: 3 votes minimum
- **approval-threshold**: 66% approval needed
- **reward-per-approved-accomplishment**: 100 tokens
- **reward-per-valid-vote**: 10 tokens

## Contract Status

✅ **Compilation**: Successful with no errors
⚠️ **Warnings**: 7 warnings about potentially unchecked data (standard for user inputs)

## Next Steps

To test and deploy this contract:

1. Run tests: `npm install && npm test`
2. Deploy to devnet: `clarinet integrate`
3. Deploy to testnet/mainnet: Configure deployment settings in Clarinet.toml

## Use Cases

- Professional skill endorsements
- Project milestone recognition
- Community achievement validation
- Peer-reviewed accomplishment portfolios
- Decentralized reputation systems
