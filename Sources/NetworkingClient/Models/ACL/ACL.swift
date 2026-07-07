import Foundation

public struct ACLRulePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let rules: [ACLRuleOverview]

    internal init(from body: Operations.getAclRulePage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.rules = body.data.map { ACLRuleOverview(from: $0) }
    }
}

public struct ACLRuleOverview {
    public let type: String
    public let id: String
    public let name: String
    public let enabled: Bool
    public let description: String?

    internal init(from item: Operations.getAclRulePage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
        self.enabled = item.enabled
        self.description = item.description
    }
}
