# DevelopVote

DevelopVote is a decentralized voting system smart contract for community development project approval built on the Stacks blockchain using Clarity.

## Overview

DevelopVote enables communities to democratically propose, vote on, and approve development projects through a transparent, blockchain-based voting mechanism. The contract facilitates budget allocation and project governance through a simple yet robust voting system.

## Features

### Core Functionality
- **Voter Registration**: Open registration system allowing any address to register as a voter
- **Proposal Creation**: Community members can create development proposals with budget requests
- **Democratic Voting**: Registered voters can cast yes/no votes on active proposals
- **Automatic Finalization**: Proposals are automatically finalized after voting period expires
- **Transparent Results**: All voting data is publicly accessible on-chain

### Advanced Features
- **Time-based Voting**: Configurable voting periods (default: 24 hours)
- **Budget Tracking**: Each proposal includes budget request information
- **Vote Prevention**: Prevents double-voting and ensures one vote per voter per proposal
- **Status Management**: Comprehensive proposal status tracking (active, approved, rejected, expired)
- **Owner Controls**: Contract owner can adjust voting parameters

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Proposals
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  proposer: principal,
  created-at: uint,
  end-block: uint,
  status: (string-ascii 20), // "active", "approved", "rejected", "expired"
  yes-votes: uint,
  no-votes: uint,
  budget-requested: uint
}
```

#### Votes
```clarity
{
  vote: bool,     // true = yes, false = no
  voted-at: uint  // block height when vote was cast
}
```

#### Voter Registry
```clarity
{
  registered: bool,
  registration-block: uint
}
```

## Installation

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet)
- [Node.js](https://nodejs.org/) (v16+)
- [Stacks Wallet](https://wallet.hiro.so/) for deployment

### Setup
1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd DevelopVote
   ```

2. Navigate to the contract directory:
   ```bash
   cd DevelopVote_contract
   ```

3. Install dependencies:
   ```bash
   npm install
   ```

4. Run tests:
   ```bash
   npm test
   ```

## Usage Examples

### Basic Workflow

1. **Register as a Voter**
   ```clarity
   (contract-call? .DevelopVote register-voter)
   ```

2. **Create a Proposal**
   ```clarity
   (contract-call? .DevelopVote create-proposal 
     "Community Website" 
     "Build a new community website with modern design and features"
     u5000)  ;; 5000 STX budget request
   ```

3. **Vote on a Proposal**
   ```clarity
   ;; Vote YES on proposal ID 1
   (contract-call? .DevelopVote vote-on-proposal u1 true)
   
   ;; Vote NO on proposal ID 1
   (contract-call? .DevelopVote vote-on-proposal u1 false)
   ```

4. **Finalize a Proposal**
   ```clarity
   (contract-call? .DevelopVote finalize-proposal u1)
   ```

### Reading Contract State

- **Get Proposal Details**:
  ```clarity
  (contract-call? .DevelopVote get-proposal u1)
  ```

- **Check Voting Results**:
  ```clarity
  (contract-call? .DevelopVote get-proposal-results u1)
  ```

- **Verify Voter Registration**:
  ```clarity
  (contract-call? .DevelopVote is-registered-voter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
  ```

## Contract Functions Documentation

### Public Functions

#### `register-voter()`
Registers the transaction sender as an eligible voter.
- **Parameters**: None
- **Returns**: `(response bool uint)`
- **Access**: Public (anyone can call)

#### `create-proposal(title description budget-requested)`
Creates a new development proposal.
- **Parameters**:
  - `title`: (string-ascii 100) - Proposal title
  - `description`: (string-ascii 500) - Detailed description
  - `budget-requested`: uint - Requested budget amount
- **Returns**: `(response uint uint)` - Returns proposal ID on success
- **Access**: Public (anyone can call)

#### `vote-on-proposal(proposal-id vote)`
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal to vote on
  - `vote`: bool - true for YES, false for NO
- **Returns**: `(response bool uint)`
- **Access**: Registered voters only
- **Restrictions**: One vote per voter per proposal

#### `finalize-proposal(proposal-id)`
Finalizes a proposal after voting period expires.
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal to finalize
- **Returns**: `(response (string-ascii 20) uint)` - Returns final status
- **Access**: Public (anyone can call after voting period)

