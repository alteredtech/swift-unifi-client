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
