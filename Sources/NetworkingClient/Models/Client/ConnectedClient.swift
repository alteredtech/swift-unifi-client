import Foundation

public struct ConnectedClientPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let clients: [ConnectedClientOverview]

    internal init(from body: Operations.getConnectedClientOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.clients = body.data.map { ConnectedClientOverview(from: $0) }
    }
}

public struct ConnectedClientOverview {
    public let type: String
    public let id: String
    public let name: String

    internal init(from item: Operations.getConnectedClientOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
    }
}

public struct ConnectedClient {
    public let type: String
    public let id: String
    public let name: String
    public let connectedAt: Date?
    public let ipAddress: String?

    internal init(from body: Operations.getConnectedClientDetails.Output.Ok.Body.jsonPayload) {
        self.type = body._type
        self.id = body.id
        self.name = body.name
        self.connectedAt = body.connectedAt
        self.ipAddress = body.ipAddress
    }
}
