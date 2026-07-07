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

public struct ACLRule {
    public let type: String
    public let id: String
    public let enabled: Bool
    public let name: String
    public let description: String?
    public let action: String
    public let index: Int32

    private init(type: String, id: String, enabled: Bool, name: String, description: String?, action: String, index: Int32) {
        self.type = type
        self.id = id
        self.enabled = enabled
        self.name = name
        self.description = description
        self.action = action
        self.index = index
    }

    internal init(from body: Operations.getAclRule.Output.Ok.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, enabled: body.enabled, name: body.name,
                  description: body.description, action: body.action.rawValue, index: body.index)
    }

    internal init(from body: Operations.updateAclRule.Output.Ok.Body.jsonPayload) {
        self.init(type: "", id: body.id, enabled: body.enabled, name: body.name,
                  description: body.description, action: body.action.rawValue, index: body.index)
    }

    internal init(from body: Operations.createAclRule.Output.Created.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, enabled: body.enabled, name: body.name,
                  description: body.description, action: body.action.rawValue, index: body.index)
    }
}

public struct ACLRuleRequest {
    public let type: String
    public let enabled: Bool
    public let name: String
    public let description: String?
    public let action: String

    public init(type: String, enabled: Bool, name: String, description: String? = nil, action: String) {
        self.type = type
        self.enabled = enabled
        self.name = name
        self.description = description
        self.action = action
    }
}

public struct ACLRuleOrdering {
    public let orderedIds: [String]

    private init(orderedIds: [String]) {
        self.orderedIds = orderedIds
    }

    internal init(from body: Operations.getAclRuleOrdering.Output.Ok.Body.jsonPayload) {
        self.init(orderedIds: body.orderedAclRuleIds)
    }

    internal init(from body: Operations.updateAclRuleOrdering.Output.Ok.Body.jsonPayload) {
        self.init(orderedIds: body.orderedAclRuleIds)
    }
}

public struct ACLRuleOrderingRequest {
    public let orderedIds: [String]

    public init(orderedIds: [String]) {
        self.orderedIds = orderedIds
    }
}
