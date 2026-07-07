import Foundation

// MARK: - SDWanConfigsList
public struct SDWanConfigsList {
    public let httpStatusCode: Int32?
    public let traceID: String?
    public let configs: [SDWanConfigItem]?

    public init(httpStatusCode: Int32, traceID: String, configs: [SDWanConfigItem]) {
        self.httpStatusCode = httpStatusCode
        self.traceID = traceID
        self.configs = configs
    }

    internal init(response: Components.Schemas.SDWanConfigsList?) {
        self.httpStatusCode = response?.httpStatusCode
        self.traceID = response?.traceId
        self.configs = response?.data?.map { SDWanConfigItem(response: $0) }
    }
}

// MARK: - SDWanConfigItem
public struct SDWanConfigItem {
    public let id: String?
    public let name: String?
    public let type: String?

    public init(id: String, name: String, type: String) {
        self.id = id
        self.name = name
        self.type = type
    }

    internal init(response: Components.Schemas.SDWanConfigItem?) {
        self.id = response?.id
        self.name = response?.name
        self.type = response?._type
    }
}

// MARK: - SDWanConfigDetail
public struct SDWanConfigDetail {
    public let httpStatusCode: Int32?
    public let traceID: String?
    public let config: SDWanConfig?

    public init(httpStatusCode: Int32, traceID: String, config: SDWanConfig) {
        self.httpStatusCode = httpStatusCode
        self.traceID = traceID
        self.config = config
    }

    internal init(response: Components.Schemas.SDWanConfigDetail?) {
        self.httpStatusCode = response?.httpStatusCode
        self.traceID = response?.traceId
        self.config = SDWanConfig(response: response?.data)
    }
}

// MARK: - SDWanConfig
public struct SDWanConfig {
    public let id: String?
    public let name: String?
    public let type: String?
    public let variant: String?
    public let settings: SDWanSettings?
    public let hubs: [SDWanSite]?
    public let spokes: [SDWanSpoke]?

    public init(id: String, name: String, type: String, variant: String, settings: SDWanSettings, hubs: [SDWanSite], spokes: [SDWanSpoke]) {
        self.id = id
        self.name = name
        self.type = type
        self.variant = variant
        self.settings = settings
        self.hubs = hubs
        self.spokes = spokes
    }

    internal init(response: Components.Schemas.SDWanConfig?) {
        self.id = response?.id
        self.name = response?.name
        self.type = response?._type
        self.variant = response?.variant
        self.settings = SDWanSettings(response: response?.settings)
        self.hubs = response?.hubs?.map { SDWanSite(response: $0) }
        self.spokes = response?.spokes?.map { SDWanSpoke(response: $0) }
    }
}

// MARK: - SDWanSettings
public struct SDWanSettings {
    public let hubsInterconnect: Bool?
    public let spokeToHubTunnelsMode: String?
    public let spokesAutoScaleAndNatEnabled: Bool?
    public let spokesAutoScaleAndNatRange: String?
    public let spokesIsolate: Bool?
    public let spokeStandardSettingsEnabled: Bool?
    public let spokeStandardSettingsValues: SDWanSpokeStandardSettings?
    public let spokeToHubRouting: String?

    public init(hubsInterconnect: Bool?, spokeToHubTunnelsMode: String, spokesAutoScaleAndNatEnabled: Bool, spokesAutoScaleAndNatRange: String?, spokesIsolate: Bool, spokeStandardSettingsEnabled: Bool, spokeStandardSettingsValues: SDWanSpokeStandardSettings?, spokeToHubRouting: String?) {
        self.hubsInterconnect = hubsInterconnect
        self.spokeToHubTunnelsMode = spokeToHubTunnelsMode
        self.spokesAutoScaleAndNatEnabled = spokesAutoScaleAndNatEnabled
        self.spokesAutoScaleAndNatRange = spokesAutoScaleAndNatRange
        self.spokesIsolate = spokesIsolate
        self.spokeStandardSettingsEnabled = spokeStandardSettingsEnabled
        self.spokeStandardSettingsValues = spokeStandardSettingsValues
        self.spokeToHubRouting = spokeToHubRouting
    }

    internal init(response: Components.Schemas.SDWanSettings?) {
        self.hubsInterconnect = response?.hubsInterconnect
        self.spokeToHubTunnelsMode = response?.spokeToHubTunnelsMode
        self.spokesAutoScaleAndNatEnabled = response?.spokesAutoScaleAndNatEnabled
        self.spokesAutoScaleAndNatRange = response?.spokesAutoScaleAndNatRange
        self.spokesIsolate = response?.spokesIsolate
        self.spokeStandardSettingsEnabled = response?.spokeStandardSettingsEnabled
        self.spokeStandardSettingsValues = SDWanSpokeStandardSettings(response: response?.spokeStandardSettingsValues)
        self.spokeToHubRouting = response?.spokeToHubRouting
    }
}

// MARK: - SDWanSpokeStandardSettings
public struct SDWanSpokeStandardSettings {
    public let primaryWan: String?
    public let wanFailover: Bool?

    public init(primaryWan: String?, wanFailover: Bool?) {
        self.primaryWan = primaryWan
        self.wanFailover = wanFailover
    }

    internal init(response: Components.Schemas.SDWanSpokeStandardSettings?) {
        self.primaryWan = response?.primaryWan
        self.wanFailover = response?.wanFailover
    }
}

// MARK: - SDWanSite (Hub)
public struct SDWanSite {
    public let id: String?
    public let hostID: String?
    public let siteID: String?
    public let networkIDs: [String]?
    public let routes: [String]?
    public let primaryWan: String?
    public let wanFailover: Bool?

    public init(id: String, hostID: String, siteID: String, networkIDs: [String], routes: [String], primaryWan: String, wanFailover: Bool) {
        self.id = id
        self.hostID = hostID
        self.siteID = siteID
        self.networkIDs = networkIDs
        self.routes = routes
        self.primaryWan = primaryWan
        self.wanFailover = wanFailover
    }

    internal init(response: Components.Schemas.SDWanSite?) {
        self.id = response?.id
        self.hostID = response?.hostId
        self.siteID = response?.siteId
        self.networkIDs = response?.networkIds
        self.routes = response?.routes
        self.primaryWan = response?.primaryWan
        self.wanFailover = response?.wanFailover
    }
}

// MARK: - SDWanSpoke
public struct SDWanSpoke {
    public let id: String?
    public let hostID: String?
    public let siteID: String?
    public let networkIDs: [String]?
    public let routes: [String]?
    public let primaryWan: String?
    public let wanFailover: Bool?
    public let hubsPriority: [String]?

    public init(id: String, hostID: String, siteID: String, networkIDs: [String], routes: [String], primaryWan: String, wanFailover: Bool, hubsPriority: [String]?) {
        self.id = id
        self.hostID = hostID
        self.siteID = siteID
        self.networkIDs = networkIDs
        self.routes = routes
        self.primaryWan = primaryWan
        self.wanFailover = wanFailover
        self.hubsPriority = hubsPriority
    }

    internal init(response: Components.Schemas.SDWanSpoke?) {
        self.id = response?.id
        self.hostID = response?.hostId
        self.siteID = response?.siteId
        self.networkIDs = response?.networkIds
        self.routes = response?.routes
        self.primaryWan = response?.primaryWan
        self.wanFailover = response?.wanFailover
        self.hubsPriority = response?.hubsPriority
    }
}
