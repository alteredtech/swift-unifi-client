import Foundation

// MARK: - Firewall Zones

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

// MARK: - Firewall Policies

public struct FirewallPolicyPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let policies: [FirewallPolicyOverview]

    internal init(from body: Operations.getFirewallPolicies.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.policies = body.data.map { FirewallPolicyOverview(from: $0) }
    }
}

public struct FirewallPolicyOverview {
    public let id: String
    public let name: String
    public let enabled: Bool
    public let description: String?
    public let index: Int32

    internal init(from item: Operations.getFirewallPolicies.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.enabled = item.enabled
        self.description = item.description
        self.index = item.index
    }
}
