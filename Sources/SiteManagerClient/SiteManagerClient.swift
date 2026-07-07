//
//  SiteManagerClient.swift
//  swift-unifi-client
//
//  Created by Michael Einreinhof on 10/3/24.
//

import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

public struct SiteManagerClient {
    private let underlyingClient: any APIProtocol
    private let apiKey: String
    
    internal init(underlyingClient: any APIProtocol, apiKey: String) {
        self.underlyingClient = underlyingClient
        self.apiKey = apiKey
    }
    
    public init(url: String = "https://api.ui.com", apiKey: String, session: URLSession = URLSession(configuration: .default)) async throws {
        let transportConfig = URLSessionTransport.Configuration(session: session)
        let transport = URLSessionTransport(configuration: transportConfig)
        self.init(
            underlyingClient: Client(
                serverURL: URL(string: url)!,
                transport: transport
            ),
            apiKey: apiKey
        )
    }
    
    public func getHosts() async throws -> [Host]? {
        let result = try await underlyingClient.listHosts(
            .init(headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey))
        )
        switch result {
                
            case .ok(let value):
                return Hosts(client: try value.body.json).hosts
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    
    public func getHost(id: String) async throws -> Host? {
        let result = try await underlyingClient.getHostByID(
            .init(
                path: .init(id: id),
                headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
            )
        )
        switch result {
                
            case .ok(let value):
                return HostId(client: try value.body.json).host
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .notFound(let error):
                throw SiteManagerError.notFound(message: try error.body.json.message ?? "Not Found")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // list sites
    public func getSites() async throws -> [Site]? {
        let response = try await underlyingClient.listSites(
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )
        
        switch response {
                
            case .ok(let result):
                return Sites(response: try result.body.json).sites
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // list devices
    public func getDevices(hostIDs: [String]? = nil, time: String? = nil) async throws -> [SiteDevices]? {
        let response = try await underlyingClient.listDevices(
            query: .init(hostIds: hostIDs, time: time),
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )

        switch response {

            case .ok(let result):
                return AllSiteDevices(
                    response: try result.body.json
                ).siteDevices
            case .badRequest(let error):
                throw SiteManagerError.badRequest(message: try error.body.json.message ?? "Bad Request")
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // get isp metrics
    public func getIspMetrics(type: TimeRange, start: String? = nil, end: String? = nil, duration: String? = nil) async throws -> [ISPData]? {
        let response = try await underlyingClient.getISPMetrics(
            path: .init(_type: type.convertToGet()),
            query: .init(beginTimeStamp: start, endTimeStamp: end, duration: duration),
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )
        
        switch response {

            case .ok(let result):
                return ISP(response: try result.body.json).data
            case .badRequest(let error):
                throw SiteManagerError.badRequest(message: try error.body.json.message ?? "Bad Request")
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // query isp metrics
    public func queryISPMetrics(type: TimeRange, sites: [QueryISPSite]) async throws -> [ISPData]? {
        var siteBody: [Components.Schemas.Properties] = []
        for site in sites {
            siteBody.append(
                .init(beginTimestamp: site.begin,
                      endTimestamp: site.end,
                      hostId: site.hostId,
                      siteId: site.siteId)
                    )
        }
        let response = try await underlyingClient.queryISPMetrics(
            path: .init(_type: type.convertToQuery()),
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey),
            body: .json(.init(site: .some(siteBody)))
        )
        
        switch response {

            case .ok(let result):
                return ISPQuery(response: try result.body.json).data?.metrics
            case .badRequest(let error):
                throw SiteManagerError.badRequest(message: try error.body.json.message ?? "Bad Request")
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // list SD-WAN configs
    public func getSDWanConfigs() async throws -> [SDWanConfigItem]? {
        let response = try await underlyingClient.listSDWanConfigs(
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )

        switch response {

            case .ok(let result):
                return SDWanConfigsList(response: try result.body.json).configs
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // get SD-WAN config by ID
    public func getSDWanConfig(id: String) async throws -> SDWanConfig? {
        let response = try await underlyingClient.getSDWanConfigByID(
            path: .init(id: id),
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )

        switch response {

            case .ok(let result):
                return SDWanConfigDetail(response: try result.body.json).config
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .notFound(let error):
                throw SiteManagerError.notFound(message: try error.body.json.message ?? "Not Found")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
    // get SD-WAN config status by ID
    public func getSDWanConfigStatus(id: String) async throws -> SDWanConfigStatus? {
        let response = try await underlyingClient.getSDWanConfigStatus(
            path: .init(id: id),
            headers: .init(X_hyphen_API_hyphen_KEY: self.apiKey)
        )

        switch response {

            case .ok(let result):
                return SDWanConfigStatusResponse(response: try result.body.json).status
            case .unauthorized(let error):
                throw SiteManagerError.unauthorized(message: try error.body.json.message ?? "Unauthorized")
            case .notFound(let error):
                throw SiteManagerError.notFound(message: try error.body.json.message ?? "Not Found")
            case .tooManyRequests(let error):
                throw SiteManagerError
                    .tooManyRequests(
                        message: try error.body.json.message ?? "Too Many Requests",
                        retry: error.headers.Retry_hyphen_After ?? "Retry Value Not Found"
                    )
            case .internalServerError(let error):
                throw SiteManagerError.internalServerError(message: try error.body.json.message ?? "Internal Server Error")
            case .badGateway(let error):
                throw SiteManagerError.badGateway(message: try error.body.json.message ?? "Bad Gateway")
            case .undocumented(statusCode: let statusCode, _):
                throw SiteManagerError.undocumented(statusCode: statusCode, message: nil)
        }
    }
}


