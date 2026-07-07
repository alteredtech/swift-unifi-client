import Foundation

public struct RADIUSProfilePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let profiles: [RADIUSProfileOverview]

    internal init(from body: Operations.getRadiusProfileOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.profiles = body.data.map { RADIUSProfileOverview(from: $0) }
    }
}

public struct RADIUSProfileOverview {
    public let id: String
    public let name: String

    internal init(from item: Operations.getRadiusProfileOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}
