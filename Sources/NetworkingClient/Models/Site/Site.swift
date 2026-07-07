import Foundation

public struct SitePage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let sites: [NetworkSite]

    internal init(from body: Operations.getSiteOverviewPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.sites = body.data.map { NetworkSite(from: $0) }
    }
}

public struct NetworkSite {
    public let id: String
    public let internalReference: String
    public let name: String

    internal init(from item: Operations.getSiteOverviewPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.internalReference = item.internalReference
        self.name = item.name
    }
}
