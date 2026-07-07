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

public struct TrafficMatchingList {
    public let type: String
    public let id: String
    public let name: String

    private init(type: String, id: String, name: String) {
        self.type = type
        self.id = id
        self.name = name
    }

    internal init(from body: Operations.getTrafficMatchingList.Output.Ok.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name)
    }

    internal init(from body: Operations.updateTrafficMatchingList.Output.Ok.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name)
    }

    internal init(from body: Operations.createTrafficMatchingList.Output.Created.Body.jsonPayload) {
        self.init(type: body._type, id: body.id, name: body.name)
    }
}

public struct TrafficMatchingListRequest {
    public let type: String
    public let name: String

    public init(type: String, name: String) {
        self.type = type
        self.name = name
    }
}
