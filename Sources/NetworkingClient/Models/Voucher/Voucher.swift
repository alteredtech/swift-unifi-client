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

public struct VoucherDetail {
    public let id: String
    public let name: String
    public let code: String
    public let createdAt: Date
    public let authorizedGuestLimit: Int64?
    public let authorizedGuestCount: Int64
    public let activatedAt: Date?
    public let expiresAt: Date?
    public let expired: Bool
    public let timeLimitMinutes: Int64
    public let dataUsageLimitMBytes: Int64?
    public let rxRateLimitKbps: Int64?
    public let txRateLimitKbps: Int64?

    internal init(from item: Operations.createVouchers.Output.Created.Body.jsonPayload.vouchersPayloadPayload) {
        self.id = item.id
        self.name = item.name
        self.code = item.code
        self.createdAt = item.createdAt
        self.authorizedGuestLimit = item.authorizedGuestLimit
        self.authorizedGuestCount = item.authorizedGuestCount
        self.activatedAt = item.activatedAt
        self.expiresAt = item.expiresAt
        self.expired = item.expired
        self.timeLimitMinutes = item.timeLimitMinutes
        self.dataUsageLimitMBytes = item.dataUsageLimitMBytes
        self.rxRateLimitKbps = item.rxRateLimitKbps
        self.txRateLimitKbps = item.txRateLimitKbps
    }
}

public struct CreatedVouchers {
    public let vouchers: [VoucherDetail]

    internal init(from body: Operations.createVouchers.Output.Created.Body.jsonPayload) {
        self.vouchers = body.vouchers?.map { VoucherDetail(from: $0) } ?? []
    }
}

public struct VoucherRequest {
    public let name: String
    public let timeLimitMinutes: Int64
    public let count: Int32?
    public let authorizedGuestLimit: Int64?
    public let dataUsageLimitMBytes: Int64?
    public let rxRateLimitKbps: Int64?
    public let txRateLimitKbps: Int64?

    public init(
        name: String,
        timeLimitMinutes: Int64,
        count: Int32? = nil,
        authorizedGuestLimit: Int64? = nil,
        dataUsageLimitMBytes: Int64? = nil,
        rxRateLimitKbps: Int64? = nil,
        txRateLimitKbps: Int64? = nil
    ) {
        self.name = name
        self.timeLimitMinutes = timeLimitMinutes
        self.count = count
        self.authorizedGuestLimit = authorizedGuestLimit
        self.dataUsageLimitMBytes = dataUsageLimitMBytes
        self.rxRateLimitKbps = rxRateLimitKbps
        self.txRateLimitKbps = txRateLimitKbps
    }
}

public struct DeletedVouchersResult {
    public let vouchersDeleted: Int64?

    internal init(from body: Operations.deleteVouchers.Output.Ok.Body.jsonPayload) {
        self.vouchersDeleted = body.vouchersDeleted
    }
}