#### `set-voting-period(blocks)`
Updates the voting period duration (owner only).
- **Parameters**:
  - `blocks`: uint - New voting period in blocks
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

### Read-Only Functions

#### `get-proposal(proposal-id)`
Retrieves complete proposal information.

#### `get-vote(proposal-id voter)`
Gets voting record for specific voter and proposal.

#### `is-registered-voter(voter)`
Checks if an address is registered to vote.

#### `get-proposal-counter()`
Returns the total number of proposals created.

#### `get-voting-period()`
Returns current voting period in blocks.

#### `get-proposal-results(proposal-id)`
Returns summarized voting results for a proposal.

#### `is-proposal-active(proposal-id)`
Checks if a proposal is currently accepting votes.

## Deployment Guide

### Local Development (Clarinet)

1. **Start Clarinet Console**:
   ```bash
   clarinet console
   ```

2. **Deploy Contract**:
   ```clarity
   ::deploy_contracts
   ```

3. **Interact with Contract**:
   ```clarity
   (contract-call? .DevelopVote register-voter)
   ```

### Testnet Deployment

1. **Configure Testnet Settings**:
   Edit `settings/Testnet.toml` with your testnet configuration.

2. **Deploy to Testnet**:
   ```bash
   clarinet deployments apply -p testnet
   ```

### Mainnet Deployment

1. **Configure Mainnet Settings**:
   Edit `settings/Mainnet.toml` with your mainnet configuration.

2. **Deploy to Mainnet**:
   ```bash
   clarinet deployments apply -p mainnet
   ```

## Security Notes

### Security Features
- **Input Validation**: All inputs are validated for length and format
- **Access Control**: Owner-only functions for critical parameters
- **Double-Vote Prevention**: Prevents voters from voting multiple times
- **Time-bound Voting**: Automatic expiration of voting periods
- **State Consistency**: Atomic operations ensure consistent state updates

### Security Considerations
- **Voter Registration**: Open registration allows any address to vote - consider implementing access controls for sensitive governance decisions
- **Proposal Creation**: Anyone can create proposals - consider adding spam prevention mechanisms
- **Budget Enforcement**: Contract tracks budget requests but doesn't enforce actual fund transfers
- **Finalization**: Anyone can finalize expired proposals - this is by design for decentralization

### Recommended Security Practices
1. **Test Thoroughly**: Run comprehensive tests before mainnet deployment
2. **Code Review**: Have multiple developers review the contract code
3. **Gradual Rollout**: Start with small, low-stakes proposals
4. **Monitor Activity**: Keep track of proposal creation and voting patterns
5. **Regular Audits**: Consider periodic security audits for high-value governance

### Error Codes
- `u400`: Invalid proposal duration
- `u401`: Not authorized
- `u404`: Proposal not found
- `u409`: Already voted
- `u410`: Proposal expired
- `u411`: Proposal not active

## Development

### Running Tests
```bash
cd DevelopVote_contract
npm test                    # Run all tests
npm run test:report         # Run tests with coverage
npm run test:watch          # Watch mode for development
```

### Project Structure
```
DevelopVote/
├── DevelopVote_contract/
│   ├── contracts/
│   │   └── DevelopVote.clar       # Main contract
│   ├── tests/
│   │   └── DevelopVote.test.ts    # Test suite
│   ├── settings/
│   │   ├── Devnet.toml           # Local development config
│   │   ├── Testnet.toml          # Testnet config
│   │   └── Mainnet.toml          # Mainnet config
│   ├── Clarinet.toml             # Clarinet configuration
│   ├── package.json              # Node.js dependencies
│   └── tsconfig.json             # TypeScript configuration
└── README.md                     # This file
```

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Make your changes and add tests
4. Run the test suite: `npm test`
5. Commit your changes: `git commit -am 'Add new feature'`
6. Push to the branch: `git push origin feature/new-feature`
7. Submit a pull request

## License

ISC

## Contact

For questions, issues, or contributions, please open an issue on the repository.

---

Built with ❤️ on Stacks blockchain using Clarity smart contracts.