import Foundation

public struct WifiBroadcastPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let broadcasts: [WifiBroadcastOverview]

    internal init(from body: Operations.getWifiBroadcastPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.broadcasts = body.data.map { WifiBroadcastOverview(from: $0) }
    }
}

public struct WifiBroadcastOverview {
    public let type: String
    public let id: String
    public let name: String
    public let enabled: Bool

    internal init(from item: Operations.getWifiBroadcastPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
        self.enabled = item.enabled
    }
}

public struct WifiBroadcast {
    public let type: String
    public let id: String
    public let name: String
    public let enabled: Bool

    private init(type: String, id: String, name: String, enabled: Bool) {
        self.type = type
        self.id = id
        self.name = name
        self.enabled = enabled
    }

    internal init(from body: Operations.getWifiBroadcastDetails.Output.Ok.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name, enabled: body.enabled)
    }

    internal init(from body: Operations.updateWifiBroadcast.Output.Ok.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name, enabled: body.enabled)
    }

    internal init(from body: Operations.createWifiBroadcast.Output.Created.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name, enabled: body.enabled)
    }
}

public struct WifiBroadcastRequest {
    public let type: String
    public let name: String
    public let enabled: Bool
    public let securityConfigurationType: String
    public let multicastToUnicastConversionEnabled: Bool
    public let clientIsolationEnabled: Bool
    public let hideName: Bool
    public let uapsdEnabled: Bool

    public init(
        type: String,
        name: String,
        enabled: Bool,
        securityConfigurationType: String,
        multicastToUnicastConversionEnabled: Bool = false,
        clientIsolationEnabled: Bool = false,
        hideName: Bool = false,
        uapsdEnabled: Bool = false
    ) {
        self.type = type
        self.name = name
        self.enabled = enabled
        self.securityConfigurationType = securityConfigurationType
        self.multicastToUnicastConversionEnabled = multicastToUnicastConversionEnabled
        self.clientIsolationEnabled = clientIsolationEnabled
        self.hideName = hideName
        self.uapsdEnabled = uapsdEnabled
    }
}
