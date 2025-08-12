# Community Event Hub

A trustless blockchain-based platform for community event management built on the Stacks blockchain. This smart contract enables transparent event creation, automated participant registration, decentralized payment processing, and real-time capacity tracking with complete community autonomy.

## Features

### Core Capabilities
- **Trustless Event Creation**: Create events with comprehensive validation and lifecycle management
- **Automated Registration**: Smart capacity controls with real-time availability tracking
- **Integrated Payments**: Micropayment system for event fees with automatic transfers
- **Real-time Analytics**: Live attendance monitoring and event statistics
- **Decentralized Administration**: Event organizer permissions with full autonomy
- **Community Discovery**: Platform-wide event visibility and participation

### Key Benefits
- **Transparency**: All event data stored on-chain and publicly verifiable
- **Trustless**: No intermediaries required for event management or payments
- **Automated**: Smart contract handles registration limits and fee collection
- **Secure**: Built-in validation prevents common registration issues
- **Scalable**: Supports up to 1,000 participants per event

## Smart Contract Architecture

### Data Structures

**Event Storage**
```clarity
community-event-details: {
    event-creator: principal,
    event-title: string-ascii,
    event-summary: string-ascii,
    venue-address: string-ascii,
    scheduled-time: uint,
    participant-limit: uint,
    registration-fee-micro-stx: uint,
    event-status-active: bool
}
```

**Registration Tracking**
- Attendee registration records with event ID and user principal mapping
- Real-time participant count tracking per event
- Global event counter for unique identification

### System Limits
- Minimum event capacity: 1 participant
- Maximum event capacity: 1,000 participants
- Event title: 100 characters maximum
- Event description: 500 characters maximum
- Venue address: 200 characters maximum

## Public Functions

### Event Management

**establish-community-event**
```clarity
(establish-community-event 
    event-title 
    event-summary 
    venue-address 
    scheduled-time 
    participant-limit 
    registration-fee-micro-stx)
```
Creates a new community event with comprehensive validation. Returns unique event ID.

**modify-event-details**
```clarity
(modify-event-details 
    target-event-id 
    updated-title 
    updated-summary 
    updated-venue 
    updated-schedule 
    updated-capacity 
    updated-fee)
```
Modifies existing event parameters. Only accessible by event creator.

**suspend-event-registration / resume-event-registration**
```clarity
(suspend-event-registration target-event-id)
(resume-event-registration target-event-id)
```
Controls event registration availability. Creator-only functions.

### Participant Registration

**join-community-event**
```clarity
(join-community-event target-event-id)
```
Enrolls participant in event with automatic payment processing if fees apply.

**leave-community-event**
```clarity
(leave-community-event target-event-id)
```
Removes participant from event registration. Note: Refunds not automatically processed.

## Read-Only Functions

### Event Queries

**query-event-information**
- Retrieves comprehensive event details by ID

**check-participant-enrollment**
- Verifies if specific user is registered for event

**query-enrollment-count**
- Returns current number of registered participants

**verify-event-creator**
- Confirms event creator permissions for given user

**query-registration-status**
- Checks if event registration is currently active

**confirm-event-exists**
- Validates event existence by ID

**query-remaining-capacity**
- Calculates available spots remaining

**query-platform-event-total**
- Returns total number of events created on platform

**generate-event-analytics**
- Provides comprehensive event statistics including enrollment status and capacity utilization

## Error Handling

The contract includes comprehensive error handling with specific error codes:

- `ERR-EVENT-NOT-FOUND (u100)`: Event does not exist
- `ERR-UNAUTHORIZED-ACCESS (u101)`: User lacks required permissions
- `ERR-CAPACITY-EXCEEDED (u103)`: Event has reached maximum capacity
- `ERR-ALREADY-REGISTERED (u104)`: User already registered for event
- `ERR-PAYMENT-FAILED (u105)`: Fee payment transaction failed
- `ERR-EVENT-INACTIVE (u106)`: Registration currently suspended
- `ERR-INVALID-*` (u107-u113): Various input validation failures
- `ERR-NOT-REGISTERED (u114)`: User not currently registered for event

## Usage Examples

### Creating an Event
```clarity
(establish-community-event 
    "Community Blockchain Meetup"
    "Learn about Stacks and smart contracts with local developers"
    "Downtown Community Center, 123 Main St"
    u1703980800  ;; Future timestamp
    u50          ;; 50 person limit
    u1000000)    ;; 1 STX fee in micro-STX
```

### Joining an Event
```clarity
(join-community-event u1)  ;; Join event with ID 1
```

### Checking Event Details
```clarity
(query-event-information u1)      ;; Get event details
(query-enrollment-count u1)       ;; Check registration count
(query-remaining-capacity u1)     ;; See available spots
```

## Security Considerations

- **Timestamp Validation**: Events must be scheduled in the future
- **Capacity Management**: Automatic enforcement of participant limits
- **Payment Security**: Atomic payment processing with built-in failure handling
- **Access Control**: Creator-only functions for event management
- **Input Validation**: Comprehensive checks on all user inputs

## Limitations

- **No Automatic Refunds**: Participants leaving events do not receive automatic refunds
- **No Event Cancellation**: Events cannot be deleted, only suspended
- **Static Fee Structure**: Registration fees cannot be changed after participants join
- **No Partial Payments**: Full fee payment required for registration