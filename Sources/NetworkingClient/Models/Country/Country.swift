import Foundation

public struct CountryPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let countries: [Country]

    internal init(from body: Operations.getCountries.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.countries = body.data.map { Country(from: $0) }
    }
}

public struct Country {
    public let code: String
    public let name: String

    internal init(from item: Operations.getCountries.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.code = item.code
        self.name = item.name
    }
}
