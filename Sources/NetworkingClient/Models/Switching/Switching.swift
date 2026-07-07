import Foundation

// MARK: - Switch Stack detail

public struct SwitchStack {
    public let id: String
    public let name: String
    public let memberDeviceIds: [String]

    internal init(from body: Operations.getSwitchStack.Output.Ok.Body.jsonPayload) {
        self.id = body.id
        self.name = body.name
        self.memberDeviceIds = body.members.map { $0.deviceId }
    }
}

// MARK: - MC-LAG Domain detail

public struct MCLAGPeer {
    public let role: String
    public let deviceId: String
}

public struct MCLAGDomain {
    public let id: String
    public let name: String
    public let peers: [MCLAGPeer]

    internal init(from body: Operations.getMcLagDomain.Output.Ok.Body.jsonPayload) {
        self.id = body.id
        self.name = body.name
        self.peers = body.peers.map { MCLAGPeer(role: $0.role.rawValue, deviceId: $0.deviceId) }
    }
}

// MARK: - LAG detail

public struct LAG {
    public let type: String
    public let id: String
    public let memberDeviceIds: [String]

    internal init(from body: Operations.getLag.Output.Ok.Body.jsonPayload) {
        self.type = body._type
        self.id = body.id
        self.memberDeviceIds = body.members.map { $0.deviceId }
    }
}

// MARK: - Switch Stack page

public struct SwitchStackPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let stacks: [SwitchStackOverview]

    internal init(from body: Operations.getSwitchStackPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.stacks = body.data.map { SwitchStackOverview(from: $0) }
    }
}

public struct SwitchStackOverview {
    public let id: String
    public let name: String

    internal init(from item: Operations.getSwitchStackPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}

// MARK: - MC-LAG Domains

public struct MCLAGDomainPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let domains: [MCLAGDomainOverview]

    internal init(from body: Operations.getMcLagDomainPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.domains = body.data.map { MCLAGDomainOverview(from: $0) }
    }
}

public struct MCLAGDomainOverview {
    public let id: String
    public let name: String

    internal init(from item: Operations.getMcLagDomainPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}

// MARK: - LAGs

public struct LAGPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let lags: [LAGOverview]

    internal init(from body: Operations.getLagPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.lags = body.data.map { LAGOverview(from: $0) }
    }
}

public struct LAGOverview {
    public let type: String
    public let id: String

    internal init(from item: Operations.getLagPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
    }
}
