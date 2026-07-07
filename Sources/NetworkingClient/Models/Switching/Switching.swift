import Foundation

// MARK: - Switch Stacks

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
