# GenPulse

A decentralized youth behavior tracking protocol on the Stacks blockchain that mints synthetic tokens tied to Gen Z consumption patterns, digital preferences, and emerging market trends.

## Overview

GenPulse is a Clarity smart contract that rewards users with fungible tokens for tracking and engaging with youth consumption patterns and market trends. The protocol creates a gamified ecosystem where users earn tokens by recording their digital activities, creating trends, and engaging with emerging market patterns.

## Features

- **Behavior Tracking**: Record and monetize user consumption patterns including digital spending, social activity, and content creation
- **Synthetic Token Rewards**: Automatic minting of GenPulse tokens based on user activity and engagement levels
- **Trend Creation & Engagement**: Users can create market trends and earn tokens by engaging with trending topics
- **Reputation System**: Track user credibility and influence through a reputation scoring mechanism
- **User Profiles**: Comprehensive behavior profiles tracking interactions, preferences, and activity history
- **Token Transfer**: SIP-010 compatible fungible token with transfer capabilities
- **Access Control**: Owner-managed protocol with pause functionality and reputation management
- **Activity-Based Tokenomics**: Dynamic token minting based on engagement scores and consumption patterns

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: SIP-010 Fungible Token
- **Token Name**: genpulse-token

### Contract Architecture

#### Data Structures

**User Behavior Profile**
```clarity
{
  total-interactions: uint,
  preference-score: uint,
  last-activity: uint,
  reputation: uint
}
```

**Market Trends**
```clarity
{
  trend-name: string-ascii 50,
  category: string-ascii 30,
  engagement-score: uint,
  creator: principal,
  timestamp: uint,
  active: bool
}
```

**Consumption Patterns**
```clarity
{
  digital-spending: uint,
  social-activity: uint,
  content-creation: uint,
  timestamp: uint
}
```

**User-Trend Engagement**
```clarity
{
  engagement-level: uint,
  tokens-earned: uint,
  last-interaction: uint
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-insufficient-balance | Insufficient token balance |
| u104 | err-invalid-amount | Invalid amount provided |
| u105 | err-unauthorized | Unauthorized action |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for development tools)
- [Stacks CLI](https://docs.stacks.co/docs/cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GenPulse
```

