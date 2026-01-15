;; IoT Device Registry and Data Exchange Platform Contract
;; A decentralized system for registering Internet of Things devices, managing access permissions,
;; monetizing device data through subscription models, organizing devices into collaborative networks,
;; and tracking maintenance activities with built-in reputation mechanisms

(define-constant contract-owner tx-sender)

;; Error codes for operation failures
(define-constant ERR-UNAUTHORIZED-ACCESS (err u1001))
(define-constant ERR-DEVICE-NOT-FOUND (err u1002))
(define-constant ERR-DEVICE-ALREADY-EXISTS (err u1003))
(define-constant ERR-INVALID-PARAMETERS (err u1004))
(define-constant ERR-INSUFFICIENT-FUNDS (err u1005))
(define-constant ERR-DEVICE-OFFLINE (err u1006))
(define-constant ERR-ACCESS-DENIED (err u1007))
(define-constant ERR-DATA-NOT-FOUND (err u1008))
(define-constant ERR-INVALID-TIMESTAMP (err u1009))
(define-constant ERR-MAINTENANCE-MODE (err u1010))
(define-constant ERR-SUBSCRIPTION-EXPIRED (err u1011))
(define-constant ERR-UNSUPPORTED-TYPE (err u1012))
(define-constant ERR-STRING-TOO-LONG (err u1013))
(define-constant ERR-INVALID-ADDRESS (err u1014))
(define-constant ERR-INVALID-HASH-FORMAT (err u1015))

;; Device status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-INACTIVE u2)
(define-constant STATUS-MAINTENANCE u3)
(define-constant STATUS-OFFLINE u4)

;; Device classification types
(define-constant TYPE-SENSOR u1)
(define-constant TYPE-ACTUATOR u2)
(define-constant TYPE-GATEWAY u3)
(define-constant TYPE-HYBRID u4)

;; Permission levels
(define-constant PERMISSION-READ u1)
(define-constant PERMISSION-WRITE u2)
(define-constant PERMISSION-ADMIN u3)

;; String length constraints
(define-constant MAX-METADATA-LENGTH u500)
(define-constant MAX-FIRMWARE-LENGTH u20)
(define-constant MAX-DESCRIPTION-LENGTH u300)
(define-constant MAX-DATA-TYPE-LENGTH u50)
(define-constant MAX-MAINTENANCE-TYPE-LENGTH u100)
(define-constant MAX-NOTES-LENGTH u300)
(define-constant MAX-NAME-LENGTH u100)
(define-constant MAX-LOCATION-LENGTH u100)
(define-constant MAX-PRICE u1000000000)
(define-constant HASH-LENGTH u32)
(define-constant MAX-SENSOR-VALUE 2147483647)
(define-constant MIN-SENSOR-VALUE -2147483648)

;; Core device registry storing all registered IoT devices
(define-map devices
  { device-id: (string-ascii 64) }
  {
    owner: principal,
    device-type: uint,
    status: uint,
    location: (string-ascii 100),
    metadata: (string-ascii 500),
    last-heartbeat: uint,
    firmware: (string-ascii 20),
    data-price: uint,
    control-price: uint,
    reputation: uint,
    total-earnings: uint
  }
)

;; Timestamped telemetry records from devices
(define-map telemetry-records
  { device-id: (string-ascii 64), timestamp: uint }
  {
    content-hash: (buff 32),
    data-type: (string-ascii 50),
    sensor-value: (optional int),
    payload-size: uint,
    signature: (buff 32)
  }
)

;; Access control list for device permissions
(define-map access-permissions
  { device-id: (string-ascii 64), user: principal }
  {
    permission-level: uint,
    expires-at: uint,
    granted-by: principal,
    usage-count: uint
  }
)

;; Network registry for device collaborations
(define-map device-networks
  { network-id: (string-ascii 64) }
  {
    administrator: principal,
    name: (string-ascii 100),
    description: (string-ascii 300),
    member-count: uint,
    is-public: bool,
    membership-fee: uint
  }
)

;; Network membership tracking
(define-map network-memberships
  { network-id: (string-ascii 64), device-id: (string-ascii 64) }
  {
    joined-at: uint,
    role: uint,
    reputation: uint
  }
)

;; Data subscription records
(define-map subscriptions
  { subscriber: principal, device-id: (string-ascii 64) }
  {
    tier: uint,
    purchased-at: uint,
    expires-at: uint,
    amount-paid: uint,
    access-count: uint
  }
)

