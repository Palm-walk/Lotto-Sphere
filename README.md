# Lotto Sphere 🎰

A perpetual lottery smart contract with compound interest mechanics and comprehensive reputation system built on the Stacks blockchain using Clarity.

## Overview

Lotto Sphere is an innovative decentralized lottery system that combines traditional lottery mechanics with DeFi principles. The contract features automated lottery rounds, compound interest on prize pools, and a sophisticated on-chain reputation system that rewards consistent participation.

## Key Features

### 🎲 Perpetual Lottery System
- **Continuous Operation**: New lottery rounds automatically begin after each winner is drawn
- **Fair Entry System**: One ticket per user per round to ensure equal chances
- **Minimum Participation**: Requires at least 5 participants before a winner can be drawn
- **Transparent Winner Selection**: Uses blockchain-based randomness for fair winner selection

### 💰 Compound Interest Mechanics
- **Growing Prize Pools**: Prize pools accumulate compound interest over time
- **5% Interest Rate**: Configurable interest rate applied to lottery pools
- **Time-Based Growth**: Interest compounds based on block height progression
- **Enhanced Rewards**: Longer lottery rounds result in larger prize pools

### 🏆 Comprehensive Reputation System
- **On-Chain Scoring**: All reputation metrics stored permanently on-chain
- **Multi-Factor Scoring**: Based on participation frequency, wins, and total winnings
- **Activity Tracking**: Records timestamps of all user interactions
- **Bonus Multipliers**: Higher reputation scores for consistent winners

### 🔐 Security & Administration
- **Access Controls**: Owner-only functions for emergency management
- **Input Validation**: Comprehensive checks on all user inputs
- **Balance Verification**: Ensures sufficient funds before transactions
- **Error Handling**: Descriptive error codes for debugging

## Technical Specifications

### Constants
```clarity
TICKET-PRICE: 1,000,000 microSTX (1 STX)
MIN-PARTICIPANTS: 5 users
INTEREST-RATE: 5% per period
REPUTATION-MULTIPLIER: 10 points per win
```

### Data Structures

#### Lottery Participants
- `lottery-id`: Current lottery round identifier
- `participant`: User's principal address
- `entry-time`: Block height when user entered
- `tickets`: Number of tickets (always 1 per user)

#### Lottery Details
- `total-pool`: Total STX in the current pool
- `participant-count`: Number of participants
- `winner`: Winner's address (optional)
- `end-time`: Block height when lottery ended
- `interest-accumulated`: Interest earned on the pool

#### User Reputation
- `total-winnings`: Cumulative STX won across all lotteries
- `total-entries`: Number of lottery rounds entered
- `win-count`: Number of lotteries won
- `reputation-score`: Calculated reputation score
- `last-activity`: Most recent interaction block height

#### User Balances
- `balance`: User's deposited funds for future lottery entries

## Public Functions

### Core Lottery Functions

#### `enter-lottery()`
Allows users to enter the current lottery round.

**Requirements:**
- Lottery must be active
- User must have at least 1 STX balance
- User cannot already be entered in current round

**Process:**
1. Transfers 1 STX from user to contract
2. Adds user to current lottery round
3. Updates pool size and participant count
4. Records participation in reputation system

#### `draw-winner()`
Selects a winner and distributes the prize pool.

**Requirements:**
- At least 5 participants in current round
- Lottery must be active

**Process:**
1. Calculates compound interest on prize pool
2. Selects random winner using blockchain entropy
3. Transfers enhanced prize pool to winner
4. Updates winner's reputation
5. Starts new lottery round

### Fund Management

#### `deposit-funds(amount)`
Allows users to deposit STX for future lottery entries.

#### `withdraw-funds(amount)`
Allows users to withdraw their deposited funds.

### Administrative

#### `toggle-lottery(active)`
**Owner only** - Enables or disables lottery functionality.

## Read-Only Functions

