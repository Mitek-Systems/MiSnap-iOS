//
//  MobileVerifyAutoDigitalIdentityStartRequest.swift
//  MiSnapExternalTestingApp
//
//  Created by Stas Tsuprenko on 11/24/26.
//

import Foundation

public enum MobileVerifyAutoDigitalIdentityStartRequestError: Error, Equatable {
    case emptyPayload
    case emptyRequestedLoa
    case emptyRequestedClaims
    case emptyCustomerReferenceId
    case encodingFailed(description: String)
}

public struct MobileVerifyAutoDigitalIdentityStartRequest: Codable {
    public let payload: String
    public var requestedLoa: String?
    public var requestedClaims: [String]?
    public var customerReferenceId: String?
    
    public func getDictionary() throws(MobileVerifyAutoDigitalIdentityStartRequestError) -> [String: Any] {
        let data = try getBody()
        guard let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw .encodingFailed(description: "Body data is invalid JSON")
        }
        return dict
    }
    
    public func getBody() throws(MobileVerifyAutoDigitalIdentityStartRequestError) -> Data {
        if payload.isEmpty {
            throw .emptyPayload
        }
        if let requestedLoa, requestedLoa.isEmpty {
            throw .emptyRequestedLoa
        }
        if let requestedClaims, requestedClaims.isEmpty {
            throw .emptyRequestedClaims
        }
        if let customerReferenceId, customerReferenceId.isEmpty {
            throw .emptyCustomerReferenceId
        }
        
        do {
            let data = try JSONEncoder().encode(self)
            return data
        } catch let error as EncodingError {
            var message = error.failureReason ?? ""
            if let recoverySuggestion = error.recoverySuggestion {
                if !message.isEmpty {
                    message += "\n"
                }
                message += recoverySuggestion
            }
            
            if message.isEmpty {
                message = error.localizedDescription
            }
            
            throw .encodingFailed(description: message)
        } catch {
            throw .encodingFailed(description: error.localizedDescription)
        }
    }
}
