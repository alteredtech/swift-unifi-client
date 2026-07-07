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

    internal init(from body: Operations.getAdoptedDeviceDetails.Output.Ok.Body.jsonPayload) {
        self.id = body.id
        self.macAddress = body.macAddress
        self.ipAddress = body.ipAddress
        self.name = body.name
        self.model = body.model
        self.supported = body.supported
        self.state = body.state.rawValue
        self.firmwareVersion = body.firmwareVersion
        self.firmwareUpdatable = body.firmwareUpdatable
        self.adoptedAt = body.adoptedAt
        self.provisionedAt = body.provisionedAt
        self.configurationId = body.configurationId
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
