
## Overview

FestFi creates a transparent, blockchain-based rewards economy for music festivals. Attendees earn loyalty tokens through various activities like early ticket purchases, social engagement, merchandise purchases, and participation in festival activities. These tokens can be redeemed for exclusive perks, creating a vibrant community around festival events.

## Core Features

### Token Management
- **Loyalty Token Distribution**: Festival organizers can mint and distribute tokens to attendees
- **Balance Tracking**: Each attendee maintains a unique token balance
- **Token Redemption**: Attendees can spend tokens on rewards and experiences

### Reward System
- **Multiple Reward Tiers**: Bronze, Silver, Gold, and Platinum rewards with varying token costs
- **Reward Catalog**: Organizers can add, update, and manage available rewards
- **Redemption Tracking**: Complete history of who redeemed what rewards

### Activity-Based Earning
- **Early Bird Bonuses**: Extra tokens for early ticket purchasers
- **Merchandise Rewards**: Earn tokens when buying official merchandise
- **Social Engagement**: Tokens for sharing and promoting the festival
- **Check-in Rewards**: Daily tokens for attending different festival days

### Administrator Controls
- **Festival Organizer Management**: Designated admin controls the reward economy
- **Token Supply Control**: Configurable maximum token supply
- **Reward Creation**: Add new rewards with custom token costs
- **Emergency Controls**: Ability to pause distributions if needed

## Smart Contract Architecture

The FestFi contract implements:
- SIP-010 fungible token standard for loyalty tokens
- Access control for administrative functions
- Event-based reward tracking and distribution
- Secure token minting and burning mechanisms
- Redemption history and attendee activity logs

## Use Cases

1. **Early Ticket Purchasers**: Receive bonus tokens for buying tickets before early bird deadlines
2. **VIP Experiences**: Redeem accumulated tokens for backstage passes or artist meet-and-greets
3. **Merchandise Discounts**: Use tokens for discounts on official festival merchandise
4. **Priority Access**: Token holders get priority entry to special stages or events
5. **Multi-Festival Loyalty**: Attendees build reputation across multiple festival seasons

## Technology

Built with Clarity smart contracts on the Stacks blockchain, ensuring:
- Transparency in token distribution
- Immutable reward history
- Secure and verifiable transactions
- Low transaction costs for attendees

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
clarinet test
```

### Development

The main contract (`festfi-rewards.clar`) contains all core functionality including:
- Token minting and distribution
- Reward catalog management
- Redemption logic
- Activity tracking

## Configuration

Edit `Clarinet.toml` to configure:
- Contract deployment settings
- Network parameters
- Testing configurations

## Testing

Run the test suite:
```bash
clarinet test
```

Check contract syntax:
```bash
clarinet check
```

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue in the repository.