;; Maintenance activity logs
(define-map maintenance-records
  { device-id: (string-ascii 64), record-id: uint }
  {
    scheduled-by: principal,
    start-block: uint,
    completed-at: (optional uint),
    category: (string-ascii 100),
    notes: (string-ascii 300),
    cost: uint
  }
)

;; Platform state variables
(define-data-var total-devices uint u0)
(define-data-var total-networks uint u0)
(define-data-var platform-fee-bps uint u250)
(define-data-var next-maintenance-id uint u0)
(define-data-var system-paused bool false)

;; Validates string length constraints
(define-private (valid-string-length (text (string-ascii 500)) (max-len uint))
  (and (> (len text) u0) (<= (len text) max-len))
)

;; Validates buffer length for cryptographic data
(define-private (valid-buffer-length (buffer (buff 32)) (expected-len uint))
  (is-eq (len buffer) expected-len)
)

;; Validates price within platform limits
(define-private (valid-price (amount uint))
  (<= amount MAX-PRICE)
)

;; Validates principal address is not invalid
(define-private (valid-principal (address principal))
  (not (is-eq address 'SP000000000000000000002Q6VF78))
)

;; Validates metadata field
(define-private (valid-metadata (text (string-ascii 500)))
  (valid-string-length text MAX-METADATA-LENGTH)
)

;; Validates firmware version string
(define-private (valid-firmware (version (string-ascii 20)))
  (valid-string-length version MAX-FIRMWARE-LENGTH)
)

;; Validates description text
(define-private (valid-description (text (string-ascii 300)))
  (valid-string-length text MAX-DESCRIPTION-LENGTH)
)

;; Validates data type identifier
(define-private (valid-data-type (type-id (string-ascii 50)))
  (valid-string-length type-id MAX-DATA-TYPE-LENGTH)
)

;; Validates maintenance type
(define-private (valid-maintenance-type (type-name (string-ascii 100)))
  (valid-string-length type-name MAX-MAINTENANCE-TYPE-LENGTH)
)

;; Validates notes field
(define-private (valid-notes (text (string-ascii 300)))
  (valid-string-length text MAX-NOTES-LENGTH)
)

;; Validates name field
(define-private (valid-name (name (string-ascii 100)))
  (valid-string-length name MAX-NAME-LENGTH)
)

;; Validates location string
(define-private (valid-location (loc (string-ascii 100)))
  (valid-string-length loc MAX-LOCATION-LENGTH)
)

;; Validates cryptographic hash
(define-private (valid-hash (hash (buff 32)))
  (valid-buffer-length hash HASH-LENGTH)
)

;; Validates sensor reading range
(define-private (valid-sensor-reading (value (optional int)))
  (match value
    number (and (>= number MIN-SENSOR-VALUE) (<= number MAX-SENSOR-VALUE))
    true
  )
)

;; Checks if user is platform administrator
(define-private (is-admin (user principal))
  (is-eq user contract-owner)
)

;; Checks if user owns specified device
(define-private (owns-device (device-id (string-ascii 64)) (user principal))
  (match (map-get? devices { device-id: device-id })
    device-data (is-eq (get owner device-data) user)
    false
  )
)

;; Checks if device exists in registry
(define-private (device-exists (device-id (string-ascii 64)))
  (is-some (map-get? devices { device-id: device-id }))
)

;; Validates device type is supported
(define-private (valid-device-type (type-code uint))
  (and (>= type-code TYPE-SENSOR) (<= type-code TYPE-HYBRID))
)

;; Validates device status code
(define-private (valid-status (status-code uint))
  (and (>= status-code STATUS-ACTIVE) (<= status-code STATUS-OFFLINE))
)

;; Checks if user has required access level
(define-private (has-access 
  (device-id (string-ascii 64)) 
  (user principal) 
  (required-level uint))
  (match (map-get? access-permissions { device-id: device-id, user: user })
    permission (and 
      (>= (get permission-level permission) required-level)
      (> (get expires-at permission) block-height)
    )
    (owns-device device-id user)
  )
)

;; Calculates platform fee from transaction amount
(define-private (calculate-fee (amount uint))
  (/ (* amount (var-get platform-fee-bps)) u10000)
)

;; Updates device earnings counter
(define-private (update-earnings (device-id (string-ascii 64)) (amount uint))
  (match (map-get? devices { device-id: device-id })
    device-data 
    (begin
      (map-set devices 
        { device-id: device-id }
        (merge device-data { total-earnings: (+ (get total-earnings device-data) amount) })
      )
      true
    )
    false
  )
)

;; Verifies active subscription exists
(define-private (has-subscription (user principal) (device-id (string-ascii 64)))
  (match (map-get? subscriptions { subscriber: user, device-id: device-id })
    sub-data (> (get expires-at sub-data) block-height)
    false
  )
)

;; Registers new IoT device in the platform
(define-public (register-device 
  (device-id (string-ascii 64))
  (device-type uint)
  (location (string-ascii 100))
  (metadata (string-ascii 500))
  (firmware (string-ascii 20))
  (data-price uint)
  (control-price uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (device-exists device-id)) ERR-DEVICE-ALREADY-EXISTS)
    (asserts! (valid-device-type device-type) ERR-UNSUPPORTED-TYPE)
    (asserts! (> (len device-id) u0) ERR-INVALID-PARAMETERS)
    (asserts! (valid-location location) ERR-STRING-TOO-LONG)
    (asserts! (valid-metadata metadata) ERR-STRING-TOO-LONG)
    (asserts! (valid-firmware firmware) ERR-STRING-TOO-LONG)
    (asserts! (valid-price data-price) ERR-INVALID-PARAMETERS)
    (asserts! (valid-price control-price) ERR-INVALID-PARAMETERS)
    
    (map-set devices
      { device-id: device-id }
      {
        owner: tx-sender,
        device-type: device-type,
        status: STATUS-ACTIVE,
        location: location,
        metadata: metadata,
        last-heartbeat: block-height,
        firmware: firmware,
        data-price: data-price,
        control-price: control-price,
        reputation: u100,
        total-earnings: u0
      }
    )
    
    (var-set total-devices (+ (var-get total-devices) u1))
    (ok device-id)
  )
)

;; Updates device configuration settings
(define-public (update-device
  (device-id (string-ascii 64))
  (new-location (optional (string-ascii 100)))
  (new-metadata (optional (string-ascii 500)))
  (new-firmware (optional (string-ascii 20)))
  (new-data-price (optional uint))
  (new-control-price (optional uint)))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    
    (match new-location 
      loc (asserts! (valid-location loc) ERR-STRING-TOO-LONG)
      true)
    (match new-metadata 
      meta (asserts! (valid-metadata meta) ERR-STRING-TOO-LONG)
      true)
    (match new-firmware 
      fw (asserts! (valid-firmware fw) ERR-STRING-TOO-LONG)
      true)
    (match new-data-price 
      price (asserts! (valid-price price) ERR-INVALID-PARAMETERS)
      true)
    (match new-control-price 
      price (asserts! (valid-price price) ERR-INVALID-PARAMETERS)
      true)
    
    (match (map-get? devices { device-id: device-id })
      current-data
      (begin
        (map-set devices
          { device-id: device-id }
          (merge current-data {
            location: (default-to (get location current-data) new-location),
            metadata: (default-to (get metadata current-data) new-metadata),
            firmware: (default-to (get firmware current-data) new-firmware),
            data-price: (default-to (get data-price current-data) new-data-price),
            control-price: (default-to (get control-price current-data) new-control-price),
            last-heartbeat: block-height
          })
        )
        (ok true)
      )
      ERR-DEVICE-NOT-FOUND
    )
  )
)

