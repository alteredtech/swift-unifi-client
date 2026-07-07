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

// MARK: - Firewall Policy detail + request

public struct FirewallPolicy {
    public let id: String
    public let enabled: Bool
    public let name: String
    public let description: String?
    public let index: Int32
    public let actionType: String
    public let sourceZoneId: String
    public let destinationZoneId: String
    public let ipVersion: String
    public let loggingEnabled: Bool

    private init(
        id: String, enabled: Bool, name: String, description: String?, index: Int32,
        actionType: String, sourceZoneId: String, destinationZoneId: String,
        ipVersion: String, loggingEnabled: Bool
    ) {
        self.id = id
        self.enabled = enabled
        self.name = name
        self.description = description
        self.index = index
        self.actionType = actionType
        self.sourceZoneId = sourceZoneId
        self.destinationZoneId = destinationZoneId
        self.ipVersion = ipVersion
        self.loggingEnabled = loggingEnabled
    }

    internal init(from body: Operations.getFirewallPolicy.Output.Ok.Body.jsonPayload) {
        self.init(
            id: body.id, enabled: body.enabled, name: body.name, description: body.description,
            index: body.index, actionType: body.action._type, sourceZoneId: body.source.zoneId,
            destinationZoneId: body.destination.zoneId, ipVersion: body.ipProtocolScope.ipVersion,
            loggingEnabled: body.loggingEnabled
        )
    }

    internal init(from body: Operations.patchFirewallPolicy.Output.Ok.Body.jsonPayload) {
        self.init(
            id: body.id, enabled: body.enabled, name: body.name, description: body.description,
            index: body.index, actionType: body.action._type, sourceZoneId: body.source.zoneId,
            destinationZoneId: body.destination.zoneId, ipVersion: body.ipProtocolScope.ipVersion,
            loggingEnabled: body.loggingEnabled
        )
    }

    internal init(from body: Operations.updateFirewallPolicy.Output.Ok.Body.jsonPayload) {
        self.init(
            id: body.id, enabled: body.enabled, name: body.name, description: body.description,
            index: body.index, actionType: body.action._type, sourceZoneId: body.source.zoneId,
            destinationZoneId: body.destination.zoneId, ipVersion: body.ipProtocolScope.ipVersion,
            loggingEnabled: body.loggingEnabled
        )
    }

    internal init(from body: Operations.createFirewallPolicy.Output.Created.Body.jsonPayload) {
        self.init(
            id: body.id, enabled: body.enabled, name: body.name, description: body.description,
            index: body.index, actionType: body.action._type, sourceZoneId: body.source.zoneId,
            destinationZoneId: body.destination.zoneId, ipVersion: body.ipProtocolScope.ipVersion,
            loggingEnabled: body.loggingEnabled
        )
    }
}

public struct FirewallPolicyRequest {
    public let enabled: Bool
    public let name: String
    public let description: String?
    public let actionType: String
    public let sourceZoneId: String
    public let destinationZoneId: String
    public let ipVersion: String
    public let loggingEnabled: Bool

    public init(
        enabled: Bool,
        name: String,
        description: String? = nil,
        actionType: String,
        sourceZoneId: String,
        destinationZoneId: String,
        ipVersion: String,
        loggingEnabled: Bool
    ) {
        self.enabled = enabled
        self.name = name
        self.description = description
        self.actionType = actionType
        self.sourceZoneId = sourceZoneId
        self.destinationZoneId = destinationZoneId
        self.ipVersion = ipVersion
        self.loggingEnabled = loggingEnabled
    }
}

// MARK: - Firewall Policy Ordering

public struct FirewallPolicyOrdering {
    public let beforeSystemDefined: [String]
    public let afterSystemDefined: [String]

    private init(beforeSystemDefined: [String], afterSystemDefined: [String]) {
        self.beforeSystemDefined = beforeSystemDefined
        self.afterSystemDefined = afterSystemDefined
    }

    internal init(from body: Operations.getFirewallPolicyOrdering.Output.Ok.Body.jsonPayload) {
        self.init(
            beforeSystemDefined: body.orderedFirewallPolicyIds.beforeSystemDefined,
            afterSystemDefined: body.orderedFirewallPolicyIds.afterSystemDefined
        )
    }

    internal init(from body: Operations.updateFirewallPolicyOrdering.Output.Ok.Body.jsonPayload) {
        self.init(
            beforeSystemDefined: body.orderedFirewallPolicyIds.beforeSystemDefined,
            afterSystemDefined: body.orderedFirewallPolicyIds.afterSystemDefined
        )
    }
}

public struct FirewallPolicyOrderingRequest {
    public let beforeSystemDefined: [String]
    public let afterSystemDefined: [String]

    public init(beforeSystemDefined: [String], afterSystemDefined: [String]) {
        self.beforeSystemDefined = beforeSystemDefined
        self.afterSystemDefined = afterSystemDefined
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
