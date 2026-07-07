import Foundation

public struct AppInfo {
    public let applicationVersion: String

    public init(applicationVersion: String) {
        self.applicationVersion = applicationVersion
    }

    internal init(from body: Operations.getInfo.Output.Ok.Body.jsonPayload) {
        self.applicationVersion = body.applicationVersion
    }
}