;; Changes device operational status
(define-public (set-device-status (device-id (string-ascii 64)) (new-status uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (valid-status new-status) ERR-INVALID-PARAMETERS)
    
    (match (map-get? devices { device-id: device-id })
      current-data
      (begin
        (map-set devices
          { device-id: device-id }
          (merge current-data {
            status: new-status,
            last-heartbeat: block-height
          })
        )
        (ok true)
      )
      ERR-DEVICE-NOT-FOUND
    )
  )
)

;; Stores telemetry data from device
(define-public (submit-telemetry
  (device-id (string-ascii 64))
  (content-hash (buff 32))
  (data-type (string-ascii 50))
  (sensor-value (optional int))
  (payload-size uint)
  (signature (buff 32)))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (has-access device-id tx-sender PERMISSION-WRITE) ERR-ACCESS-DENIED)
    (asserts! (> payload-size u0) ERR-INVALID-PARAMETERS)
    (asserts! (valid-hash content-hash) ERR-INVALID-HASH-FORMAT)
    (asserts! (valid-data-type data-type) ERR-STRING-TOO-LONG)
    (asserts! (valid-sensor-reading sensor-value) ERR-INVALID-PARAMETERS)
    (asserts! (valid-hash signature) ERR-INVALID-HASH-FORMAT)
    
    (let ((device-data (unwrap! (map-get? devices { device-id: device-id }) ERR-DEVICE-NOT-FOUND)))
      (asserts! (is-eq (get status device-data) STATUS-ACTIVE) ERR-DEVICE-OFFLINE)
      
      (map-set telemetry-records
        { device-id: device-id, timestamp: block-height }
        {
          content-hash: content-hash,
          data-type: data-type,
          sensor-value: sensor-value,
          payload-size: payload-size,
          signature: signature
        }
      )
      
      (map-set devices
        { device-id: device-id }
        (merge device-data { last-heartbeat: block-height })
      )
      
      (ok block-height)
    )
  )
)

