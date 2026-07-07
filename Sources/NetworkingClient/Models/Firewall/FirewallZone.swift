import Foundation

// MARK: - Firewall Zone detail + request

public struct FirewallZone {
    public let id: String
    public let name: String
    public let networkIds: [String]

    private init(id: String, name: String, networkIds: [String]) {
        self.id = id
        self.name = name
        self.networkIds = networkIds
    }

    internal init(from body: Operations.getFirewallZone.Output.Ok.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, networkIds: body.networkIds)
    }

    internal init(from body: Operations.updateFirewallZone.Output.Ok.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, networkIds: body.networkIds)
    }

    internal init(from body: Operations.createFirewallZone.Output.Created.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, networkIds: body.networkIds)
    }
}

public struct FirewallZoneRequest {
    public let name: String
    public let networkIds: [String]

    public init(name: String, networkIds: [String]) {
        self.name = name
        self.networkIds = networkIds
    }
}

// MARK: - Firewall Zone page

public struct FirewallZonePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let zones: [FirewallZoneOverview]

    internal init(from body: Operations.getFirewallZones.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.zones = body.data.map { FirewallZoneOverview(from: $0) }
    }
}

public struct FirewallZoneOverview {
    public let id: String
    public let name: String
    public let networkIds: [String]

    internal init(from item: Operations.getFirewallZones.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.networkIds = item.networkIds
    }
}
