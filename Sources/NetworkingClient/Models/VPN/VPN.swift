import Foundation

// MARK: - VPN Servers

public struct VPNServerPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let servers: [VPNServerOverview]

    internal init(from body: Operations.getVpnServerPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.servers = body.data.map { VPNServerOverview(from: $0) }
    }
}

public struct VPNServerOverview {
    public let type: String
    public let id: String
    public let name: String
    public let enabled: Bool

    internal init(from item: Operations.getVpnServerPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
        self.enabled = item.enabled
    }
}

// MARK: - Site-to-Site VPN Tunnels

public struct SiteToSiteVPNPage {
    public let offset: Int64
    public let limit: Int32
    public let count: Int32
    public let totalCount: Int64
    public let tunnels: [SiteToSiteVPNOverview]

    internal init(from body: Operations.getSiteToSiteVpnTunnelPage.Output.Ok.Body.jsonPayload) {
        self.offset = body.offset
        self.limit = body.limit
        self.count = body.count
        self.totalCount = body.totalCount
        self.tunnels = body.data.map { SiteToSiteVPNOverview(from: $0) }
    }
}

public struct SiteToSiteVPNOverview {
    public let type: String
    public let id: String
    public let name: String

    internal init(from item: Operations.getSiteToSiteVpnTunnelPage.Output.Ok.Body.jsonPayload.dataPayloadPayload) {
        self.type = item._type
        self.id = item.id
        self.name = item.name
    }
}
