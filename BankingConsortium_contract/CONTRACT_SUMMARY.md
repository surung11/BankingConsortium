# BankingConsortium Smart Contract

## Overview
A multi-signature wallet smart contract for consortium banking that requires multiple bank partner approvals for large transactions on the Stacks blockchain.

## Key Features

### 1. Multi-Signature Functionality
- Configurable approval threshold (default: 3 approvals required)
- Only registered bank partners can propose and approve transactions
- Prevention of double-approval from the same partner
- Automatic execution once threshold is met

### 2. Bank Partner Management
- Contract owner can add/remove bank partners
- Track total number of partners
- Partner status verification

### 3. Transaction Management
- Propose transactions with recipient, amount, description, and expiry
- Transaction lifecycle tracking (pending → approved → executed)
- Expiration mechanism to prevent stale transactions
- Prevention of re-execution

### 4. Security Features
- Only bank partners can propose and approve transactions
- Only contract owner can manage partners and threshold
- Balance checks before execution
- Transaction expiration to prevent old approvals
- Duplicate approval prevention

## Public Functions

### Partner Management (Owner Only)
- `add-bank-partner(partner: principal)` - Add a new bank partner
- `remove-bank-partner(partner: principal)` - Remove a bank partner
- `set-approval-threshold(new-threshold: uint)` - Update approval threshold

### Transaction Operations (Partners Only)
- `propose-transaction(recipient, amount, description, expiry-blocks)` - Create a new transaction proposal
- `approve-transaction(tx-id)` - Approve a pending transaction
- `execute-transaction(tx-id)` - Execute a fully approved transaction
- `deposit(amount)` - Deposit STX to the consortium wallet

## Read-Only Functions
- `get-transaction(tx-id)` - Get transaction details
- `get-bank-partner-status(account)` - Check if address is a partner
- `get-approval-threshold()` - Get current threshold
- `get-partner-count()` - Get total number of partners
- `get-transaction-count()` - Get total transactions
- `get-balance()` - Get consortium wallet balance
- `get-approval-status(tx-id, approver)` - Check specific approval
- `get-contract-owner()` - Get contract owner address

## Error Codes
- u100: Owner only operation
- u101: Not a bank partner
- u102: Already a partner
- u103: Invalid threshold
- u104: Transaction not found
- u105: Already approved
- u106: Insufficient approvals
- u107: Transaction already executed
- u108: Transaction expired
- u109: Insufficient balance
- u110: Transfer failed
- u111: Invalid amount

## Typical Workflow

1. **Setup**: Contract owner adds bank partners
2. **Propose**: Any partner proposes a transaction
3. **Approve**: Partners approve the transaction (requires threshold approvals)
4. **Execute**: Any partner executes the fully approved transaction
5. **Transfer**: Funds are automatically transferred to recipient

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Minor warnings about unchecked data (normal for user inputs)
