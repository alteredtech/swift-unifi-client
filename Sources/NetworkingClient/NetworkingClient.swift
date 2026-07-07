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

    public func adoptDevice(siteId: String, macAddress: String, ignoreDeviceLimit: Bool = false) async throws -> AdoptedDevice? {
        let result = try await underlyingClient.adoptDevice(
            path: .init(siteId: siteId),
            body: .json(.init(macAddress: macAddress, ignoreDeviceLimit: ignoreDeviceLimit))
        )
        switch result {
        case .ok(let value):
            return AdoptedDevice(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getDeviceStatistics(siteId: String, deviceId: String) async throws -> DeviceStatistics? {
        let result = try await underlyingClient.getAdoptedDeviceLatestStatistics(
            path: .init(siteId: siteId, deviceId: deviceId)
        )
        switch result {
        case .ok(let value):
            return DeviceStatistics(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func executePortAction(siteId: String, deviceId: String, portIdx: Int32, action: String) async throws {
        let result = try await underlyingClient.executePortAction(
            path: .init(portIdx: portIdx, siteId: siteId, deviceId: deviceId),
            body: .json(.POWER_CYCLE(.init(value1: .init(action: action))))
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func executeDeviceAction(siteId: String, deviceId: String, action: String) async throws {
        let result = try await underlyingClient.executeAdoptedDeviceAction(
            path: .init(siteId: siteId, deviceId: deviceId),
            body: .json(.RESTART(.init(value1: .init(action: action))))
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func executeClientAction(siteId: String, clientId: String, action: String) async throws -> String? {
        let requestBody: Operations.executeConnectedClientAction.Input.Body.jsonPayload
        switch action {
        case "UNAUTHORIZE_GUEST_ACCESS":
            requestBody = .UNAUTHORIZE_GUEST_ACCESS(.init(value1: .init(action: action)))
        default:
            requestBody = .AUTHORIZE_GUEST_ACCESS(.init(value1: .init(action: action), value2: .init()))
        }
        let result = try await underlyingClient.executeConnectedClientAction(
            path: .init(clientId: clientId, siteId: siteId),
            body: .json(requestBody)
        )
        switch result {
        case .ok(let value):
            switch try value.body.json {
            case .AUTHORIZE_GUEST_ACCESS(let dto): return dto.value1.action
            case .UNAUTHORIZE_GUEST_ACCESS(let dto): return dto.value1.action
            }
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

    public func createNetwork(siteId: String, request: NetworkRequest) async throws -> NetworkDetail? {
        let result = try await underlyingClient.createNetwork(
            path: .init(siteId: siteId),
            body: .json(.init(management: request.management, name: request.name, enabled: request.enabled, vlanId: request.vlanId))
        )
        switch result {
        case .created(let value):
            return NetworkDetail(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateNetwork(siteId: String, networkId: String, request: NetworkRequest) async throws -> NetworkDetail? {
        let result = try await underlyingClient.updateNetwork(
            path: .init(networkId: networkId, siteId: siteId),
            body: .json(.init(management: request.management, name: request.name, enabled: request.enabled, vlanId: request.vlanId))
        )
        switch result {
        case .ok(let value):
            return NetworkDetail(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteNetwork(siteId: String, networkId: String, force: Bool? = nil) async throws {
        let result = try await underlyingClient.deleteNetwork(
            path: .init(networkId: networkId, siteId: siteId),
            query: .init(force: force)
        )
        switch result {
        case .ok:
            return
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

    public func getWiFiBroadcast(siteId: String, broadcastId: String) async throws -> WifiBroadcast? {
        let result = try await underlyingClient.getWifiBroadcastDetails(
            path: .init(wifiBroadcastId: broadcastId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return WifiBroadcast(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createWiFiBroadcast(siteId: String, request: WifiBroadcastRequest) async throws -> WifiBroadcast? {
        let body = Operations.createWifiBroadcast.Input.Body.json(
            .init(
                _type: request.type,
                name: request.name,
                enabled: request.enabled,
                securityConfiguration: .init(_type: request.securityConfigurationType),
                multicastToUnicastConversionEnabled: request.multicastToUnicastConversionEnabled,
                clientIsolationEnabled: request.clientIsolationEnabled,
                hideName: request.hideName,
                uapsdEnabled: request.uapsdEnabled
            )
        )
        let result = try await underlyingClient.createWifiBroadcast(
            path: .init(siteId: siteId),
            body: body
        )
        switch result {
        case .created(let value):
            return WifiBroadcast(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateWiFiBroadcast(siteId: String, broadcastId: String, request: WifiBroadcastRequest) async throws -> WifiBroadcast? {
        let body = Operations.updateWifiBroadcast.Input.Body.json(
            .init(
                _type: request.type,
                name: request.name,
                enabled: request.enabled,
                securityConfiguration: .init(_type: request.securityConfigurationType),
                multicastToUnicastConversionEnabled: request.multicastToUnicastConversionEnabled,
                clientIsolationEnabled: request.clientIsolationEnabled,
                hideName: request.hideName,
                uapsdEnabled: request.uapsdEnabled
            )
        )
        let result = try await underlyingClient.updateWifiBroadcast(
            path: .init(wifiBroadcastId: broadcastId, siteId: siteId),
            body: body
        )
        switch result {
        case .ok(let value):
            return WifiBroadcast(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteWiFiBroadcast(siteId: String, broadcastId: String) async throws {
        let result = try await underlyingClient.deleteWifiBroadcast(
            path: .init(wifiBroadcastId: broadcastId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    // MARK: - Traffic Matching Lists

    public func getTrafficMatchingList(siteId: String, listId: String) async throws -> TrafficMatchingList? {
        let result = try await underlyingClient.getTrafficMatchingList(
            path: .init(trafficMatchingListId: listId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return TrafficMatchingList(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createTrafficMatchingList(siteId: String, request: TrafficMatchingListRequest) async throws -> TrafficMatchingList? {
        let result = try await underlyingClient.createTrafficMatchingList(
            path: .init(siteId: siteId),
            body: .json(.init(_type: request.type, name: request.name))
        )
        switch result {
        case .created(let value):
            return TrafficMatchingList(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateTrafficMatchingList(siteId: String, listId: String, request: TrafficMatchingListRequest) async throws -> TrafficMatchingList? {
        let result = try await underlyingClient.updateTrafficMatchingList(
            path: .init(trafficMatchingListId: listId, siteId: siteId),
            body: .json(.init(_type: request.type, name: request.name))
        )
        switch result {
        case .ok(let value):
            return TrafficMatchingList(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteTrafficMatchingList(siteId: String, listId: String) async throws {
        let result = try await underlyingClient.deleteTrafficMatchingList(
            path: .init(trafficMatchingListId: listId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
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

    public func getFirewallZone(siteId: String, zoneId: String) async throws -> FirewallZone? {
        let result = try await underlyingClient.getFirewallZone(
            path: .init(firewallZoneId: zoneId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return FirewallZone(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createFirewallZone(siteId: String, request: FirewallZoneRequest) async throws -> FirewallZone? {
        let result = try await underlyingClient.createFirewallZone(
            path: .init(siteId: siteId),
            body: .json(.init(name: request.name, networkIds: request.networkIds))
        )
        switch result {
        case .created(let value):
            return FirewallZone(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateFirewallZone(siteId: String, zoneId: String, request: FirewallZoneRequest) async throws -> FirewallZone? {
        let result = try await underlyingClient.updateFirewallZone(
            path: .init(firewallZoneId: zoneId, siteId: siteId),
            body: .json(.init(name: request.name, networkIds: request.networkIds))
        )
        switch result {
        case .ok(let value):
            return FirewallZone(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteFirewallZone(siteId: String, zoneId: String) async throws {
        let result = try await underlyingClient.deleteFirewallZone(
            path: .init(firewallZoneId: zoneId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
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

    public func getFirewallPolicy(siteId: String, policyId: String) async throws -> FirewallPolicy? {
        let result = try await underlyingClient.getFirewallPolicy(
            path: .init(firewallPolicyId: policyId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return FirewallPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createFirewallPolicy(siteId: String, request: FirewallPolicyRequest) async throws -> FirewallPolicy? {
        let action: Operations.createFirewallPolicy.Input.Body.jsonPayload.actionPayload
        switch request.actionType {
        case "BLOCK": action = .BLOCK(.init(value1: .init(_type: "BLOCK")))
        case "REJECT": action = .REJECT(.init(value1: .init(_type: "REJECT")))
        default: action = .ALLOW(.init(value1: .init(_type: "ALLOW"), value2: .init()))
        }
        let ipProtocolScope: Operations.createFirewallPolicy.Input.Body.jsonPayload.ipProtocolScopePayload
        switch request.ipVersion {
        case "IPV6": ipProtocolScope = .IPV6(.init(value1: .init(ipVersion: "IPV6"), value2: .init()))
        case "IPV4_AND_IPV6": ipProtocolScope = .IPV4_AND_IPV6(.init(value1: .init(ipVersion: "IPV4_AND_IPV6"), value2: .init()))
        default: ipProtocolScope = .IPV4(.init(value1: .init(ipVersion: "IPV4"), value2: .init()))
        }
        let result = try await underlyingClient.createFirewallPolicy(
            path: .init(siteId: siteId),
            body: .json(.init(
                enabled: request.enabled,
                name: request.name,
                description: request.description,
                action: action,
                source: .init(zoneId: request.sourceZoneId),
                destination: .init(zoneId: request.destinationZoneId),
                ipProtocolScope: ipProtocolScope,
                loggingEnabled: request.loggingEnabled
            ))
        )
        switch result {
        case .created(let value):
            return FirewallPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateFirewallPolicy(siteId: String, policyId: String, request: FirewallPolicyRequest) async throws -> FirewallPolicy? {
        let action: Operations.updateFirewallPolicy.Input.Body.jsonPayload.actionPayload
        switch request.actionType {
        case "BLOCK": action = .BLOCK(.init(value1: .init(_type: "BLOCK")))
        case "REJECT": action = .REJECT(.init(value1: .init(_type: "REJECT")))
        default: action = .ALLOW(.init(value1: .init(_type: "ALLOW"), value2: .init()))
        }
        let ipProtocolScope: Operations.updateFirewallPolicy.Input.Body.jsonPayload.ipProtocolScopePayload
        switch request.ipVersion {
        case "IPV6": ipProtocolScope = .IPV6(.init(value1: .init(ipVersion: "IPV6"), value2: .init()))
        case "IPV4_AND_IPV6": ipProtocolScope = .IPV4_AND_IPV6(.init(value1: .init(ipVersion: "IPV4_AND_IPV6"), value2: .init()))
        default: ipProtocolScope = .IPV4(.init(value1: .init(ipVersion: "IPV4"), value2: .init()))
        }
        let result = try await underlyingClient.updateFirewallPolicy(
            path: .init(firewallPolicyId: policyId, siteId: siteId),
            body: .json(.init(
                enabled: request.enabled,
                name: request.name,
                description: request.description,
                action: action,
                source: .init(zoneId: request.sourceZoneId),
                destination: .init(zoneId: request.destinationZoneId),
                ipProtocolScope: ipProtocolScope,
                loggingEnabled: request.loggingEnabled
            ))
        )
        switch result {
        case .ok(let value):
            return FirewallPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func patchFirewallPolicy(siteId: String, policyId: String, loggingEnabled: Bool? = nil) async throws -> FirewallPolicy? {
        let result = try await underlyingClient.patchFirewallPolicy(
            path: .init(firewallPolicyId: policyId, siteId: siteId),
            body: .json(.init(loggingEnabled: loggingEnabled))
        )
        switch result {
        case .ok(let value):
            return FirewallPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteFirewallPolicy(siteId: String, policyId: String) async throws {
        let result = try await underlyingClient.deleteFirewallPolicy(
            path: .init(firewallPolicyId: policyId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getFirewallPolicyOrdering(siteId: String, sourceZoneId: String, destinationZoneId: String) async throws -> FirewallPolicyOrdering? {
        let result = try await underlyingClient.getFirewallPolicyOrdering(
            path: .init(siteId: siteId),
            query: .init(sourceFirewallZoneId: sourceZoneId, destinationFirewallZoneId: destinationZoneId)
        )
        switch result {
        case .ok(let value):
            return FirewallPolicyOrdering(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateFirewallPolicyOrdering(siteId: String, sourceZoneId: String, destinationZoneId: String, request: FirewallPolicyOrderingRequest) async throws -> FirewallPolicyOrdering? {
        let result = try await underlyingClient.updateFirewallPolicyOrdering(
            path: .init(siteId: siteId),
            query: .init(sourceFirewallZoneId: sourceZoneId, destinationFirewallZoneId: destinationZoneId),
            body: .json(.init(orderedFirewallPolicyIds: .init(
                beforeSystemDefined: request.beforeSystemDefined,
                afterSystemDefined: request.afterSystemDefined
            )))
        )
        switch result {
        case .ok(let value):
            return FirewallPolicyOrdering(from: try value.body.json)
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

    public func getDNSPolicy(siteId: String, policyId: String) async throws -> DNSPolicy? {
        let result = try await underlyingClient.getDnsPolicy(
            path: .init(dnsPolicyId: policyId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return DNSPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createDNSPolicy(siteId: String, request: DNSPolicyRequest) async throws -> DNSPolicy? {
        let result = try await underlyingClient.createDnsPolicy(
            path: .init(siteId: siteId),
            body: .json(.init(_type: request.type, enabled: request.enabled))
        )
        switch result {
        case .created(let value):
            return DNSPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateDNSPolicy(siteId: String, policyId: String, request: DNSPolicyRequest) async throws -> DNSPolicy? {
        let result = try await underlyingClient.updateDnsPolicy(
            path: .init(dnsPolicyId: policyId, siteId: siteId),
            body: .json(.init(_type: request.type, enabled: request.enabled))
        )
        switch result {
        case .ok(let value):
            return DNSPolicy(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteDNSPolicy(siteId: String, policyId: String) async throws {
        let result = try await underlyingClient.deleteDnsPolicy(
            path: .init(dnsPolicyId: policyId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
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

    public func getACLRule(siteId: String, ruleId: String) async throws -> ACLRule? {
        let result = try await underlyingClient.getAclRule(
            path: .init(aclRuleId: ruleId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return ACLRule(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func createACLRule(siteId: String, request: ACLRuleRequest) async throws -> ACLRule? {
        let action = Operations.createAclRule.Input.Body.jsonPayload.actionPayload(rawValue: request.action) ?? .ALLOW
        let result = try await underlyingClient.createAclRule(
            path: .init(siteId: siteId),
            body: .json(.init(_type: request.type, enabled: request.enabled, name: request.name, description: request.description, action: action))
        )
        switch result {
        case .created(let value):
            return ACLRule(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateACLRule(siteId: String, ruleId: String, request: ACLRuleRequest) async throws -> ACLRule? {
        let action = Operations.updateAclRule.Input.Body.jsonPayload.actionPayload(rawValue: request.action) ?? .ALLOW
        let result = try await underlyingClient.updateAclRule(
            path: .init(aclRuleId: ruleId, siteId: siteId),
            body: .json(.init(_type: request.type, enabled: request.enabled, name: request.name, description: request.description, action: action))
        )
        switch result {
        case .ok(let value):
            return ACLRule(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteACLRule(siteId: String, ruleId: String) async throws {
        let result = try await underlyingClient.deleteAclRule(
            path: .init(aclRuleId: ruleId, siteId: siteId)
        )
        switch result {
        case .ok:
            return
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getACLRuleOrdering(siteId: String) async throws -> ACLRuleOrdering? {
        let result = try await underlyingClient.getAclRuleOrdering(
            path: .init(siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return ACLRuleOrdering(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func updateACLRuleOrdering(siteId: String, request: ACLRuleOrderingRequest) async throws -> ACLRuleOrdering? {
        let result = try await underlyingClient.updateAclRuleOrdering(
            path: .init(siteId: siteId),
            body: .json(.init(orderedAclRuleIds: request.orderedIds))
        )
        switch result {
        case .ok(let value):
            return ACLRuleOrdering(from: try value.body.json)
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

    public func getSwitchStack(siteId: String, stackId: String) async throws -> SwitchStack? {
        let result = try await underlyingClient.getSwitchStack(
            path: .init(switchStackId: stackId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return SwitchStack(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getMCLAGDomain(siteId: String, domainId: String) async throws -> MCLAGDomain? {
        let result = try await underlyingClient.getMcLagDomain(
            path: .init(mcLagDomainId: domainId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return MCLAGDomain(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func getLAG(siteId: String, lagId: String) async throws -> LAG? {
        let result = try await underlyingClient.getLag(
            path: .init(lagId: lagId, siteId: siteId)
        )
        switch result {
        case .ok(let value):
            return LAG(from: try value.body.json)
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

    public func createVouchers(siteId: String, request: VoucherRequest) async throws -> CreatedVouchers? {
        let result = try await underlyingClient.createVouchers(
            path: .init(siteId: siteId),
            body: .json(.init(
                count: request.count,
                name: request.name,
                authorizedGuestLimit: request.authorizedGuestLimit,
                timeLimitMinutes: request.timeLimitMinutes,
                dataUsageLimitMBytes: request.dataUsageLimitMBytes,
                rxRateLimitKbps: request.rxRateLimitKbps,
                txRateLimitKbps: request.txRateLimitKbps
            ))
        )
        switch result {
        case .created(let value):
            return CreatedVouchers(from: try value.body.json)
        case .undocumented(statusCode: let code, _):
            throw Self.mapError(statusCode: code)
        }
    }

    public func deleteVouchers(siteId: String, filter: String) async throws -> DeletedVouchersResult? {
        let result = try await underlyingClient.deleteVouchers(
            path: .init(siteId: siteId),
            query: .init(filter: filter)
        )
        switch result {
        case .ok(let value):
            return DeletedVouchersResult(from: try value.body.json)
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
