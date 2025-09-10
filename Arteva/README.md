# Arteva - Decentralized Creative Community Curation Protocol

A blockchain-based smart contract protocol for managing art curation and community-driven decisions through creative staking mechanisms on the Stacks blockchain.

## Overview

Arteva is a decentralized autonomous organization (DAO) that enables artists to propose exhibitions, stake creativity tokens, and participate in community curation through a merit-based voting system. The protocol incentivizes quality artistic contributions while maintaining democratic governance through weighted voting based on creative influence.

## Key Features

- **Creative Staking**: Artists stake STX tokens as "creativity tokens" to participate in the community
- **Merit-Based Governance**: Voting power is calculated based on both staked tokens and artistic merit scores
- **Exhibition Proposals**: Artists can propose art exhibitions with detailed visions and mediums
- **Community Curation**: Democratic voting system for approving or rejecting exhibitions
- **Dynamic Rewards**: Time-based rewards for active community participation
- **Flexible Governance**: Adjustable consensus thresholds for community decisions

## Architecture

### Core Components

1. **Artist Registry**: Manages community artists and their creativity token stakes
2. **Exhibition System**: Handles art exhibition proposals and lifecycle management
3. **Critique System**: Community voting mechanism with weighted influence
4. **Merit Tracking**: Dynamic scoring system for artistic contributions
5. **Reward Distribution**: Automated rewards based on participation and merit

### Data Structures

#### Community Artists
```clarity
{
    creativity-tokens: uint,    // Staked STX amount
    artistic-merit: uint,       // Merit score (1-100)
    last-creation-block: uint,  // Last activity timestamp
    is-active: bool            // Active participation status
}
```

#### Art Exhibitions
```clarity
{
    lead-artist: principal,           // Exhibition proposer
    exhibition-title: string-ascii,  // Exhibition name
    artistic-vision: string-utf8,    // Detailed description
    appreciation-votes: uint,         // Positive votes (weighted)
    criticism-votes: uint,           // Negative votes (weighted)
    closing-block: uint,             // Exhibition deadline
    curated: bool,                   // Finalization status
    art-medium: string-ascii         // Artistic medium
}
```

## Getting Started

### Prerequisites

- Stacks wallet with STX tokens
- Access to Stacks blockchain testnet/mainnet
- Clarity smart contract deployment tools

### Installation

1. Clone the repository
2. Deploy the smart contract to Stacks blockchain
3. Initialize with desired gallery curator address

### Initial Setup

The contract automatically initializes the deployer as the gallery curator with maximum artistic merit (100 points).

## Usage Guide

### For Artists

#### 1. Join the Community
```clarity
(invest-creativity-tokens u1000)
```
- Stake STX tokens to become a community artist
- Minimum stake required for exhibition proposals: 600 tokens
- Automatically sets artistic merit to 50 for new artists

#### 2. Propose an Exhibition
```clarity
(propose-art-exhibition 
    "Digital Renaissance" 
    "Exploring the intersection of classical art and modern technology..." 
    "Digital Art" 
    u1000)  ;; Duration in blocks
```

#### 3. Participate in Community Curation
```clarity
(submit-community-critique u1 true)  ;; Exhibition ID 1, appreciate = true
```
- Vote on other artists' exhibitions
- Earn merit points for participation
- Voting power based on creative influence (tokens × merit)

#### 4. Claim Rewards
```clarity
(claim-creative-rewards)
```
- Earn passive rewards based on staked tokens and merit
- Rewards calculated using: `(tokens × merit × time) / 18000`

### For Curators

#### Adjust Community Standards
```clarity
(adjust-consensus-threshold u80)  ;; Set to 80% approval needed
```

### Exhibition Lifecycle

1. **Proposal Phase**: Artist proposes exhibition with vision and duration
2. **Community Review**: Other artists vote with weighted influence
3. **Finalization**: After deadline, exhibition is finalized based on votes
4. **Merit Updates**: Successful exhibitions boost artist merit scores

