import Foundation

public struct VoucherPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let vouchers: [Voucher]

    internal init(from body: Operations.getVouchers.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.vouchers = body.data.map { Voucher(from: $0) }
    }
}

public struct Voucher {
    public let id: String
    public let name: String
    public let code: String
    public let createdAt: Date
    public let authorizedGuestLimit: Int64?

    internal init(from item: Operations.getVouchers.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.code = item.code
        self.createdAt = item.createdAt
        self.authorizedGuestLimit = item.authorizedGuestLimit
    }
}