### Information Retrieval
- `get-lottery-id()`: Current lottery round number
- `get-current-pool()`: Current prize pool size
- `is-lottery-active()`: Lottery operational status
- `get-user-reputation(user)`: User's reputation metrics
- `get-user-balance(user)`: User's deposited balance
- `get-lottery-details(id)`: Details of specific lottery round
- `get-participant-info(id, participant)`: Participation details

### Calculations
- `calculate-compound-interest(principal, periods)`: Interest calculation utility

## Reputation Scoring Algorithm

The reputation system uses a multi-factor approach:

```
Base Score = (Win Count × 10) + Total Entries
Bonus Score = Total Winnings ÷ 1,000,000 STX
Final Reputation Score = Base Score + Bonus Score
```

### Reputation Benefits
- **Transparency**: All metrics visible on-chain
- **Historical Record**: Permanent participation history
- **Community Status**: Higher scores indicate experienced players
- **Future Utility**: Potential for reputation-based features

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100  | ERR-OWNER-ONLY | Function restricted to contract owner |
| 101  | ERR-NOT-FOUND | Requested data not found |
| 102  | ERR-INSUFFICIENT-BALANCE | User lacks required STX balance |
| 103  | ERR-INVALID-AMOUNT | Amount must be greater than 0 |
| 104  | ERR-LOTTERY-CLOSED | Lottery is currently inactive |
| 105  | ERR-ALREADY-ENTERED | User already entered current round |
| 106  | ERR-NO-PARTICIPANTS | Insufficient participants for draw |

## Deployment Guide

### Prerequisites
- Clarinet CLI installed
- Stacks wallet with STX for deployment
- Node.js and npm for testing

### Setup Steps

1. **Clone and Setup**
   ```bash
   git clone <repository-url>
   cd lotto-sphere
   clarinet check
   ```

2. **Run Tests**
   ```bash
   npm install
   npm test
   ```

3. **Deploy to Testnet**
   ```bash
   clarinet deploy --network testnet
   ```

4. **Deploy to Mainnet**
   ```bash
   clarinet deploy --network mainnet
   ```

## Usage Examples

### Entering a Lottery
```clarity
;; Enter current lottery round
(contract-call? .lotto-sphere enter-lottery)
```

### Checking Reputation
```clarity
;; Check user's reputation
(contract-call? .lotto-sphere get-user-reputation 'SP1ABCD...)
```

### Drawing Winner (Admin)
```clarity
;; Draw winner for current round
(contract-call? .lotto-sphere draw-winner)
```

## Security Considerations

### Best Practices Implemented
- **Input Sanitization**: All inputs validated before processing
- **Balance Checks**: Funds verified before transfers
- **Access Control**: Administrative functions restricted
- **Error Handling**: Comprehensive error management
- **State Management**: Consistent state updates

### Potential Risks
- **Randomness**: Uses block-based entropy (consider VRF for production)
- **MEV**: Winner selection could be influenced by block producers
- **Scalability**: Large participant counts may increase gas costs

### Recommendations
- **Audit**: Professional security audit before mainnet deployment
- **Testing**: Extensive testnet testing with multiple scenarios
- **Monitoring**: Real-time monitoring of contract interactions
- **Upgrades**: Consider proxy patterns for future upgrades

## Roadmap

### Upcoming Features
- **Multi-tier Lotteries**: Different entry amounts and prize pools
- **NFT Integration**: Reputation-based NFT rewards
- **Governance**: Community voting on parameters
- **Cross-chain**: Integration with other blockchains

### Enhancements
- **Advanced Randomness**: Integration with Stacks VRF
- **Dynamic Interest**: Market-based interest rate adjustments
- **Social Features**: Team entries and referral systems
- **Analytics**: Comprehensive statistics dashboard

## Contributing

We welcome contributions from the community! Please see our contributing guidelines and submit pull requests for review.

### Development Setup
```bash
git clone <repository-url>
cd lotto-sphere
npm install
clarinet check
npm test
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.
