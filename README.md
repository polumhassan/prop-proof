
PropProof is a Clarity smart contract system that provides transparent ownership history and audit trails for real estate properties on the Stacks blockchain. The system creates an immutable record of property ownership transfers, maintaining complete transparency and accountability in real estate transactions.

## Features

- **Property Registration**: Register new properties with detailed metadata
- **Ownership Tracking**: Track current and historical property ownership
- **Transfer Management**: Handle secure property transfers between parties
- **Audit Trail**: Complete immutable history of all property transactions
- **Ownership Verification**: Verify current property ownership
- **Property Status Management**: Track property status (active, pending, transferred)

## Smart Contract Architecture

The PropProof system consists of a single, comprehensive smart contract that manages:

### Core Data Structures

- **Properties Map**: Stores property details including ID, address, valuation, and current owner
- **Ownership History**: Maintains complete audit trail of ownership transfers
- **Transfer Records**: Tracks all transfer attempts and their outcomes
- **Property Status**: Current status of each property in the system

### Key Functions

- `register-property`: Register a new property in the system
- `transfer-property`: Transfer property ownership between parties
- `verify-ownership`: Verify current property ownership
- `get-property-history`: Retrieve complete ownership history
- `update-property-value`: Update property valuation
- `get-property-details`: Retrieve comprehensive property information

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Size**: 200+ lines of clean, efficient code
- **Data Storage**: On-chain using Clarity maps and variables
- **Security**: Built-in access controls and validation

## Installation & Setup

1. **Prerequisites**
   ```bash
   # Install Clarinet CLI
   npm install -g @hirosystems/clarinet-cli
   ```

2. **Project Setup**
   ```bash
   # Clone or create project
   clarinet new prop-proof
   cd prop-proof
   ```

3. **Contract Deployment**
   ```bash
   # Check contract syntax
   clarinet check
   
   # Deploy to local testnet
   clarinet integrate
   ```

## Usage Examples

### Register a Property
```clarity
(contract-call? .prop-proof register-property 
  u1 
  "123 Main Street, New York, NY" 
  u500000)
```

### Transfer Property
```clarity
(contract-call? .prop-proof transfer-property 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Verify Ownership
```clarity
(contract-call? .prop-proof verify-ownership 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Security Features

- **Access Control**: Only property owners can initiate transfers
- **Validation**: Comprehensive input validation for all operations
- **Immutable Records**: All transactions are permanently recorded
- **Error Handling**: Robust error codes and handling mechanisms

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Unauthorized access attempt
- `ERR-PROPERTY-NOT-FOUND (u101)`: Property doesn't exist
- `ERR-ALREADY-EXISTS (u102)`: Property already registered
- `ERR-INVALID-OWNER (u103)`: Invalid ownership verification
- `ERR-TRANSFER-FAILED (u104)`: Transfer operation failed

## Development

### Running Tests
```bash
clarinet test
```

### Contract Validation
```bash
clarinet check
```

### Local Development
```bash
clarinet console
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes following Clarity best practices
4. Run `clarinet check` to validate syntax
5. Submit a pull request

## License

This project is open source and available under the MIT License.

## Contact

For questions, issues, or contributions, please refer to the project documentation or create an issue in the repository.