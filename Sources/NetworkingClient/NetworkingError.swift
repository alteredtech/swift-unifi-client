//
//  NetworkingError.swift
//  swift-unifi-client
//

import Foundation

public enum NetworkingError: Error {
    case unauthorized
    case forbidden
    case notFound
    case conflict
    case undocumented(statusCode: Int, message: String? = nil)
}
