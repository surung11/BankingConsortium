# BankingConsortium

A multi-signature wallet smart contract for consortium banking that requires multiple bank partner approvals for large transactions on the Stacks blockchain.

## Overview

BankingConsortium is a Clarity smart contract designed for institutional banking consortiums that need secure, multi-party approval mechanisms for managing shared funds. The contract implements a robust multi-signature wallet system where multiple authorized bank partners must approve transactions before they can be executed, ensuring accountability and security for consortium operations.

## Features

### Multi-Signature Approval System
- Configurable approval threshold (default: 3 approvals required)
- Multiple bank partners must approve transactions before execution
- Prevention of double-approval from the same partner
- Automatic transaction execution once approval threshold is met

### Bank Partner Management
- Contract owner can add and remove bank partners
- Real-time tracking of total partner count
- Partner status verification and authorization checks
- Dynamic approval threshold adjustment based on partner count

### Transaction Lifecycle Management
- Propose transactions with recipient, amount, description, and expiration
- Complete transaction state tracking (pending, approved, executed)
- Time-based expiration mechanism to prevent stale transactions
- Prevention of transaction re-execution
- Detailed transaction metadata and audit trail

### Security Features
- Role-based access control (owner vs. bank partners)
- Balance verification before transaction execution
- Transaction expiration to prevent old approvals from being executed
- Duplicate approval prevention
- Comprehensive error handling with specific error codes

### Fund Management
- STX deposit functionality for consortium wallet
- Real-time balance tracking
- Secure fund transfers using Stacks native functions

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

## Prerequisites

Before you begin, ensure you have the following installed:

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v18.0.0 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd BankingConsortium
```

2. Navigate to the contract directory:
```bash
cd BankingConsortium_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

## Usage Examples

### Adding Bank Partners

Only the contract owner can add bank partners:

```clarity
;; Add a new bank partner
(contract-call? .BankingConsortium add-bank-partner 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Setting Approval Threshold

Configure the number of approvals required:

```clarity
;; Set approval threshold to 3
(contract-call? .BankingConsortium set-approval-threshold u3)
```

### Depositing Funds

Any user can deposit STX to the consortium wallet:

```clarity
;; Deposit 1000 microSTX
(contract-call? .BankingConsortium deposit u1000)
```

### Proposing a Transaction

Bank partners can propose transactions:

```clarity
;; Propose a transaction
;; Parameters: recipient, amount, description, expiry-blocks
(contract-call? .BankingConsortium propose-transaction
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1000
  "Payment for services"
  u144)  ;; Expires in 144 blocks (~24 hours)
```

### Approving a Transaction

Bank partners approve pending transactions:

```clarity
;; Approve transaction with ID 1
(contract-call? .BankingConsortium approve-transaction u1)
```

### Executing a Transaction

Once the approval threshold is met, any bank partner can execute:

```clarity
;; Execute transaction with ID 1
(contract-call? .BankingConsortium execute-transaction u1)
```

### Querying Transaction Details

Read transaction information:

```clarity
;; Get transaction details
(contract-call? .BankingConsortium get-transaction u1)