2. Navigate to the contract directory:
```bash
cd GenPulse_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initialize User Profile

Before interacting with the protocol, users must initialize their profile:

```clarity
(contract-call? .GenPulse initialize-profile)
```

### Record Consumption Patterns

Record digital activities and earn tokens based on activity score:

```clarity
;; Record consumption: digital-spending, social-activity, content-creation
(contract-call? .GenPulse record-consumption u50 u30 u20)
;; Returns: (ok u10) - tokens minted = (50 + 30 + 20) / 10
```

Token Calculation:
- Activity Score = digital-spending + social-activity + content-creation
- Tokens Minted = Activity Score / 10

### Create Market Trends

Users can create new trends to track emerging patterns:

```clarity
(contract-call? .GenPulse create-trend "Sustainable Fashion" "Lifestyle")
;; Returns: (ok u1) - trend ID
```

### Engage with Trends

Interact with existing trends to earn tokens:

```clarity
(contract-call? .GenPulse engage-with-trend u1 u25)
;; Returns: (ok u5) - tokens minted = 25 / 5
```

Token Calculation:
- Tokens Minted = Engagement Level / 5

### Transfer Tokens

Transfer GenPulse tokens to other users:

```clarity
(contract-call? .GenPulse transfer u100 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Query User Balance

Check token balance for any account:

```clarity
(contract-call? .GenPulse get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Query User Profile

Retrieve comprehensive user behavior data:

```clarity
(contract-call? .GenPulse get-user-profile tx-sender)
```

### Calculate Influence Score

Determine user influence based on activity and reputation:

```clarity
(contract-call? .GenPulse calculate-influence-score tx-sender)
;; Returns: (preference-score * reputation)
```

## Contract Functions Documentation

### Public Functions

#### User Management

**initialize-profile**
```clarity
(define-public (initialize-profile))
```
- Creates a new user profile with default values
- Returns: `(ok true)` on success
- Error: `err-already-exists` if profile already exists

**record-consumption**
```clarity
(define-public (record-consumption (digital-spending uint) (social-activity uint) (content-creation uint)))
```
- Records user consumption patterns and mints tokens
- Parameters:
  - `digital-spending`: Digital spending activity score
  - `social-activity`: Social platform activity score
  - `content-creation`: Content creation activity score
- Returns: `(ok tokens-minted)` - number of tokens minted
- Errors: `err-unauthorized` (if paused), `err-invalid-amount` (if score is 0)

#### Trend Management

**create-trend**
```clarity
(define-public (create-trend (trend-name (string-ascii 50)) (category (string-ascii 30))))
```
- Creates a new market trend
- Parameters:
  - `trend-name`: Name of the trend (max 50 characters)
  - `category`: Category classification (max 30 characters)
- Returns: `(ok trend-id)` - unique trend identifier
- Error: `err-unauthorized` if protocol is paused

**engage-with-trend**
```clarity
(define-public (engage-with-trend (trend-id uint) (engagement-level uint)))
```
- Records engagement with a trend and mints tokens
- Parameters:
  - `trend-id`: ID of the trend to engage with
  - `engagement-level`: Level of engagement (higher = more tokens)
- Returns: `(ok tokens-minted)` - number of tokens earned
- Errors: `err-not-found`, `err-invalid-amount`, `err-unauthorized`

**deactivate-trend**
```clarity
(define-public (deactivate-trend (trend-id uint)))
```
- Deactivates a trend (owner or creator only)
- Returns: `(ok true)` on success
- Errors: `err-not-found`, `err-unauthorized`

#### Token Operations

**transfer**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal)))
```
- Transfers tokens between accounts
- Parameters:
  - `amount`: Number of tokens to transfer
  - `sender`: Sender's principal (must be tx-sender)
  - `recipient`: Recipient's principal
- Returns: `(ok true)` on success
- Errors: `err-unauthorized`, `err-invalid-amount`

#### Admin Functions

**update-reputation**
```clarity
(define-public (update-reputation (user principal) (new-reputation uint)))
```
- Updates user reputation score (owner only)
- Returns: `(ok true)` on success
- Errors: `err-owner-only`, `err-not-found`

**toggle-pause**
```clarity
(define-public (toggle-pause))
```
- Pauses or unpauses the protocol (owner only)
- Returns: `(ok paused-state)` - new pause state
- Error: `err-owner-only`

### Read-Only Functions

**get-balance**
```clarity
(define-read-only (get-balance (account principal)))
```
- Returns token balance for an account

**get-total-supply**
```clarity
(define-read-only (get-total-supply))
```
- Returns total supply of GenPulse tokens

**get-user-profile**
```clarity
(define-read-only (get-user-profile (user principal)))
```
- Returns complete user behavior profile

**get-consumption-pattern**
```clarity
(define-read-only (get-consumption-pattern (user principal)))
```
- Returns user's consumption pattern data

**get-trend**
```clarity
(define-read-only (get-trend (trend-id uint)))
```
- Returns trend details by ID

**get-user-trend-engagement**
```clarity
(define-read-only (get-user-trend-engagement (user principal) (trend-id uint)))
```
- Returns user's engagement data for a specific trend

**get-trend-counter**
```clarity
(define-read-only (get-trend-counter))
```
- Returns the current trend counter (total trends created)

**is-paused**
```clarity
(define-read-only (is-paused))
```
- Returns protocol pause state

**get-contract-owner**
```clarity
(define-read-only (get-contract-owner))
```
- Returns the contract owner principal

**calculate-influence-score**
```clarity
(define-read-only (calculate-influence-score (user principal)))
```
- Calculates user influence based on preference score and reputation

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract in console:
```clarity
::deploy
```

3. Test contract functions:
```clarity
(contract-call? .GenPulse initialize-profile)
(contract-call? .GenPulse record-consumption u100 u50 u30)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Generate a testnet account:
```bash
stx make_keychain -t
```

3. Fund your testnet account from the [Stacks Testnet Faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure your deployment account has sufficient STX for deployment fees

3. Review and audit the contract thoroughly

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

5. Verify contract deployment:
```bash
stx balance <contract-address>
```

## Security Notes

### Access Control
- The contract owner has privileged access to admin functions (update-reputation, toggle-pause)
- Trend creators can deactivate their own trends
- Users can only transfer tokens they own (sender must be tx-sender)

### Token Minting
- Tokens are minted algorithmically based on activity scores
- No maximum supply cap - tokens are created through user engagement
- Activity scores are not validated against external oracles

### Protocol Safety
- Protocol can be paused by owner to prevent operations during emergencies
- User reputation affects influence calculations but not token minting
- No built-in token burning mechanism

### Known Considerations
- Activity scores are self-reported and not verified against external data sources
- Token minting is deterministic based on input parameters
- No rate limiting on consumption recording or trend engagement
- Reputation management is centralized to contract owner
- No mechanism to prevent spam trend creation

### Best Practices
1. Initialize your profile before participating in the protocol
2. Verify trend authenticity before engaging
3. Monitor your token balance and engagement history
4. Be aware that protocol can be paused by owner
5. Understand that reputation scores can be modified by owner

### Audit Status
This contract has not been formally audited. Use at your own risk. Consider a professional security audit before mainnet deployment with significant value.

## Development

### Project Structure
```
GenPulse/
├── README.md
└── GenPulse_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── tsconfig.json
    ├── contracts/
    │   └── GenPulse.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    └── .vscode/
        ├── settings.json
        └── tasks.json
```

### Testing

Run contract tests:
```bash
clarinet test
```

Run static analysis:
```bash
clarinet check
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly with Clarinet
5. Submit a pull request

## License

Please refer to the LICENSE file for licensing information.

## Support

For questions, issues, or contributions, please open an issue in the repository.

## Disclaimer

This smart contract handles token minting and transfers. Users should understand the risks associated with blockchain-based applications. The contract owner has significant control over protocol operations. Always verify contract state before interacting with the protocol.
