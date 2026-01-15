# IoT Device Registry and Data Exchange Platform Contract

A decentralized smart contract system built on Stacks blockchain for registering Internet of Things devices, managing access permissions, monetizing device data through subscription models, organizing devices into collaborative networks, and tracking maintenance activities with built-in reputation mechanisms.

## Overview

This platform provides a comprehensive solution for IoT device management on the blockchain, enabling device owners to register their devices, monetize data streams, control access permissions, and participate in collaborative device networks. The contract supports various device types including sensors, actuators, gateways, and hybrid devices.

## Features

### Device Management
- Register and configure IoT devices with detailed metadata
- Support for multiple device types: sensors, actuators, gateways, and hybrid devices
- Real-time device status tracking (active, inactive, maintenance, offline)
- Firmware version management
- Location and metadata updates
- Heartbeat monitoring for device availability

### Data Monetization
- Configurable pricing for data access and device control
- Subscription-based access model with customizable durations
- Automatic payment distribution with platform fee handling
- Telemetry data storage with cryptographic signatures
- Revenue tracking per device

### Access Control
- Granular permission system with three levels: read, write, and admin
- Time-based access expiration
- Owner-controlled permission grants and revocations
- Usage tracking for access permissions

### Device Networks
- Create collaborative networks of devices
- Public and private network options
- Membership fee support
- Network administrator roles
- Reputation tracking within networks

### Maintenance Management
- Schedule maintenance activities with cost estimates
- Track maintenance completion and actual costs
- Automatic device status management during maintenance
- Maintenance history logging

