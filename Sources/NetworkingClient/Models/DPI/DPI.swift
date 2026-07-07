import Foundation

// MARK: - DPI Categories

public struct DPICategoryPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let categories: [DPICategory]

    internal init(from body: Operations.getDpiApplicationCategories.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.categories = body.data.map { DPICategory(from: $0) }
    }
}

public struct DPICategory {
    public let id: Int32
    public let name: String

    internal init(from item: Operations.getDpiApplicationCategories.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}

// MARK: - DPI Applications

public struct DPIApplicationPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let applications: [DPIApplication]

    internal init(from body: Operations.getDpiApplications.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.applications = body.data.map { DPIApplication(from: $0) }
    }
}

public struct DPIApplication {
    public let id: Int32
    public let name: String

    internal init(from item: Operations.getDpiApplications.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
    }
}
