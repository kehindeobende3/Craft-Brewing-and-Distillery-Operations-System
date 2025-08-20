# Craft Brewing and Distillery Operations System

A comprehensive blockchain-based system for managing craft brewing and distillery operations from grain to bottle, built on the Stacks blockchain using Clarity smart contracts.

## System Overview

This system provides end-to-end tracking and management for craft brewing and distillery operations, ensuring transparency, quality control, and compliance throughout the production process.

### Core Features

- **Ingredient Management**: Track sourcing, quality, and usage of raw materials
- **Batch Production**: Monitor fermentation processes and production stages
- **Quality Control**: Record measurements, testing results, and compliance data
- **Aging & Barrel Management**: Document aging processes and barrel inventory
- **Distribution Tracking**: Monitor product movement and retail compliance
- **Limited Editions**: Authenticate collector items and special releases

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Ingredient Manager (`ingredient-manager.clar`)
- Manages supplier registration and ingredient sourcing
- Tracks ingredient quality metrics and certifications
- Records batch usage and inventory levels

### 2. Batch Tracker (`batch-tracker.clar`)
- Creates and manages production batches
- Tracks fermentation stages and timeline
- Records production parameters and yields

### 3. Quality Controller (`quality-controller.clar`)
- Manages quality control measurements and testing
- Records compliance certifications and inspections
- Tracks quality metrics throughout production

### 4. Aging Manager (`aging-manager.clar`)
- Manages barrel inventory and aging processes
- Tracks aging timeline and environmental conditions
- Records barrel transfers and blending operations

### 5. Distribution Tracker (`distribution-tracker.clar`)
- Manages product distribution and retail tracking
- Records compliance verification and certifications
- Handles limited edition authentication and provenance

## Data Flow

1. **Sourcing**: Ingredients are registered and tracked from suppliers
2. **Production**: Batches are created using tracked ingredients
3. **Quality Control**: Testing and measurements are recorded at each stage
4. **Aging**: Products enter aging process with barrel management
5. **Distribution**: Finished products are tracked through distribution channels

## Key Benefits

- **Transparency**: Complete traceability from grain to bottle
- **Compliance**: Automated regulatory compliance tracking
- **Quality Assurance**: Systematic quality control and documentation
- **Authentication**: Blockchain-verified product provenance
- **Efficiency**: Streamlined operations and inventory management

## Getting Started

### Prerequisites

- Node.js 18+
- Clarinet CLI
- Stacks wallet for testing

### Installation

\`\`\`bash
npm install
clarinet check
clarinet test
\`\`\`

### Testing

Run the comprehensive test suite:

\`\`\`bash
npm test
\`\`\`

### Deployment

Deploy to Stacks testnet:

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

Each contract provides public functions for different user roles:

- **Producers**: Create batches, record production data
- **Quality Inspectors**: Submit test results and certifications
- **Distributors**: Track product movement and compliance
- **Consumers**: Verify product authenticity and provenance

## Security Considerations

- All contracts implement proper access controls
- Critical operations require multi-signature approval
- Immutable audit trail for all production data
- Compliance with food safety regulations

## License

MIT License - See LICENSE file for details