## Constants

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS (u1001)`: User lacks required permissions
- `ERR-DEVICE-NOT-FOUND (u1002)`: Device does not exist in registry
- `ERR-DEVICE-ALREADY-EXISTS (u1003)`: Device ID already registered
- `ERR-INVALID-PARAMETERS (u1004)`: Invalid input parameters
- `ERR-INSUFFICIENT-FUNDS (u1005)`: Insufficient STX balance
- `ERR-DEVICE-OFFLINE (u1006)`: Device is not active
- `ERR-ACCESS-DENIED (u1007)`: Access permission denied
- `ERR-DATA-NOT-FOUND (u1008)`: Requested data not found
- `ERR-INVALID-TIMESTAMP (u1009)`: Invalid timestamp value
- `ERR-MAINTENANCE-MODE (u1010)`: Device in maintenance mode
- `ERR-SUBSCRIPTION-EXPIRED (u1011)`: Subscription has expired
- `ERR-UNSUPPORTED-TYPE (u1012)`: Unsupported device type
- `ERR-STRING-TOO-LONG (u1013)`: String exceeds maximum length
- `ERR-INVALID-ADDRESS (u1014)`: Invalid principal address
- `ERR-INVALID-HASH-FORMAT (u1015)`: Invalid hash format

### Device Types
- `TYPE-SENSOR (u1)`: Sensor devices
- `TYPE-ACTUATOR (u2)`: Actuator devices
- `TYPE-GATEWAY (u3)`: Gateway devices
- `TYPE-HYBRID (u4)`: Hybrid devices

### Device Status
- `STATUS-ACTIVE (u1)`: Device is operational
- `STATUS-INACTIVE (u2)`: Device is inactive
- `STATUS-MAINTENANCE (u3)`: Device under maintenance
- `STATUS-OFFLINE (u4)`: Device is offline

### Permission Levels
- `PERMISSION-READ (u1)`: Read-only access
- `PERMISSION-WRITE (u2)`: Write access for telemetry
- `PERMISSION-ADMIN (u3)`: Administrative access

## Public Functions

### register-device
Registers a new IoT device in the platform.

Parameters:
- `device-id`: Unique device identifier (string-ascii 64)
- `device-type`: Device type code (uint)
- `location`: Physical location (string-ascii 100)
- `metadata`: Device metadata (string-ascii 500)
- `firmware`: Firmware version (string-ascii 20)
- `data-price`: Price per block for data access (uint)
- `control-price`: Price per block for control access (uint)

Returns: Device ID on success

### update-device
Updates device configuration settings.

Parameters:
- `device-id`: Device identifier
- `new-location`: Optional new location
- `new-metadata`: Optional new metadata
- `new-firmware`: Optional new firmware version
- `new-data-price`: Optional new data price
- `new-control-price`: Optional new control price

Returns: Boolean success indicator

### set-device-status
Changes the operational status of a device.

Parameters:
- `device-id`: Device identifier
- `new-status`: New status code

Returns: Boolean success indicator

### submit-telemetry
Stores telemetry data from a device.

Parameters:
- `device-id`: Device identifier
- `content-hash`: Hash of telemetry content (buff 32)
- `data-type`: Type of data being submitted (string-ascii 50)
- `sensor-value`: Optional sensor reading (int)
- `payload-size`: Size of payload in bytes (uint)
- `signature`: Cryptographic signature (buff 32)

Returns: Block height timestamp

### purchase-subscription
Purchases data access subscription for a device.

Parameters:
- `device-id`: Device identifier
- `duration`: Subscription duration in blocks (uint)

Returns: Boolean success indicator

### grant-access
Grants access permission to a user.

Parameters:
- `device-id`: Device identifier
- `user`: Principal to grant access
- `permission-level`: Access level to grant
- `duration`: Permission duration in blocks

Returns: Boolean success indicator

### revoke-access
Revokes user access permission.

Parameters:
- `device-id`: Device identifier
- `user`: Principal to revoke access from

Returns: Boolean success indicator

### create-network
Creates a new collaborative device network.

Parameters:
- `network-id`: Unique network identifier (string-ascii 64)
- `name`: Network name (string-ascii 100)
- `description`: Network description (string-ascii 300)
- `is-public`: Whether network is publicly joinable (bool)
- `membership-fee`: Fee to join network (uint)

Returns: Network ID on success

### join-network
Adds a device to a network.

Parameters:
- `network-id`: Network identifier
- `device-id`: Device identifier

Returns: Boolean success indicator

### schedule-maintenance
Schedules a maintenance activity.

Parameters:
- `device-id`: Device identifier
- `start-block`: Block height when maintenance starts
- `category`: Maintenance category (string-ascii 100)
- `notes`: Maintenance notes (string-ascii 300)
- `estimated-cost`: Estimated cost in STX (uint)

Returns: Maintenance record ID

### complete-maintenance
Marks a maintenance activity as completed.

Parameters:
- `device-id`: Device identifier
- `record-id`: Maintenance record ID
- `actual-cost`: Actual cost incurred (uint)

Returns: Boolean success indicator

## Read-Only Functions

### get-device
Retrieves device information.

Parameters:
- `device-id`: Device identifier

Returns: Device data or none

### get-telemetry
Retrieves telemetry record.

Parameters:
- `device-id`: Device identifier
- `timestamp`: Block height timestamp

Returns: Telemetry data or none

### get-permission
Retrieves access permission details.

Parameters:
- `device-id`: Device identifier
- `user`: User principal

Returns: Permission data or none

### get-network
Retrieves network information.

Parameters:
- `network-id`: Network identifier

Returns: Network data or none

### get-maintenance
Retrieves maintenance record.

Parameters:
- `device-id`: Device identifier
- `record-id`: Maintenance record ID

Returns: Maintenance data or none

### get-stats
Retrieves platform statistics.

Returns: Object containing total devices, networks, fee rate, and pause status

## Administrative Functions

### toggle-pause
Toggles the system pause state. Only callable by contract owner.

Returns: Current pause state

### set-fee-rate
Updates the platform fee rate. Only callable by contract owner.

Parameters:
- `new-rate`: New fee rate in basis points (max 1000 = 10%)

Returns: New fee rate

### admin-set-status
Administrative override for device status. Only callable by contract owner.

Parameters:
- `device-id`: Device identifier
- `new-status`: New status code

Returns: Boolean success indicator

## Platform Economics

The platform charges a fee on all subscription purchases, calculated in basis points (1 basis point = 0.01%). The default fee is 250 basis points (2.5%). Revenue is split between the device owner and the platform contract owner.

Payment flow for subscriptions:
1. User pays total cost (data-price * duration)
2. Platform fee is calculated and transferred to contract owner
3. Remaining amount is transferred to device owner
4. Device earnings counter is updated

## Security Considerations

- All device operations require ownership verification
- Access permissions expire automatically after specified duration
- Cryptographic signatures required for telemetry submissions
- Input validation on all string lengths and numeric ranges
- Principal address validation prevents invalid addresses
- System pause functionality for emergency situations

## Usage Limits

- Device ID: 64 characters
- Metadata: 500 characters
- Firmware version: 20 characters
- Description: 300 characters
- Data type: 50 characters
- Maintenance type: 100 characters
- Notes: 300 characters
- Name: 100 characters
- Location: 100 characters
- Hash length: 32 bytes
- Maximum price: 1,000,000,000 microSTX
- Sensor value range: -2,147,483,648 to 2,147,483,647