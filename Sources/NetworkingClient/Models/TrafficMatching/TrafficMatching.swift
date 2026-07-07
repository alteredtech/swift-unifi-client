import Foundation

public struct TrafficMatchingListPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let lists: [TrafficMatchingListOverview]

    internal init(from body: Operations.getTrafficMatchingLists.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.lists = body.data.map { TrafficMatchingListOverview(from: $0) }
    }
}

public struct TrafficMatchingListOverview {
    public let type: String
    public let id: String
    public let name: String

    internal init(from item: Operations.getTrafficMatchingLists.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
    }
}
