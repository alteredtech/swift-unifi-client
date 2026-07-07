import Foundation

public struct NetworkPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let networks: [NetworkOverview]

    internal init(from body: Operations.getNetworksOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.networks = body.data.map { NetworkOverview(from: $0) }
    }
}

public struct NetworkOverview {
    public let id: String
    public let name: String
    public let management: String

    internal init(from item: Operations.getNetworksOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.management = item.management
    }
}

public struct NetworkDetail {
    public let id: String
    public let name: String
    public let management: String
    public let enabled: Bool
    public let vlanId: Int32

    private init(id: String, name: String, management: String, enabled: Bool, vlanId: Int32) {
        self.id = id
        self.name = name
        self.management = management
        self.enabled = enabled
        self.vlanId = vlanId
    }

    internal init(from body: Operations.getNetworkDetails.Output.Ok.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, management: body.management, enabled: body.enabled, vlanId: body.vlanId)
    }

    internal init(from body: Operations.updateNetwork.Output.Ok.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, management: body.management, enabled: body.enabled, vlanId: body.vlanId)
    }

    internal init(from body: Operations.createNetwork.Output.Created.Body.jsonPayload) {
        self.init(id: body.id, name: body.name, management: body.management, enabled: body.enabled, vlanId: body.vlanId)
    }
}

public struct NetworkRequest {
    public let management: String
    public let name: String
    public let enabled: Bool
    public let vlanId: Int32

    public init(management: String, name: String, enabled: Bool, vlanId: Int32) {
        self.management = management
        self.name = name
        self.enabled = enabled
        self.vlanId = vlanId
    }
}

public struct NetworkReferencePage {
    public let items: [NetworkReferenceGroup]

    internal init(from body: Operations.getNetworkReferences.Output.Ok.Body.jsonPayload) {
        self.items = body.referenceResources.map { NetworkReferenceGroup(from: $0) }
    }
}

public struct NetworkReferenceGroup {
    public let resourceType: String
    public let referenceCount: Int32

    internal init(from item: Operations.getNetworkReferences.Output.Ok.Body.jsonPayload.referenceResourcesPayloadPayload) {
        self.resourceType = item.resourceType.rawValue
        self.referenceCount = item.referenceCount
    }
}
