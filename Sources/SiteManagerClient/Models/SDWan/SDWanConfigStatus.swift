import Foundation

// MARK: - SDWanConfigStatusResponse
public struct SDWanConfigStatusResponse {
    public let httpStatusCode: Int32?
    public let traceID: String?
    public let status: SDWanConfigStatus?

    public init(httpStatusCode: Int32, traceID: String, status: SDWanConfigStatus) {
        self.httpStatusCode = httpStatusCode
        self.traceID = traceID
        self.status = status
    }

    internal init(response: Components.Schemas.SDWanConfigStatusResponse?) {
        self.httpStatusCode = response?.httpStatusCode
        self.traceID = response?.traceId
        self.status = SDWanConfigStatus(response: response?.data)
    }
}

// MARK: - SDWanConfigStatus
public struct SDWanConfigStatus {
    public let id: String?
    public let fingerprint: String?
    public let updatedAt: Int64?
    public let hubs: [SDWanHubStatus]?
    public let spokes: [SDWanSpokeStatus]?
    public let lastGeneratedAt: Int64?
    public let generateStatus: String?

    public init(id: String, fingerprint: String, updatedAt: Int64, hubs: [SDWanHubStatus], spokes: [SDWanSpokeStatus], lastGeneratedAt: Int64, generateStatus: String) {
        self.id = id
        self.fingerprint = fingerprint
        self.updatedAt = updatedAt
        self.hubs = hubs
        self.spokes = spokes
        self.lastGeneratedAt = lastGeneratedAt
        self.generateStatus = generateStatus
    }

    internal init(response: Components.Schemas.SDWanConfigStatus?) {
        self.id = response?.id
        self.fingerprint = response?.fingerprint
        self.updatedAt = response?.updatedAt
        self.hubs = response?.hubs?.map { SDWanHubStatus(response: $0) }
        self.spokes = response?.spokes?.map { SDWanSpokeStatus(response: $0) }
        self.lastGeneratedAt = response?.lastGeneratedAt
        self.generateStatus = response?.generateStatus
    }
}

// MARK: - SDWanWanStatus
public struct SDWanWanStatus {
    public let ip: String?
    public let latency: Double?
    public let wanID: String?

    public init(ip: String, latency: Double?, wanID: String) {
        self.ip = ip
        self.latency = latency
        self.wanID = wanID
    }

    internal init(response: Components.Schemas.SDWanWanStatus?) {
        self.ip = response?.ip
        self.latency = response?.latency
        self.wanID = response?.wanId
    }
}

// MARK: - SDWanNetworkStatus
public struct SDWanNetworkStatus {
    public let networkID: String?
    public let name: String?

    public init(networkID: String, name: String) {
        self.networkID = networkID
        self.name = name
    }

    internal init(response: Components.Schemas.SDWanNetworkStatus?) {
        self.networkID = response?.networkId
        self.name = response?.name
    }
}

// MARK: - SDWanRouteStatus
public struct SDWanRouteStatus {
    public let routeValue: String?

    public init(routeValue: String) {
        self.routeValue = routeValue
    }

    internal init(response: Components.Schemas.SDWanRouteStatus?) {
        self.routeValue = response?.routeValue
    }
}

// MARK: - SDWanTunnel
public struct SDWanTunnel {
    public let spokeWanID: String?
    public let hubWanID: String?
    public let status: String?

    public init(spokeWanID: String, hubWanID: String, status: String) {
        self.spokeWanID = spokeWanID
        self.hubWanID = hubWanID
        self.status = status
    }

    internal init(response: Components.Schemas.SDWanTunnel?) {
        self.spokeWanID = response?.spokeWanId
        self.hubWanID = response?.hubWanId
        self.status = response?.status
    }
}

// MARK: - SDWanConnection
public struct SDWanConnection {
    public let hubID: String?
    public let tunnels: [SDWanTunnel]?

    public init(hubID: String, tunnels: [SDWanTunnel]) {
        self.hubID = hubID
        self.tunnels = tunnels
    }

    internal init(response: Components.Schemas.SDWanConnection?) {
        self.hubID = response?.hubId
        self.tunnels = response?.tunnels?.map { SDWanTunnel(response: $0) }
    }
}