;; Purchases data access subscription
(define-public (purchase-subscription (device-id (string-ascii 64)) (duration uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (> duration u0) ERR-INVALID-PARAMETERS)
    
    (match (map-get? devices { device-id: device-id })
      device-data
      (let (
        (total-cost (* (get data-price device-data) duration))
        (platform-fee (calculate-fee total-cost))
        (owner-payment (- total-cost platform-fee))
      )
        (asserts! (>= (stx-get-balance tx-sender) total-cost) ERR-INSUFFICIENT-FUNDS)
        
        (try! (stx-transfer? owner-payment tx-sender (get owner device-data)))
        (try! (stx-transfer? platform-fee tx-sender contract-owner))
        
        (map-set access-permissions
          { device-id: device-id, user: tx-sender }
          {
            permission-level: PERMISSION-READ,
            expires-at: (+ block-height duration),
            granted-by: (get owner device-data),
            usage-count: u0
          }
        )
        
        (update-earnings device-id owner-payment)
        (ok true)
      )
      ERR-DEVICE-NOT-FOUND
    )
  )
)

;; Grants access permission to user
(define-public (grant-access
  (device-id (string-ascii 64))
  (user principal)
  (permission-level uint)
  (duration uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (and (>= permission-level PERMISSION-READ) (<= permission-level PERMISSION-ADMIN)) ERR-INVALID-PARAMETERS)
    (asserts! (> duration u0) ERR-INVALID-PARAMETERS)
    (asserts! (valid-principal user) ERR-INVALID-ADDRESS)
    
    (map-set access-permissions
      { device-id: device-id, user: user }
      {
        permission-level: permission-level,
        expires-at: (+ block-height duration),
        granted-by: tx-sender,
        usage-count: u0
      }
    )
    
    (ok true)
  )
)

;; Revokes user access permission
(define-public (revoke-access (device-id (string-ascii 64)) (user principal))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (valid-principal user) ERR-INVALID-ADDRESS)
    
    (map-delete access-permissions { device-id: device-id, user: user })
    (ok true)
  )
)

;; Creates new collaborative network
(define-public (create-network
  (network-id (string-ascii 64))
  (name (string-ascii 100))
  (description (string-ascii 300))
  (is-public bool)
  (membership-fee uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-none (map-get? device-networks { network-id: network-id })) ERR-DEVICE-ALREADY-EXISTS)
    (asserts! (> (len network-id) u0) ERR-INVALID-PARAMETERS)
    (asserts! (valid-name name) ERR-STRING-TOO-LONG)
    (asserts! (valid-description description) ERR-STRING-TOO-LONG)
    (asserts! (valid-price membership-fee) ERR-INVALID-PARAMETERS)
    
    (map-set device-networks
      { network-id: network-id }
      {
        administrator: tx-sender,
        name: name,
        description: description,
        member-count: u0,
        is-public: is-public,
        membership-fee: membership-fee
      }
    )
    
    (var-set total-networks (+ (var-get total-networks) u1))
    (ok network-id)
  )
)

;; Adds device to network
(define-public (join-network (network-id (string-ascii 64)) (device-id (string-ascii 64)))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> (len network-id) u0) ERR-INVALID-PARAMETERS)
    
    (match (map-get? device-networks { network-id: network-id })
      network-data
      (begin
        (asserts! (or (get is-public network-data) (is-eq tx-sender (get administrator network-data))) ERR-ACCESS-DENIED)
        
        (if (> (get membership-fee network-data) u0)
          (try! (stx-transfer? (get membership-fee network-data) tx-sender (get administrator network-data)))
          true
        )
        
        (map-set network-memberships
          { network-id: network-id, device-id: device-id }
          {
            joined-at: block-height,
            role: u1,
            reputation: u0
          }
        )
        
        (map-set device-networks
          { network-id: network-id }
          (merge network-data { member-count: (+ (get member-count network-data) u1) })
        )
        
        (ok true)
      )
      ERR-DEVICE-NOT-FOUND
    )
  )
)

