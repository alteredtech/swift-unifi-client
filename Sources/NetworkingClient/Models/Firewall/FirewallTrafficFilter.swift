import Foundation

public enum FirewallPolicySourceTrafficFilter {
    case ipAddress(Components.Schemas.IntegrationFirewallPolicySourceIpAddressFilterDto)
    case ipv6Iid(Components.Schemas.IntegrationFirewallPolicySourceIpv6IidFilterDto)
    case macAddress(Components.Schemas.IntegrationFirewallPolicySourceMacAddressFilterDto)
    case network(Components.Schemas.IntegrationFirewallPolicySourceNetworkFilterDto)
    case port(Components.Schemas.IntegrationFirewallPolicySourcePortFilterDto)
    case region(Components.Schemas.IntegrationFirewallPolicySourceRegionFilterDto)
    case siteToSiteVpnTunnel(Components.Schemas.IntegrationFirewallPolicySourceSiteToSiteVpnTunnelFilterDto)
    case vpnServer(Components.Schemas.IntegrationFirewallPolicySourceVpnServerFilterDto)
}

public enum FirewallPolicyDestinationTrafficFilter {
    case application(Components.Schemas.IntegrationFirewallPolicyDestinationApplicationFilterDto)
    case applicationCategory(Components.Schemas.IntegrationFirewallPolicyDestinationApplicationCategoryFilterDto)
    case domain(Components.Schemas.IntegrationFirewallPolicyDestinationDomainFilterDto)
    case ipAddress(Components.Schemas.IntegrationFirewallPolicyDestinationIpAddressFilterDto)
    case ipv6Iid(Components.Schemas.IntegrationFirewallPolicyDestinationIpv6IidFilterDto)
    case network(Components.Schemas.IntegrationFirewallPolicyDestinationNetworkFilterDto)
    case port(Components.Schemas.IntegrationFirewallPolicyDestinationPortFilterDto)
    case region(Components.Schemas.IntegrationFirewallPolicyDestinationRegionFilterDto)
    case siteToSiteVpnTunnel(Components.Schemas.IntegrationFirewallPolicyDestinationSiteToSiteVpnTunnelFilterDto)
    case vpnServer(Components.Schemas.IntegrationFirewallPolicyDestinationVpnServerFilterDto)
}