// MARK: - SDWanHubStatus
public struct SDWanHubStatus {
    public let id: String?
    public let hostID: String?
    public let siteID: String?
    public let name: String?
    public let primaryWanStatus: SDWanWanStatus?
    public let secondaryWanStatus: SDWanWanStatus?
    public let numberOfTunnelsUsedByOtherFeatures: Int?
    public let networks: [SDWanNetworkStatus]?
    public let routes: [SDWanRouteStatus]?
    public let applyStatus: String?

    public init(id: String, hostID: String, siteID: String, name: String, primaryWanStatus: SDWanWanStatus, secondaryWanStatus: SDWanWanStatus, numberOfTunnelsUsedByOtherFeatures: Int, networks: [SDWanNetworkStatus], routes: [SDWanRouteStatus], applyStatus: String) {
        self.id = id
        self.hostID = hostID
        self.siteID = siteID
        self.name = name
        self.primaryWanStatus = primaryWanStatus
        self.secondaryWanStatus = secondaryWanStatus
        self.numberOfTunnelsUsedByOtherFeatures = numberOfTunnelsUsedByOtherFeatures
        self.networks = networks
        self.routes = routes
        self.applyStatus = applyStatus
    }

    internal init(response: Components.Schemas.SDWanHubStatus?) {
        self.id = response?.id
        self.hostID = response?.hostId
        self.siteID = response?.siteId
        self.name = response?.name
        self.primaryWanStatus = SDWanWanStatus(response: response?.primaryWanStatus)
        self.secondaryWanStatus = SDWanWanStatus(response: response?.secondaryWanStatus)
        self.numberOfTunnelsUsedByOtherFeatures = response?.numberOfTunnelsUsedByOtherFeatures
        self.networks = response?.networks?.map { SDWanNetworkStatus(response: $0) }
        self.routes = response?.routes?.map { SDWanRouteStatus(response: $0) }
        self.applyStatus = response?.applyStatus
    }
}

// MARK: - SDWanSpokeStatus
public struct SDWanSpokeStatus {
    public let id: String?
    public let hostID: String?
    public let siteID: String?
    public let name: String?
    public let primaryWanStatus: SDWanWanStatus?
    public let secondaryWanStatus: SDWanWanStatus?
    public let numberOfTunnelsUsedByOtherFeatures: Int?
    public let networks: [SDWanNetworkStatus]?
    public let routes: [SDWanRouteStatus]?
    public let connections: [SDWanConnection]?
    public let applyStatus: String?

    public init(id: String, hostID: String, siteID: String, name: String, primaryWanStatus: SDWanWanStatus, secondaryWanStatus: SDWanWanStatus, numberOfTunnelsUsedByOtherFeatures: Int, networks: [SDWanNetworkStatus], routes: [SDWanRouteStatus], connections: [SDWanConnection], applyStatus: String) {
        self.id = id
        self.hostID = hostID
        self.siteID = siteID
        self.name = name
        self.primaryWanStatus = primaryWanStatus
        self.secondaryWanStatus = secondaryWanStatus
        self.numberOfTunnelsUsedByOtherFeatures = numberOfTunnelsUsedByOtherFeatures
        self.networks = networks
        self.routes = routes
        self.connections = connections
        self.applyStatus = applyStatus
    }

    internal init(response: Components.Schemas.SDWanSpokeStatus?) {
        self.id = response?.id
        self.hostID = response?.hostId
        self.siteID = response?.siteId
        self.name = response?.name
        self.primaryWanStatus = SDWanWanStatus(response: response?.primaryWanStatus)
        self.secondaryWanStatus = SDWanWanStatus(response: response?.secondaryWanStatus)
        self.numberOfTunnelsUsedByOtherFeatures = response?.numberOfTunnelsUsedByOtherFeatures
        self.networks = response?.networks?.map { SDWanNetworkStatus(response: $0) }
        self.routes = response?.routes?.map { SDWanRouteStatus(response: $0) }
        self.connections = response?.connections?.map { SDWanConnection(response: $0) }
        self.applyStatus = response?.applyStatus
    }
}