;; Schedules maintenance activity
(define-public (schedule-maintenance
  (device-id (string-ascii 64))
  (start-block uint)
  (category (string-ascii 100))
  (notes (string-ascii 300))
  (estimated-cost uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> start-block block-height) ERR-INVALID-TIMESTAMP)
    (asserts! (valid-maintenance-type category) ERR-STRING-TOO-LONG)
    (asserts! (valid-notes notes) ERR-STRING-TOO-LONG)
    (asserts! (valid-price estimated-cost) ERR-INVALID-PARAMETERS)
    
    (let ((record-id (+ (var-get next-maintenance-id) u1)))
      (map-set maintenance-records
        { device-id: device-id, record-id: record-id }
        {
          scheduled-by: tx-sender,
          start-block: start-block,
          completed-at: none,
          category: category,
          notes: notes,
          cost: estimated-cost
        }
      )
      
      (var-set next-maintenance-id record-id)
      (ok record-id)
    )
  )
)

;; Completes maintenance activity
(define-public (complete-maintenance
  (device-id (string-ascii 64))
  (record-id uint)
  (actual-cost uint))
  (begin
    (asserts! (not (var-get system-paused)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (owns-device device-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (valid-price actual-cost) ERR-INVALID-PARAMETERS)
    (asserts! (> record-id u0) ERR-INVALID-PARAMETERS)
    
    (match (map-get? maintenance-records { device-id: device-id, record-id: record-id })
      maintenance-data
      (begin
        (asserts! (is-none (get completed-at maintenance-data)) ERR-INVALID-PARAMETERS)
        
        (map-set maintenance-records
          { device-id: device-id, record-id: record-id }
          (merge maintenance-data {
            completed-at: (some block-height),
            cost: actual-cost
          })
        )
        
        (try! (set-device-status device-id STATUS-ACTIVE))
        (ok true)
      )
      ERR-DATA-NOT-FOUND
    )
  )
)

;; Retrieves device information
(define-read-only (get-device (device-id (string-ascii 64)))
  (map-get? devices { device-id: device-id })
)

;; Retrieves telemetry record
(define-read-only (get-telemetry (device-id (string-ascii 64)) (timestamp uint))
  (map-get? telemetry-records { device-id: device-id, timestamp: timestamp })
)

;; Retrieves access permission
(define-read-only (get-permission (device-id (string-ascii 64)) (user principal))
  (map-get? access-permissions { device-id: device-id, user: user })
)

;; Retrieves network information
(define-read-only (get-network (network-id (string-ascii 64)))
  (map-get? device-networks { network-id: network-id })
)

;; Retrieves maintenance record
(define-read-only (get-maintenance (device-id (string-ascii 64)) (record-id uint))
  (map-get? maintenance-records { device-id: device-id, record-id: record-id })
)

;; Retrieves platform statistics
(define-read-only (get-stats)
  {
    total-devices: (var-get total-devices),
    total-networks: (var-get total-networks),
    fee-rate-bps: (var-get platform-fee-bps),
    system-paused: (var-get system-paused)
  }
)

;; Toggles system pause state
(define-public (toggle-pause)
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-paused (not (var-get system-paused)))
    (ok (var-get system-paused))
  )
)

;; Updates platform fee rate
(define-public (set-fee-rate (new-rate uint))
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= new-rate u1000) ERR-INVALID-PARAMETERS)
    (var-set platform-fee-bps new-rate)
    (ok new-rate)
  )
)

;; Admin override for device status
(define-public (admin-set-status (device-id (string-ascii 64)) (new-status uint))
  (begin
    (asserts! (is-admin tx-sender) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (device-exists device-id) ERR-DEVICE-NOT-FOUND)
    (asserts! (valid-status new-status) ERR-INVALID-PARAMETERS)
    
    (match (map-get? devices { device-id: device-id })
      device-data
      (begin
        (map-set devices
          { device-id: device-id }
          (merge device-data {
            status: new-status,
            last-heartbeat: block-height
          })
        )
        (ok true)
      )
      ERR-DEVICE-NOT-FOUND
    )
  )
)