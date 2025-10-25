# ProvenanceChain

A decentralized item authenticity and history tracking smart contract built on Stacks, secured by Bitcoin.

## Overview

ProvenanceChain delivers an immutable, transparent ledger for documenting item authenticity and ownership throughout their entire lifecycle. By utilizing blockchain technology, it establishes a trustless verification ecosystem where creators, custodians, and auditors can validate item legitimacy, track ownership transitions, and maintain comprehensive historical records.

## Features

- **Item Registration**: Initialize new items with complete origin and destination documentation
- **Status Progression**: Monitor items through registration, verification, transition, and validation stages
- **Custodian Reassignment**: Securely transfer item custody between trusted agents
- **History Logging**: Comprehensive, tamper-proof audit trail of all item movements and verifications
- **Agent Authorization**: Creators can designate trusted agents to manage their items
- **Bitcoin-Backed Security**: All transactions are secured by Bitcoin's proof-of-work

## Item Status Levels

| Status | Code | Description |
|--------|------|-------------|
| Registered | `u0` | Item created and recorded at initial point |
| Verified | `u1` | Item authenticity confirmed through audit process |
| Transitioned | `u2` | Item custody reassigned to new custodian |
| Validated | `u3` | Item authenticity fully validated by authorized auditor |

## Core Functions

### Public Functions

#### `register-item`
Records a new item on the blockchain and returns its unique identifier.
```clarity
(register-item 
    (item-details (string-ascii 100))
    (initial-point (string-ascii 100))
    (final-point (string-ascii 100)))
```

#### `modify-item-status`
Updates the item to a new status in its verification lifecycle.
```clarity
(modify-item-status 
    (item-id uint)
    (new-status uint)
    (position (string-ascii 100))
    (memo (string-ascii 256)))
```

#### `reassign-item`
Transfers item custody to a different custodian.
```clarity
(reassign-item 
    (item-id uint)
    (new-custodian principal)
    (position (string-ascii 100))
    (memo (string-ascii 256)))
```

#### `approve-agent`
Authorizes an agent to manage your items.
```clarity
(approve-agent (agent principal))
```

#### `remove-agent`
Revokes an agent's management privileges.
```clarity
(remove-agent (agent principal))
```

### Read-Only Functions

- `fetch-item`: Retrieve complete item information by ID
- `fetch-history-entry`: Access specific entry in item's history log
- `fetch-entry-count`: Get total number of history entries for an item
- `verify-agent-trust`: Check if an agent is authorized by a creator

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-initializer-only` | Operation restricted to contract initializer |
| `u101` | `err-item-not-found` | Item ID does not exist in ledger |
| `u102` | `err-permission-denied` | Caller lacks necessary authorization |
| `u103` | `err-item-exists` | Item already registered in system |
| `u104` | `err-invalid-status` | Invalid status code provided |

## Use Cases

- **Collectibles**: Track limited edition items and memorabilia
- **Antiques**: Document provenance of historical artifacts
- **Designer Fashion**: Verify authenticity of luxury clothing and accessories
- **Sports Memorabilia**: Authenticate signed jerseys, cards, and equipment
- **Musical Instruments**: Track vintage guitars, violins, and rare instruments
- **Coins & Stamps**: Maintain numismatic and philatelic records
- **Rare Books**: Document first editions and signed copies
- **Vintage Technology**: Track retro gaming consoles and computers
- **Sneakers**: Authenticate limited edition footwear
- **Watches**: Verify timepiece authenticity and service history

## Security Features

- Only active custodians or trusted agents can update items
- All history log entries are permanently immutable
- Complete custody chain documented on-chain
- Creator-controlled agent authorization system
- Bitcoin-level security through Stacks blockchain

## Verification Workflow

1. **Creator** registers item at point of origin
2. **Auditor** verifies authenticity and updates status
3. **Custodian** receives item reassignment with history entry
4. **Agent** progresses item through transition stages
5. **Validator** provides final authentication and validation
6. **Stakeholders** can verify complete item history on-chain

## Getting Started

### For Item Creators
1. Deploy contract or connect to existing deployment
2. Register items using `register-item`
3. Authorize trusted agents with `approve-agent`
4. Monitor items throughout their lifecycle

### For Custodians
1. Receive item custody via `reassign-item`
2. Update item status as needed
3. Transfer to next custodian when required

### For Verifiers
1. Obtain item ID (via certificate, tag, or documentation)
2. Use `fetch-item` to view current status
3. Use `fetch-history-entry` to examine complete history
4. Verify authenticity by checking creator address

## Integration Methods

Items can be authenticated using:
- **Digital Certificates**: Blockchain-linked authenticity certificates
- **NFC Technology**: Embedded tags for instant verification
- **QR Codes**: Scannable codes on labels or packaging
- **Serial Numbers**: Database cross-reference with blockchain
- **Holograms**: Physical security combined with digital verification
- **RFID Tags**: Radio frequency identification for tracking

## Benefits

✅ **Immutable Records**: Cannot be altered, forged, or erased  
✅ **Full Transparency**: Complete visibility into item lifecycle  
✅ **Trustless System**: No central authority or intermediary needed  
✅ **Bitcoin Security**: Protected by world's most secure blockchain  
✅ **Unlimited Scalability**: Handle any number of items efficiently  
✅ **Cost Efficiency**: Lower overhead than traditional authentication systems  
✅ **Global Access**: Verify items from anywhere worldwide  
✅ **Instant Verification**: Real-time authenticity checking  

## Advanced Capabilities

### Multi-Agent Verification
Multiple trusted agents can independently verify and progress items through status levels, creating a distributed authentication network.

### Forensic Audit Trail
Every history entry captures the auditor, timestamp, position, and detailed memo, providing comprehensive documentation for legal and insurance purposes.

### Flexible Trust Model
Creators maintain complete control over agent authorization while enabling efficient multi-party collaboration workflows.

### Status Progression Logic
Items can only advance through valid status transitions, preventing fraudulent or illogical state changes.

## Implementation Example

```clarity
;; Register a vintage watch
(register-item 
    "Rolex Submariner 5513 - Serial: 4583421"
    "Geneva, Switzerland"
    "New York, USA")

;; Verify authenticity
(modify-item-status 
    u1 
    STATUS-VERIFIED 
    "London, UK - Certified Lab"
    "Authenticated by horological expert")

;; Transfer to auction house
(reassign-item 
    u1 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Christie's Auction House"
    "Consigned for auction")
```

## Best Practices

1. **Detailed Documentation**: Use descriptive memos for all status changes
2. **Regular Updates**: Keep history current with frequent status updates
3. **Agent Vetting**: Only approve trusted and verified agents
4. **Location Accuracy**: Record precise positions for audit purposes
5. **Prompt Registration**: Register items immediately upon creation/acquisition

## Contributing

We welcome community contributions! Please submit issues, feature requests, and pull requests to help enhance ProvenanceChain.