## Economic Model

### Staking Mechanism
- Artists stake STX tokens to participate
- Higher stakes increase voting power and potential rewards
- Tokens can be divested at any time

### Merit System
- Base merit: 50 points for new artists
- Maximum merit: 100 points
- Merit increases through:
  - Community participation (+6 points per critique)
  - Successful exhibitions (+15 points if approved)

### Creative Influence Formula
```
Creative Influence = Creativity Tokens × Artistic Merit
```

### Reward Calculation
```
Reward = (Creativity Tokens × Merit × Blocks Since Last Activity) / 18000
```

## Governance

### Consensus Mechanism
- Default threshold: 70% community approval
- Adjustable by gallery curator
- Weighted voting based on creative influence

### Decision Process
1. Exhibition proposal by qualified artist (600+ tokens)
2. Community critique period (set duration)
3. Weighted vote calculation
4. Automatic finalization after deadline
5. Merit adjustments based on outcome

## API Reference

### Read-Only Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `get-artist-profile` | Retrieve artist information | `artist: principal` |
| `get-art-exhibition` | Get exhibition details | `exhibition-id: uint` |
| `get-community-critique` | View specific critique | `exhibition-id: uint, critic: principal` |
| `get-artistic-merit` | Get merit score data | `artist: principal` |
| `calculate-creative-influence` | Compute voting power | `artist: principal` |
| `is-exhibition-open` | Check if voting is active | `exhibition-id: uint` |

### Public Functions

| Function | Description | Access | Parameters |
|----------|-------------|---------|------------|
| `invest-creativity-tokens` | Stake STX tokens | Any user | `tokens: uint` |
| `divest-creativity-tokens` | Unstake tokens | Token owner | `tokens: uint` |
| `propose-art-exhibition` | Submit exhibition | Active artists | `title, vision, medium, duration` |
| `submit-community-critique` | Vote on exhibition | Active artists | `exhibition-id: uint, appreciate: bool` |
| `finalize-exhibition-curation` | Close voting period | Any user | `exhibition-id: uint` |
| `claim-creative-rewards` | Collect earned rewards | Active artists | None |
| `adjust-consensus-threshold` | Modify voting threshold | Curator only | `new-threshold: uint` |

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u400 | `err-curator-only` | Function restricted to curator |
| u401 | `err-artist-not-registered` | User not registered as artist |
| u402 | `err-insufficient-creativity-tokens` | Not enough staked tokens |
| u403 | `err-artist-already-exists` | Duplicate registration attempt |
| u404 | `err-invalid-token-count` | Invalid token amount |
| u405 | `err-exhibition-closed` | Voting period ended |
| u406 | `err-critique-already-given` | Duplicate vote attempt |
| u407 | `err-not-active-artist` | Artist not active in community |

## Security Considerations

### Access Controls
- Curator-only functions protected by address validation
- Artist registration required for participation
- Voting restricted to active community members

### Economic Security
- Minimum staking requirements prevent spam
- Merit-based weighting prevents sybil attacks
- Time-locked rewards prevent gaming

### Data Integrity
- Immutable exhibition records after finalization
- Atomic token transfers with error handling
- Duplicate vote prevention

## Development

### Testing
- Deploy to Stacks testnet for testing
- Use Clarinet for local development and testing
- Test all error conditions and edge cases

### Deployment
- Verify contract code before mainnet deployment
- Set appropriate initial parameters
- Monitor gas costs and optimize if needed

## Roadmap

- [ ] NFT integration for exhibition artifacts
- [ ] Multi-signature curator governance
- [ ] Cross-chain bridge support
- [ ] Advanced analytics dashboard
- [ ] Mobile application interface

## Contributing

1. Fork the repository
2. Create feature branch
3. Write comprehensive tests
4. Submit pull request with detailed description