;; Check approval status
(contract-call? .BankingConsortium get-approval-status u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get wallet balance
(contract-call? .BankingConsortium get-balance)
```

## Contract Functions Documentation

### Public Functions

#### Partner Management (Owner Only)

**add-bank-partner**
```clarity
(define-public (add-bank-partner (partner principal))
```
Adds a new bank partner to the consortium.
- **Access**: Contract owner only
- **Parameters**: `partner` - Principal address to add
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-already-partner`

**remove-bank-partner**
```clarity
(define-public (remove-bank-partner (partner principal))
```
Removes a bank partner from the consortium.
- **Access**: Contract owner only
- **Parameters**: `partner` - Principal address to remove
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-not-bank-partner`

**set-approval-threshold**
```clarity
(define-public (set-approval-threshold (new-threshold uint))
```
Updates the number of approvals required for transaction execution.
- **Access**: Contract owner only
- **Parameters**: `new-threshold` - New approval threshold (must be > 0 and <= partner count)
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-invalid-threshold`

#### Transaction Operations (Bank Partners Only)

**propose-transaction**
```clarity
(define-public (propose-transaction
  (recipient principal)
  (amount uint)
  (description (string-ascii 256))
  (expiry-blocks uint))
```
Creates a new transaction proposal.
- **Access**: Bank partners only
- **Parameters**:
  - `recipient` - Destination address
  - `amount` - Amount in microSTX
  - `description` - Transaction description (max 256 characters)
  - `expiry-blocks` - Number of blocks until expiration
- **Returns**: `(ok tx-id)` - The new transaction ID
- **Errors**: `err-not-bank-partner`, `err-invalid-amount`

**approve-transaction**
```clarity
(define-public (approve-transaction (tx-id uint))
```
Approves a pending transaction.
- **Access**: Bank partners only
- **Parameters**: `tx-id` - Transaction ID to approve
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-bank-partner`, `err-transaction-not-found`, `err-already-approved`, `err-transaction-executed`, `err-transaction-expired`

**execute-transaction**
```clarity
(define-public (execute-transaction (tx-id uint))
```
Executes a transaction that has met the approval threshold.
- **Access**: Bank partners only
- **Parameters**: `tx-id` - Transaction ID to execute
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-bank-partner`, `err-transaction-not-found`, `err-transaction-executed`, `err-transaction-expired`, `err-insufficient-approvals`, `err-insufficient-balance`, `err-transfer-failed`

**deposit**
```clarity
(define-public (deposit (amount uint))
```
Deposits STX to the consortium wallet.
- **Access**: Any user
- **Parameters**: `amount` - Amount in microSTX
- **Returns**: `(ok true)` on success
- **Errors**: `err-invalid-amount`

### Read-Only Functions

**get-transaction**
```clarity
(define-read-only (get-transaction (tx-id uint))
```
Retrieves transaction details.
- **Parameters**: `tx-id` - Transaction ID
- **Returns**: Transaction object or `none`

**get-bank-partner-status**
```clarity
(define-read-only (get-bank-partner-status (account principal))
```
Checks if an address is a registered bank partner.
- **Parameters**: `account` - Principal to check
- **Returns**: `true` or `false`

**get-approval-threshold**
```clarity
(define-read-only (get-approval-threshold)
```
Returns the current approval threshold.
- **Returns**: `(ok uint)` - Current threshold

**get-partner-count**
```clarity
(define-read-only (get-partner-count)
```
Returns the total number of bank partners.
- **Returns**: `(ok uint)` - Partner count

**get-transaction-count**
```clarity
(define-read-only (get-transaction-count)
```
Returns the total number of transactions created.
- **Returns**: `(ok uint)` - Transaction count

**get-balance**
```clarity
(define-read-only (get-balance)
```
Returns the consortium wallet's STX balance.
- **Returns**: `(ok uint)` - Balance in microSTX

**get-approval-status**
```clarity
(define-read-only (get-approval-status (tx-id uint) (approver principal))
```
Checks if a specific partner has approved a transaction.
- **Parameters**:
  - `tx-id` - Transaction ID
  - `approver` - Principal address to check
- **Returns**: `(ok true)` or `(ok false)`

**get-contract-owner**
```clarity
(define-read-only (get-contract-owner)
```
Returns the contract owner's principal.
- **Returns**: `(ok principal)` - Owner address

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-bank-partner | Caller is not a registered bank partner |
| u102 | err-already-partner | Address is already a bank partner |
| u103 | err-invalid-threshold | Invalid approval threshold value |
| u104 | err-transaction-not-found | Transaction ID does not exist |
| u105 | err-already-approved | Partner has already approved this transaction |
| u106 | err-insufficient-approvals | Transaction has not met approval threshold |
| u107 | err-transaction-executed | Transaction has already been executed |
| u108 | err-transaction-expired | Transaction has exceeded its expiration block |
| u109 | err-insufficient-balance | Consortium wallet has insufficient balance |
| u110 | err-transfer-failed | STX transfer operation failed |
| u111 | err-invalid-amount | Invalid amount specified (must be > 0) |

## Typical Workflow

### Initial Setup

1. Deploy the contract (deployer becomes contract owner)
2. Contract owner adds bank partners using `add-bank-partner`
3. Contract owner sets appropriate approval threshold using `set-approval-threshold`
4. Partners and users deposit funds using `deposit`

### Transaction Execution Flow

1. **Proposal**: Any bank partner proposes a transaction using `propose-transaction`
2. **Approval**: Other bank partners approve the transaction using `approve-transaction`
3. **Execution**: Once the approval threshold is met, any bank partner executes the transaction using `execute-transaction`
4. **Transfer**: Funds are automatically transferred to the specified recipient

### Example Scenario

```
Consortium Setup:
- 5 bank partners added
- Approval threshold set to 3
- Wallet funded with 10,000 STX

Transaction Flow:
1. Partner A proposes: Send 1,000 STX to vendor (tx-id: u1)
2. Partner B approves tx-id u1 (approval count: 1)
3. Partner C approves tx-id u1 (approval count: 2)
4. Partner D approves tx-id u1 (approval count: 3, threshold met)
5. Partner E executes tx-id u1
6. 1,000 STX transferred to vendor
7. Transaction marked as executed
```

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .BankingConsortium add-bank-partner tx-sender)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contract check BankingConsortium
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract deployment on a Stacks explorer

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Add all consortium bank partners
2. Set appropriate approval threshold
3. Verify partner permissions
4. Test with small transactions first
5. Document all partner addresses and configuration

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage report:

```bash
npm run test:report
```

Watch mode for development:

```bash
npm run test:watch
```

## Security Notes

### Access Control

- **Owner Privileges**: Only the contract owner (deployer) can add/remove partners and modify the approval threshold
- **Partner Privileges**: Only registered bank partners can propose, approve, and execute transactions
- **Public Access**: Anyone can deposit funds to the consortium wallet

### Security Best Practices

1. **Threshold Configuration**: Set approval threshold to require majority consensus (e.g., 3 out of 5 partners)
2. **Partner Verification**: Carefully verify partner addresses before adding them
3. **Transaction Expiration**: Always set reasonable expiration times for transactions (e.g., 144 blocks = ~24 hours)
4. **Balance Monitoring**: Regularly monitor the consortium wallet balance
5. **Audit Trail**: All transactions and approvals are permanently recorded on-chain

### Known Limitations

1. **No Transaction Cancellation**: Once proposed, transactions cannot be cancelled, only allowed to expire
2. **Fixed Threshold**: Changing the approval threshold does not affect pending transactions
3. **No Partner Removal Protection**: Removing partners does not affect their existing approvals on pending transactions
4. **Single Approval Round**: Each partner can only approve a transaction once

### Security Considerations

- The contract uses the `as-contract` context for fund management, ensuring funds are held by the contract
- All state-changing operations include comprehensive validation checks
- Transaction execution requires both sufficient approvals AND sufficient balance
- Expired transactions cannot be executed, preventing delayed attack vectors
- Partner duplicate approvals are prevented to ensure genuine multi-party consensus

## License

This project is licensed under the ISC License.

## Support

For issues, questions, or contributions, please refer to the project repository.

## Version History

- **1.0.0** - Initial release
  - Multi-signature wallet functionality
  - Bank partner management
  - Transaction proposal, approval, and execution
  - Time-based transaction expiration
  - Comprehensive error handling
