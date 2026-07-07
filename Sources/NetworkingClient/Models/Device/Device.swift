import Foundation

// MARK: - Adopted devices

public struct AdoptedDevicePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let devices: [AdoptedDeviceOverview]

    internal init(from body: Operations.getAdoptedDeviceOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.devices = body.data.map { AdoptedDeviceOverview(from: $0) }
    }
}

public struct AdoptedDeviceOverview {
    public let id: String
    public let macAddress: String
    public let ipAddress: String
    public let name: String
    public let model: String
    public let state: String
    public let supported: Bool
    public let firmwareVersion: String?
    public let firmwareUpdatable: Bool

    internal init(from item: Operations.getAdoptedDeviceOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.macAddress = item.macAddress
        self.ipAddress = item.ipAddress
        self.name = item.name
        self.model = item.model
        self.state = item.state.rawValue
        self.supported = item.supported
        self.firmwareVersion = item.firmwareVersion
        self.firmwareUpdatable = item.firmwareUpdatable
    }
}

public struct AdoptedDevice {
    public let id: String?
    public let macAddress: String?
    public let ipAddress: String?
    public let name: String?
    public let model: String?
    public let supported: Bool?
    public let state: String?
    public let firmwareVersion: String?
    public let firmwareUpdatable: Bool?
    public let adoptedAt: Date?
    public let provisionedAt: Date?
    public let configurationId: String?

    private init(
        id: String?, macAddress: String?, ipAddress: String?, name: String?, model: String?,
        supported: Bool?, state: String?, firmwareVersion: String?, firmwareUpdatable: Bool?,
        adoptedAt: Date?, provisionedAt: Date?, configurationId: String?
    ) {
        self.id = id
        self.macAddress = macAddress
        self.ipAddress = ipAddress
        self.name = name
        self.model = model
        self.supported = supported
        self.state = state
        self.firmwareVersion = firmwareVersion
        self.firmwareUpdatable = firmwareUpdatable
        self.adoptedAt = adoptedAt
        self.provisionedAt = provisionedAt
        self.configurationId = configurationId
    }

    internal init(from body: Operations.getAdoptedDeviceDetails.Output.Ok.Body.jsonPayload) {
        self.init(
            id: body.id, macAddress: body.macAddress, ipAddress: body.ipAddress,
            name: body.name, model: body.model, supported: body.supported,
            state: body.state.rawValue, firmwareVersion: body.firmwareVersion,
            firmwareUpdatable: body.firmwareUpdatable, adoptedAt: body.adoptedAt,
            provisionedAt: body.provisionedAt, configurationId: body.configurationId
        )
    }

    internal init(from body: Operations.adoptDevice.Output.Ok.Body.jsonPayload) {
        self.init(
            id: body.id, macAddress: body.macAddress, ipAddress: body.ipAddress,
            name: body.name, model: body.model, supported: body.supported,
            state: body.state.rawValue, firmwareVersion: body.firmwareVersion,
            firmwareUpdatable: body.firmwareUpdatable, adoptedAt: body.adoptedAt,
            provisionedAt: body.provisionedAt, configurationId: body.configurationId
        )
    }
}

// MARK: - Device Statistics

public struct DeviceUplinkStatistics {
    public let txRateBps: Int64?
    public let rxRateBps: Int64?

    internal init(from body: Operations.getAdoptedDeviceLatestStatistics.Output.Ok.Body.jsonPayload.uplinkPayload) {
        self.txRateBps = body.txRateBps
        self.rxRateBps = body.rxRateBps
    }
}

public struct DeviceStatistics {
    public let uptimeSec: Int64?
    public let cpuUtilizationPct: Double?
    public let memoryUtilizationPct: Double?
    public let uplink: DeviceUplinkStatistics?

    internal init(from body: Operations.getAdoptedDeviceLatestStatistics.Output.Ok.Body.jsonPayload) {
        self.uptimeSec = body.uptimeSec
        self.cpuUtilizationPct = body.cpuUtilizationPct
        self.memoryUtilizationPct = body.memoryUtilizationPct
        self.uplink = body.uplink.map { DeviceUplinkStatistics(from: $0) }
    }
}

// MARK: - Pending devices

public struct PendingDevicePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let devices: [PendingDevice]

    internal init(from body: Operations.getPendingDevicePage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.devices = body.data.map { PendingDevice(from: $0) }
    }
}

public struct PendingDevice {
    public let macAddress: String
    public let ipAddress: String
    public let model: String
    public let state: String
    public let supported: Bool

    internal init(from item: Operations.getPendingDevicePage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.macAddress = item.macAddress
        self.ipAddress = item.ipAddress
        self.model = item.model
        self.state = item.state.rawValue
        self.supported = item.supported
    }
}

// MARK: - Device tags

public struct DeviceTagPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let tags: [DeviceTag]

    internal init(from body: Operations.getDeviceTagPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.tags = body.data.map { DeviceTag(from: $0) }
    }
}

public struct DeviceTag {
    public let id: String
    public let name: String
    public let deviceIds: [String]

    internal init(from item: Operations.getDeviceTagPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.deviceIds = item.deviceIds
    }
}
