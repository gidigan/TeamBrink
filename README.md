# TeamBrink

A cooperative last-man-standing game smart contract built on Stacks blockchain where players form teams and the last team member to enter wins for the entire squad.

## Overview

TeamBrink introduces a unique team-based competitive mechanic to the last-man-standing game format. Players join teams by paying an entry fee, and the last player to enter before the game ends determines the winning team. All members of the winning team share the prize pool equally.

## Features

- **Team-Based Gameplay**: Players can join or create teams by specifying a team name
- **Last Entry Wins**: The team of the last player to join before game end wins the entire prize pool
- **Equal Prize Distribution**: Winning team members share the prize pool equally
- **Configurable Entry Fee**: Contract owner can adjust entry fees between games
- **Multiple Game Rounds**: Support for sequential game sessions with fresh player data
- **Transparent Prize Pool**: Real-time tracking of accumulated prize pool
- **Anti-Duplication**: Players cannot join the same game twice
- **Owner Controls**: Game start/end managed by contract owner for fair gameplay

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Default Entry Fee**: 1 STX (1,000,000 microSTX)
- **Contract Name**: TeamBrink

### Data Structures

#### Data Variables
- `game-active`: Boolean flag indicating if a game is currently running
- `entry-fee`: Current entry fee in microSTX (default: 1 STX)
- `prize-pool`: Accumulated prize pool for current game
- `game-counter`: Total number of games played
- `last-entry-time`: Block height of last player entry
- `last-entry-player`: Principal address of last player to join
- `winning-team`: Name of the winning team after game ends

#### Data Maps
- `player-team`: Maps player principal to their team name
- `player-entry-time`: Maps player principal to their entry block height
- `team-member-count`: Maps team name to number of members
- `team-claimed`: Tracks whether a team has claimed their prize
- `player-in-game`: Tracks player participation in current game

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TeamBrink
```

2. Navigate to the contract directory:
```bash
cd TeamBrink_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Starting a Game (Owner Only)

```clarity
(contract-call? .TeamBrink start-game)
```

### Joining a Game

Players join by specifying a team name and paying the entry fee:

```clarity
(contract-call? .TeamBrink join-game "TeamAlpha")
```

The contract will:
- Verify the game is active
- Check the player hasn't already joined
- Transfer the entry fee to the contract
- Record the player's team and entry time
- Update the prize pool

### Checking Game Status

```clarity
(contract-call? .TeamBrink get-game-status)
```

Returns:
```clarity
{
  active: bool,
  entry-fee: uint,
  prize-pool: uint,
  game-number: uint,
  last-entry-time: uint,
  last-entry-player: principal,
  winning-team: (string-ascii 32)
}
```

### Checking Player Information

