# 🌊 OceanCoin (OCEAN)

A marine-themed SIP-010 compliant fungible token for the Stacks blockchain ecosystem.

## Overview

OceanCoin is a fully functional fungible token that implements the SIP-010 token standard on Stacks. Built with a creative ocean metaphor, it provides all standard token operations including transfers, minting, burning, and delegated transfers through an allowance mechanism.

## Token Details

- **Name:** OceanCoin
- **Symbol:** OCEAN
- **Decimals:** 6
- **Total Supply:** 5,000,000,000 OCEAN (5,000,000,000.000000)
- **Metadata URI:** https://oceancoin.io/marine-metadata.json

## Features

### SIP-010 Compliance

OceanCoin implements all required SIP-010 functions:
- `transfer` - Transfer tokens between addresses
- `get-name` - Returns "OceanCoin"
- `get-symbol` - Returns "OCEAN"
- `get-decimals` - Returns 6
- `get-balance` - Get token balance for an address
- `get-total-supply` - Get total token supply
- `get-token-uri` - Get metadata URI

### Extended Functionality

Beyond the standard SIP-010 interface, OceanCoin includes:
- **Minting** (`mint`) - Create new tokens (captain/owner only)
- **Burning** (`burn`) - Destroy tokens from your balance
- **Delegated Transfers** (`transfer-from`) - Transfer tokens on behalf of another user
- **Allowances** (`approve`, `get-allowance`) - Grant spending permissions to other addresses

## Ocean Terminology

OceanCoin uses creative marine-themed terminology throughout:

| Standard Term | Ocean Term | Description |
|--------------|------------|-------------|
| Token Amount | Depth/Waves | The quantity of tokens |
| Token Holder | Sailor | An address holding tokens |
| Recipient | Destination | The receiving address |
| Spender | Navigator | An approved address that can spend on behalf of another |
| Owner | Captain | The contract deployer with minting privileges |
| Balance | Wave Holdings | The amount of tokens held |
| Allowance | Navigation Rights | Permission to spend tokens |

## Functions

### Read-Only Functions

#### `get-name`
Returns the token name.
```clarity
(get-name) => (ok "OceanCoin")
```

#### `get-symbol`
Returns the token symbol.
```clarity
(get-symbol) => (ok "OCEAN")
```

#### `get-decimals`
Returns the number of decimals.
```clarity
(get-decimals) => (ok u6)
```

#### `get-balance (sailor: principal)`
Returns the token balance for a given address.
```clarity
(get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7) => (ok u1000000000)
```

#### `get-total-supply`
Returns the total token supply.
```clarity
(get-total-supply) => (ok u5000000000000000)
```

#### `get-token-uri`
Returns the metadata URI.
```clarity
(get-token-uri) => (ok (some u"https://oceancoin.io/marine-metadata.json"))
```

#### `get-allowance (sailor: principal, navigator: principal)`
Returns the approved amount that navigator can spend on behalf of sailor.
```clarity
(get-allowance 'SP... 'SP...) => u5000000
```

#### `get-contract-owner`
Returns the contract owner (captain) address.
```clarity
(get-contract-owner) => (ok 'SP...)
```

### Public Functions

#### `transfer (depth: uint, sailor: principal, destination: principal, message: (optional (buff 34)))`
Transfer tokens from sailor to destination.

**Parameters:**
- `depth` - Amount to transfer (must be > 0)
- `sailor` - Sender address (must be tx-sender)
- `destination` - Recipient address
- `message` - Optional memo (max 34 bytes)

**Returns:** `(ok true)` on success

**Errors:**
- `u201` - Not the token owner
- `u202` - Insufficient balance
- `u203` - Invalid amount (zero or negative)

**Example:**
```clarity
(transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

#### `mint (depth: uint, destination: principal)`
Create new tokens (captain only).

**Parameters:**
- `depth` - Amount to mint
- `destination` - Recipient address

**Returns:** `(ok true)` on success

**Errors:**
- `u200` - Not the contract owner
- `u203` - Invalid amount

**Example:**
```clarity
(mint u1000000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### `burn (depth: uint)`
Destroy tokens from your balance.

**Parameters:**
- `depth` - Amount to burn

**Returns:** `(ok true)` on success

**Errors:**
- `u202` - Insufficient balance
- `u203` - Invalid amount

**Example:**
```clarity
(burn u500000)
```

#### `approve (navigator: principal, depth: uint)`
Grant permission for another address to spend tokens on your behalf.

**Parameters:**
- `navigator` - Address to grant permission
- `depth` - Maximum amount they can spend

**Returns:** `(ok true)` on success

**Errors:**
- `u203` - Invalid amount

**Example:**
```clarity
(approve 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u10000000)
```

#### `transfer-from (depth: uint, sailor: principal, destination: principal)`
Transfer tokens on behalf of another user (requires approval).

**Parameters:**
- `depth` - Amount to transfer
- `sailor` - Token owner address
- `destination` - Recipient address

**Returns:** `(ok true)` on success

**Errors:**
- `u202` - Insufficient allowance or balance
- `u203` - Invalid amount

**Example:**
```clarity
(transfer-from u500000 'SP... 'SP...)
```

## Events

OceanCoin emits events for key operations:

### wave-transfer
Emitted on successful transfers.
```clarity
{type: "wave-transfer", sailor: principal, destination: principal, depth: uint, message: (optional (buff 34))}
```

### wave-creation
Emitted when new tokens are minted.
```clarity
{type: "wave-creation", destination: principal, depth: uint}
```

### wave-evaporation
Emitted when tokens are burned.
```clarity
{type: "wave-evaporation", sailor: principal, depth: uint}
```

### wave-navigation
Emitted on delegated transfers.
```clarity
{type: "wave-navigation", sailor: principal, navigator: principal, destination: principal, depth: uint}
```

### navigation-grant
Emitted when allowances are approved.
```clarity
{type: "navigation-grant", sailor: principal, navigator: principal, depth: uint}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u200 | err-captain-only | Only contract owner can perform this action |
| u201 | err-not-wave-owner | Sender is not the token owner |
| u202 | err-insufficient-waves | Insufficient balance or allowance |
| u203 | err-invalid-depth | Invalid amount (must be > 0) |

## Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the "captain" (contract owner)
3. Initial supply of 5 billion OCEAN is allocated to the captain
4. The captain can mint additional tokens or distribute the initial supply

## Integration

### JavaScript/TypeScript (using @stacks/transactions)

```javascript
import { makeContractCall, AnchorMode } from '@stacks/transactions';

// Transfer tokens
const txOptions = {
  contractAddress: 'SP...',
  contractName: 'oceancoin',
  functionName: 'transfer',
  functionArgs: [
    uintCV(1000000), // depth
    principalCV('SP...'), // sailor
    principalCV('SP...'), // destination
    noneCV() // message
  ],
  senderKey: 'your-private-key',
  network,
  anchorMode: AnchorMode.Any,
};

const transaction = await makeContractCall(txOptions);
```

### Check Balance

```javascript
import { callReadOnlyFunction } from '@stacks/transactions';

const balance = await callReadOnlyFunction({
  contractAddress: 'SP...',
  contractName: 'oceancoin',
  functionName: 'get-balance',
  functionArgs: [principalCV('SP...')],
  network,
});
```

## Security Considerations

- Only the contract owner (captain) can mint new tokens
- All transfers require the sender to be tx-sender (no delegation without approval)
- Allowances must be explicitly granted before delegated transfers
- All amount parameters must be greater than zero
- Balances and allowances are checked before operations