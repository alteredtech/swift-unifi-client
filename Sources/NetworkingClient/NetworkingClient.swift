//
//  NetworkingClient.swift
//  swift-unifi-client
//

import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenAPIURLSession

struct APIKeyMiddleware: ClientMiddleware {
    let apiKey: String

    func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        var request = request
        request.headerFields[HTTPField.Name("X-API-KEY")!] = apiKey
        return try await next(request, body, baseURL)
    }
}

public struct NetworkingClient {
    private let underlyingClient: any APIProtocol

    internal init(underlyingClient: any APIProtocol) {
        self.underlyingClient = underlyingClient
    }

    /// - Parameters:
    ///   - consoleId: The Host ID of the console (from UniFi Site Manager)
    ///   - apiKey: API key generated from the UniFi Site Manager
    public init(consoleId: String, apiKey: String, session: URLSession = URLSession(configuration: .default)) throws {
        let transport = URLSessionTransport(configuration: .init(session: session))
        let serverURL = URL(string: "https://api.ui.com/v1/connector/consoles/\(consoleId)/proxy/network/integration")!
        self.init(
            underlyingClient: Client(
                serverURL: serverURL,
                transport: transport,
                middlewares: [APIKeyMiddleware(apiKey: apiKey)]
            )
        )
    }

    // MARK: - Application Info

    public func getInfo() async throws -> AppInfo? {
        let result = try await underlyingClient.getInfo()
        switch result {
        case .ok(let value):
            return AppInfo(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Sites

    public func getSites(offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> SitePage? {
        let result = try await underlyingClient.getSiteOverviewPage(
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return SitePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Adopted Devices

    public func getDevices(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> AdoptedDevicePage? {
        let result = try await underlyingClient.getAdoptedDeviceOverviewPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return AdoptedDevicePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getDevice(siteId: String, deviceId: String) async throws -> AdoptedDevice? {
        let result = try await underlyingClient.getAdoptedDeviceDetails(
            path: .init(siteId: siteId, deviceId: deviceId)
        )
        switch result {
        case .ok(let value):
            return AdoptedDevice(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func removeDevice(siteId: String, deviceId: String) async throws {
        let result = try await underlyingClient.removeDevice(
            path: .init(siteId: siteId, deviceId: deviceId)
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Pending Devices

    public func getPendingDevices(offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> PendingDevicePage? {
        let result = try await underlyingClient.getPendingDevicePage(
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return PendingDevicePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Device Tags

    public func getDeviceTags(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> DeviceTagPage? {
        let result = try await underlyingClient.getDeviceTagPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return DeviceTagPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Connected Clients

    public func getClients(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> ConnectedClientPage? {
        let result = try await underlyingClient.getConnectedClientOverviewPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return ConnectedClientPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getClient(siteId: String, clientId: String) async throws -> ConnectedClient? {
        let result = try await underlyingClient.getConnectedClientDetails(
            path: .init(clientId: clientId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return ConnectedClient(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Networks

    public func getNetworks(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> NetworkPage? {
        let result = try await underlyingClient.getNetworksOverviewPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return NetworkPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getNetwork(siteId: String, networkId: String) async throws -> NetworkDetail? {
        let result = try await underlyingClient.getNetworkDetails(
            path: .init(networkId: networkId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return NetworkDetail(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getNetworkReferences(siteId: String, networkId: String) async throws -> NetworkReferencePage? {
        let result = try await underlyingClient.getNetworkReferences(
            path: .init(networkId: networkId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return NetworkReferencePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - WANs

    public func getWANs(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> WANPage? {
        let result = try await underlyingClient.getWansOverviewPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return WANPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - WiFi Broadcasts

    public func getWiFiBroadcasts(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> WifiBroadcastPage? {
        let result = try await underlyingClient.getWifiBroadcastPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return WifiBroadcastPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Firewall

    public func getFirewallZones(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> FirewallZonePage? {
        let result = try await underlyingClient.getFirewallZones(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return FirewallZonePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getFirewallPolicies(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> FirewallPolicyPage? {
        let result = try await underlyingClient.getFirewallPolicies(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return FirewallPolicyPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - DNS Policies

    public func getDNSPolicies(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> DNSPolicyPage? {
        let result = try await underlyingClient.getDnsPolicyPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return DNSPolicyPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - ACL Rules

    public func getACLRules(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> ACLRulePage? {
        let result = try await underlyingClient.getAclRulePage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return ACLRulePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Traffic Matching Lists

    public func getTrafficMatchingLists(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> TrafficMatchingListPage? {
        let result = try await underlyingClient.getTrafficMatchingLists(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return TrafficMatchingListPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - VPN

    public func getVPNServers(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> VPNServerPage? {
        let result = try await underlyingClient.getVpnServerPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return VPNServerPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getSiteToSiteVPNTunnels(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> SiteToSiteVPNPage? {
        let result = try await underlyingClient.getSiteToSiteVpnTunnelPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return SiteToSiteVPNPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Switching

    public func getSwitchStacks(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> SwitchStackPage? {
        let result = try await underlyingClient.getSwitchStackPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return SwitchStackPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getMCLAGDomains(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> MCLAGDomainPage? {
        let result = try await underlyingClient.getMcLagDomainPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return MCLAGDomainPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getLAGs(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> LAGPage? {
        let result = try await underlyingClient.getLagPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return LAGPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - RADIUS

    public func getRADIUSProfiles(siteId: String, offset: Int32? = nil, limit: Int32? = nil) async throws -> RADIUSProfilePage? {
        let result = try await underlyingClient.getRadiusProfileOverviewPage(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return RADIUSProfilePage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Hotspot Vouchers

    public func getVouchers(siteId: String, offset: Int32? = nil, limit: Int32? = nil, filter: String? = nil) async throws -> VoucherPage? {
        let result = try await underlyingClient.getVouchers(
            path: .init(siteId: siteId),
            query: .init(offset: offset, limit: limit, filter: filter)
        )
        switch result {
        case .ok(let value):
            return VoucherPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - DPI

    public func getDPICategories(offset: Int32? = nil, limit: Int32? = nil) async throws -> DPICategoryPage? {
        let result = try await underlyingClient.getDpiApplicationCategories(
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return DPICategoryPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getDPIApplications(offset: Int32? = nil, limit: Int32? = nil) async throws -> DPIApplicationPage? {
        let result = try await underlyingClient.getDpiApplications(
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return DPIApplicationPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getCountries(offset: Int32? = nil, limit: Int32? = nil) async throws -> CountryPage? {
        let result = try await underlyingClient.getCountries(
            query: .init(offset: offset, limit: limit)
        )
        switch result {
        case .ok(let value):
            return CountryPage(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Error mapping

    private static func mapError(statusCode: Int) -> NetworkingError {
        switch statusCode {
        case 401: return .unauthorized
        case 403: return .forbidden
        case 404: return .notFound
        case 409: return .conflict
        default: return .undocumented(statusCode: statusCode)
        }
    }
}