```clarity
(contract-call? .TeamBrink get-player-info 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns:
```clarity
{
  team: (optional (string-ascii 32)),
  entry-time: (optional uint),
  in-game: bool
}
```

### Ending a Game (Owner Only)

```clarity
(contract-call? .TeamBrink end-game)
```

This sets the winning team to the team of the last player who entered.

### Claiming Prize (Winning Team Members)

After a game ends, winning team members can claim their share:

```clarity
(contract-call? .TeamBrink claim-prize)
```

The prize is distributed equally among all team members. Each member must claim individually.

### Resetting Player Data

Between games, players can reset their participation data:

```clarity
(contract-call? .TeamBrink reset-player-data)
```

### Updating Entry Fee (Owner Only)

```clarity
(contract-call? .TeamBrink set-entry-fee u2000000) ;; Set to 2 STX
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-game-status`
Returns comprehensive game state information.

**Returns**: Tuple with game status details

#### `get-player-info (player principal)`
Retrieves information about a specific player.

**Parameters**:
- `player`: Principal address of the player

**Returns**: Tuple with player's team, entry time, and game participation status

#### `get-team-member-count (team (string-ascii 32))`
Returns the number of members in a team.

**Parameters**:
- `team`: Team name

**Returns**: uint - Number of team members

#### `is-team-claimed (team (string-ascii 32))`
Checks if a team has claimed their prize.

**Parameters**:
- `team`: Team name

**Returns**: bool - True if claimed

#### `get-entry-fee`
Returns the current entry fee.

**Returns**: uint - Entry fee in microSTX

#### `get-prize-pool`
Returns the current prize pool amount.

**Returns**: uint - Prize pool in microSTX

### Public Functions

#### `start-game`
Initiates a new game round.

**Authorization**: Owner only

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: Caller is not contract owner
- `err-game-already-active (u102)`: Game is already running

#### `end-game`
Concludes the current game and sets the winning team.

**Authorization**: Owner only

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: Caller is not contract owner
- `err-game-not-active (u101)`: No active game

#### `join-game (team-name (string-ascii 32))`
Allows a player to join the game with a specified team.

**Parameters**:
- `team-name`: Name of the team to join (max 32 ASCII characters)

**Returns**: `(ok {team: string-ascii, entry-time: uint, prize-pool: uint})`

**Errors**:
- `err-game-not-active (u101)`: No active game
- `err-already-joined (u103)`: Player already in current game
- `err-insufficient-payment (u105)`: Entry fee transfer failed

#### `claim-prize`
Allows winning team members to claim their share of the prize pool.

**Returns**: `(ok uint)` - Amount claimed in microSTX

**Errors**:
- `err-game-not-ended (u106)`: Game still active
- `err-not-team-member (u108)`: Caller not on winning team
- `err-already-claimed (u107)`: Team already claimed prize
- `err-team-not-found (u104)`: Team has no members

#### `set-entry-fee (new-fee uint)`
Updates the entry fee for future games.

**Authorization**: Owner only

**Parameters**:
- `new-fee`: New entry fee in microSTX

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: Caller is not contract owner

#### `reset-player-data`
Clears player's participation flag for joining new games.

**Returns**: `(ok true)` on success

**Errors**:
- `err-game-already-active (u102)`: Cannot reset during active game

## Deployment Guide

### Using Clarinet

1. Configure your deployment settings in `settings/Devnet.toml`, `settings/Testnet.toml`, or `settings/Mainnet.toml`

2. Deploy to Devnet (local):
```bash
clarinet integrate
```

3. Deploy to Testnet:
```bash
clarinet deploy --testnet
```

4. Deploy to Mainnet:
```bash
clarinet deploy --mainnet
```

### Manual Deployment

1. Generate deployment transaction:
```bash
clarinet deployments generate --mainnet
```

2. Review the generated deployment plan

3. Execute deployment:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment

1. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)
2. Note the contract address for frontend integration
3. Test basic functions (start-game, join-game) on testnet before mainnet use

## Security Notes

### Access Control
- Game start/end functions restricted to contract owner only
- Owner is set to `tx-sender` at deployment time and cannot be changed
- Only winning team members can claim prizes

### Prize Distribution
- Prize pool only distributable after game ends
- Each team can only claim once (anti-double-claim)
- Prize automatically divided equally among team members
- Uses integer division (remainder lost due to rounding)

### Player Protection
- Players cannot join same game twice
- Entry fee locked in contract until prize claim
- No function to withdraw funds except through legitimate prize claims

### Known Limitations

1. **Rounding Loss**: Integer division may result in small amounts remaining in contract if prize pool doesn't divide evenly by team size

2. **Team Name Flexibility**: Team names limited to 32 ASCII characters

3. **Single Claim Per Team**: Teams can only claim once, but each member must claim individually (implementation quirk - only first claimant receives the full team share per the contract logic at line 174)

4. **No Refunds**: Entry fees are non-refundable once paid

5. **Owner Dependency**: Game progression requires owner intervention to start/end games

### Best Practices

- Always verify game is active before attempting to join
- Use unique team names for clear identification
- Contract owner should communicate game end time in advance
- Winning team members should claim prizes promptly
- Reset player data between games to enable re-participation
- Test all operations on testnet before mainnet deployment

### Audit Recommendations

Before production use, consider professional audit focusing on:
- Prize distribution logic (potential issue with single claim mechanism)
- STX transfer error handling
- Reentrancy scenarios
- Edge cases with team member counts
- Block height timing dependencies

## Game Flow

1. **Setup**: Owner deploys contract
2. **Start**: Owner calls `start-game`
3. **Join**: Players join with team names and entry fees
4. **Play**: Last player to join determines winning team
5. **End**: Owner calls `end-game` when round concludes
6. **Claim**: Winning team members call `claim-prize`
7. **Reset**: Players call `reset-player-data` for next round
8. **Repeat**: Owner starts new game

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-game-not-active | Game is not currently active |
| u102 | err-game-already-active | Game is already running |
| u103 | err-already-joined | Player already joined current game |
| u104 | err-team-not-found | Team has no registered members |
| u105 | err-insufficient-payment | Entry fee payment failed |
| u106 | err-game-not-ended | Game must end before prize claim |
| u107 | err-already-claimed | Prize already claimed for this team |
| u108 | err-not-team-member | Caller not member of winning team |

## Contributing

Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

[Specify your license here]

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security audits and testing before deploying to mainnet or handling significant value.
