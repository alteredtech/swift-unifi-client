import Foundation

public struct DNSPolicyPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let policies: [DNSPolicyOverview]

    internal init(from body: Operations.getDnsPolicyPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.policies = body.data.map { DNSPolicyOverview(from: $0) }
    }
}

public struct DNSPolicyOverview {
    public let type: String
    public let id: String
    public let enabled: Bool

    internal init(from item: Operations.getDnsPolicyPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.enabled = item.enabled
    }
}
