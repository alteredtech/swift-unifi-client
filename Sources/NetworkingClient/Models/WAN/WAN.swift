import Foundation

public struct WANPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let wans: [WANOverview]

    internal init(from body: Operations.getWansOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.wans = body.data.map { WANOverview(from: $0) }
    }
}

public struct WANOverview {
    public let id: String
    public let name: String

    internal init(from item: Operations.getWansOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}
