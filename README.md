# Community Supported Agriculture (CSA) Smart Contract System

A comprehensive blockchain-based system for managing Community Supported Agriculture programs using Clarity smart contracts on the Stacks blockchain.

## Overview

This system enables transparent and efficient management of CSA operations, connecting local farms with community members through smart contracts that handle subscriptions, harvest tracking, delivery scheduling, and member engagement.

## System Architecture

The CSA system consists of five interconnected smart contracts:

### 1. Membership Management Contract (`csa-membership.clar`)
- Member registration and subscription management
- Membership tier handling (basic, premium, family)
- Member status tracking and renewal
- Access control for farm activities

### 2. Harvest & Inventory Contract (`csa-harvest.clar`)
- Seasonal harvest yield tracking
- Produce inventory management
- Quality assessment and grading
- Harvest forecasting and planning

### 3. Delivery & Distribution Contract (`csa-delivery.clar`)
- Delivery schedule management
- Route optimization and pickup locations
- Member delivery preferences
- Distribution tracking and confirmation

### 4. Pricing & Payment Contract (`csa-pricing.clar`)
- Dynamic pricing based on harvest yields
- Seasonal subscription pricing
- Payment processing and tracking
- Refund and credit management

### 5. Farm Activities & Education Contract (`csa-activities.clar`)
- Farm visit scheduling
- Educational workshop management
- Volunteer opportunity coordination
- Member participation tracking

## Key Features

- **Transparent Operations**: All farm activities, harvests, and distributions are recorded on-chain
- **Member Participation**: Direct involvement in farm activities and decision-making
- **Flexible Subscriptions**: Multiple membership tiers and seasonal options
- **Local Food Security**: Supporting sustainable agriculture and local food systems
- **Educational Focus**: Workshops and farm visits to educate members about sustainable farming

## Data Types

### Member
- `member-id`: uint (unique identifier)
- `wallet-address`: principal
- `membership-tier`: string-ascii (basic, premium, family)
- `subscription-status`: string-ascii (active, paused, expired)
- `join-date`: uint (block height)
- `delivery-preference`: string-ascii

### Harvest
- `harvest-id`: uint
- `produce-type`: string-ascii
- `quantity`: uint (in pounds)
- `quality-grade`: string-ascii (A, B, C)
- `harvest-date`: uint (block height)
- `farm-location`: string-ascii

### Delivery
- `delivery-id`: uint
- `member-id`: uint
- `scheduled-date`: uint (block height)
- `pickup-location`: string-ascii
- `delivery-status`: string-ascii (scheduled, completed, missed)
- `produce-items`: list of harvest-ids

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
git clone <repository-url>
cd csa-clarity-contracts
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

### For Members
1. Register for CSA membership
2. Select subscription tier and delivery preferences
3. Schedule farm visits and workshops
4. Track delivery status and harvest updates
5. Participate in farm decision-making

### For Farm Operators
1. Record harvest yields and quality assessments
2. Schedule deliveries and update member allocations
3. Manage pricing based on seasonal availability
4. Coordinate educational activities and farm visits
5. Track member participation and engagement

## Security Considerations

- All contracts use proper access controls
- Member data privacy is maintained
- Payment processing includes fraud protection
- Harvest data integrity is ensured through validation
- Emergency pause functionality for critical issues

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
