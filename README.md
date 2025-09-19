# CarbonCapture Smart Contract

CarbonCapture is a synthetic assets smart contract that provides direct air capture and carbon removal technology exposure on the Stacks blockchain. This contract allows users to mint, trade, and redeem synthetic carbon capture assets backed by carbon removal credits.

## Features

- **SIP-010 Compliant Token**: Fully implements the SIP-010 fungible token standard
- **Carbon Project Management**: Create and manage verified carbon capture projects
- **Carbon Offset Purchasing**: Purchase carbon offsets using CCT tokens
- **Token Burning for Offsets**: Tokens are burned when purchasing carbon offsets to ensure permanence
- **Project Verification**: Built-in verification status tracking for carbon projects
- **User Offset Tracking**: Comprehensive tracking of individual user carbon offset history
- **Dynamic Pricing**: Configurable carbon credit pricing mechanism
- **Administrative Controls**: Owner-only functions for project creation and system management

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010
- **Token Name**: Carbon Capture Token
- **Token Symbol**: CCT
- **Decimals**: 6
- **Clarity Version**: 2
- **Epoch**: 2.5

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (for testing and development tools)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CarbonCapture
```

2. Navigate to the contract directory:
```bash
cd CarbonCapture_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Deploy Contract

```bash
clarinet deploy --testnet
```

### Mint Tokens (Owner Only)

```clarity
(contract-call? .CarbonCapture mint u1000000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Create Carbon Project (Owner Only)

```clarity
(contract-call? .CarbonCapture create-carbon-project
  "Amazon Rainforest DAC"
  "Brazil"
  u500000)
```

### Purchase Carbon Offset

```clarity
(contract-call? .CarbonCapture purchase-carbon-offset u1 u100)
```

### Transfer Tokens

```clarity
(contract-call? .CarbonCapture transfer
  u1000
  tx-sender
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  none)
```

## Contract Functions Documentation

### SIP-010 Standard Functions

#### `transfer`
**Purpose**: Transfer tokens between accounts
**Parameters**:
- `amount` (uint): Amount to transfer
- `from` (principal): Sender address
- `to` (principal): Recipient address
- `memo` (optional buff): Optional memo

#### `get-balance`
**Purpose**: Get token balance for an account
**Parameters**:
- `who` (principal): Account to check
**Returns**: Balance amount

#### `get-total-supply`
**Purpose**: Get total token supply
**Returns**: Total supply amount

### Carbon Management Functions

#### `mint` (Owner Only)
**Purpose**: Mint new tokens
**Parameters**:
- `amount` (uint): Amount to mint
- `recipient` (principal): Recipient address

#### `burn`
**Purpose**: Burn tokens from sender's balance
**Parameters**:
- `amount` (uint): Amount to burn

#### `create-carbon-project` (Owner Only)
**Purpose**: Create a new verified carbon capture project
**Parameters**:
- `project-name` (string-ascii 64): Name of the project
- `location` (string-ascii 64): Project location
- `carbon-credits` (uint): Available carbon credits

#### `purchase-carbon-offset`
**Purpose**: Purchase carbon offsets using tokens
**Parameters**:
- `project-id` (uint): ID of the carbon project
- `carbon-amount` (uint): Amount of carbon to offset

### Administrative Functions

#### `set-carbon-price` (Owner Only)
**Purpose**: Set the price per carbon credit
**Parameters**:
- `new-price` (uint): New price in microSTX

#### `set-contract-status` (Owner Only)
**Purpose**: Enable or disable contract functionality
**Parameters**:
- `active` (bool): Contract active status

### Read-Only Functions

#### `get-carbon-project`
**Purpose**: Get details of a carbon project
**Parameters**:
- `project-id` (uint): Project ID
**Returns**: Project details or none

#### `get-user-carbon-offsets`
**Purpose**: Get user's carbon offset history
**Parameters**:
- `user` (principal): User address
**Returns**: Offset history or none

#### `get-carbon-price`
**Purpose**: Get current carbon price
**Returns**: Current price per token

#### `calculate-offset-cost`
**Purpose**: Calculate cost for carbon offset
**Parameters**:
- `carbon-tons` (uint): Tons of carbon to offset
**Returns**: Total cost

#### `can-afford-offset`
**Purpose**: Check if user can afford carbon offset
**Parameters**:
- `user` (principal): User address
- `carbon-amount` (uint): Carbon amount
**Returns**: Boolean indicating affordability

## Error Codes

- `u100`: ERR_OWNER_ONLY - Function restricted to contract owner
- `u101`: ERR_NOT_TOKEN_OWNER - Caller is not token owner
- `u102`: ERR_INSUFFICIENT_BALANCE - Insufficient token balance
- `u103`: ERR_INVALID_AMOUNT - Invalid amount specified
- `u104`: ERR_CARBON_PROJECT_NOT_FOUND - Carbon project not found
- `u105`: ERR_INVALID_PROJECT_ID - Invalid project ID
- `u106`: ERR_PROJECT_NOT_ACTIVE - Project is not active
- `u107`: ERR_INSUFFICIENT_CARBON_CREDITS - Insufficient carbon credits

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Verify contract deployment
2. Create initial carbon projects using `create-carbon-project`
3. Set appropriate carbon pricing using `set-carbon-price`
4. Mint initial token supply if needed

## Security Notes

### Access Controls
- Critical functions are restricted to contract owner only
- Token transfers require proper authorization
- Project creation is centralized for quality control

### Token Economics
- Tokens are burned when purchasing offsets to ensure scarcity
- No inflation mechanism beyond owner minting
- Carbon credits are retired permanently when purchased

### Verification
- All carbon projects require verification status
- Projects can be deactivated if needed
- Comprehensive audit trail for all transactions

### Best Practices
- Always verify project authenticity before creation
- Monitor total supply and burned amounts
- Regularly audit carbon credit retirement
- Implement multi-signature for owner functions in production

### Known Limitations
- Contract owner has significant control over the system
- Carbon project verification is handled off-chain
- Limited to 10 projects in current implementation (can be extended)

## Development

### Testing
```bash
clarinet test
```

### Local Development
```bash
clarinet console
```

### Code Coverage
```bash
clarinet test --coverage
```

## License

This project is licensed under the terms specified in the project repository.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For support and questions, please open an issue in the project repository.