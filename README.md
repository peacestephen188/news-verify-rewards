
A blockchain-based platform that combats misinformation by rewarding users for accurate news verification. This system incentivizes truth-telling and fact-checking through a token-based reward mechanism.

## Overview

The News Verify Rewards platform enables journalists, fact-checkers, and community members to submit news articles, verify their authenticity, and earn tokens for accurate reporting. The system maintains reputation scores, distributes rewards based on verification accuracy, and penalizes false information submissions.

## Core Features

### News Submission & Tracking
- Submit news articles with title, content, source URL, and category
- Track submission status (pending, verified, disputed, debunked)
- Maintain submission history with timestamps and metadata
- Category-based organization for better content management

### Verification System
- Multi-verifier consensus mechanism
- Evidence-based verification with supporting URLs
- Weighted voting system based on verifier reputation
- Automatic status updates when consensus is reached

### Token Rewards
- Dynamic reward calculation based on verification accuracy
- Bonus multipliers for high-reputation verifiers
- Penalty system for submitting false information
- Accumulated rewards tracking per user

### Reputation Management
- Score-based reputation system (0-1000 points)
- Reputation increases with accurate verifications
- Reputation decreases with incorrect submissions or bad verifications
- Minimum reputation threshold for verification privileges

### Statistics & Analytics
- Total submissions and verifications tracked
- Total rewards distributed monitoring
- Individual user performance metrics
- Platform-wide accuracy statistics

## Smart Contract Functions

### Submission Functions
- `submit-news`: Submit new article for verification
- `update-news-status`: Change article status after verification consensus
- `dispute-news`: Challenge existing verification results

### Verification Functions
- `verify-news`: Submit verification with evidence and verdict
- `calculate-verification-consensus`: Determine final verdict based on multiple verifications
- `claim-verification-reward`: Withdraw earned tokens after successful verification

### Reward Functions
- `distribute-rewards`: Allocate tokens to accurate verifiers
- `apply-penalty`: Deduct tokens for false submissions
- `calculate-reward-amount`: Compute reward based on reputation and accuracy

### Query Functions
- `get-news-details`: Retrieve article information
- `get-user-reputation`: Check reputation score
- `get-verification-count`: Count verifications for specific article
- `get-user-statistics`: View individual performance data

## Token Economics

- Base reward per accurate verification: 100 tokens
- Reputation multiplier: Up to 2x for high-reputation users
- Penalty for false submissions: 50 tokens
- Minimum reputation for verification: 10 points
- Maximum reputation cap: 1000 points

## Usage Flow

1. **Article Submission**: User submits news article with required metadata
2. **Community Verification**: Multiple verifiers review and submit verdicts with evidence
3. **Consensus Building**: System calculates consensus based on verifier reputation and votes
4. **Status Update**: Article status changes to verified/debunked based on consensus
5. **Reward Distribution**: Accurate verifiers receive tokens proportional to their reputation
6. **Reputation Update**: All participants' reputation scores are adjusted

## Security Features

- Only submission owner or contract owner can update status
- Minimum reputation required for verification privileges
- No self-verification allowed
- Duplicate verification prevention
- Balance validation before penalties

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
```

### Testing

```bash
clarinet test
```

## Contract Architecture

The contract maintains several data maps:
- `news-submissions`: Article storage
- `verifications`: Verification records
- `user-reputation`: Reputation scores
- `user-rewards`: Token balances
- `submission-stats`: Platform statistics

## Future Enhancements

- Source credibility scoring
- Time-decay for old verifications
- Appeal mechanisms for disputed articles
- Integration with external fact-checking APIs
- Reputation-based governance features

## License

MIT License
