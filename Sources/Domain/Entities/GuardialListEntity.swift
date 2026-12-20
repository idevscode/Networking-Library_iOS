//
//  File.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 04/09/26.
//

import Foundation

public enum Status: String, CaseIterable, Sendable, Codable {
    case active = "active"
    case invited = "invited"
}

public struct GuardianEntity: Sendable, Identifiable, Equatable {
    public let id: String
    public let fullName: String
    public let email: String
    public let phone: String
    public let relationship: String
    public let status: Status
    public var permission: Permission
    public let invitedAt: String?
    public let hasAccount: Bool
    public let linkedAt: String?
    public let sosReady: Bool
    public let sosBlockers: [String]
    public let debugOTP: String?
    
    public init(
        id: String,
        fullName: String,
        email: String,
        phone: String,
        relationship: String,
        status: Status,
        permission: Permission? = nil,
        invitedAt: String? = nil,
        hasAccount: Bool = false,
        linkedAt: String? = nil,
        sosReady: Bool = true,
        sosBlockers: [String] = [],
        debugOTP: String? = nil
    ) {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.phone = phone
        self.relationship = relationship
        self.status = status
        self.permission = permission ?? .always
        self.invitedAt = invitedAt
        self.hasAccount = hasAccount
        self.linkedAt = linkedAt
        self.sosReady = sosReady
        self.sosBlockers = sosBlockers
        self.debugOTP = debugOTP
    }
    
    public init(
        id: String,
        fullName: String,
        email: String,
        phone: String,
        relationship: String,
        status: String,
        permission: Permission? = nil,
        accessLevel: String? = nil,
        invitedAt: String? = nil,
        hasAccount: Bool = false,
        linkedAt: String? = nil,
        sosReady: Bool = true,
        sosBlockers: [String] = [],
        debugOTP: String? = nil
    ) {
        let parsedStatus = Status(rawValue: status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) ?? .invited
        let resolvedPermission = permission ?? Permission(apiValue: accessLevel) ?? .always
        self.init(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone,
            relationship: relationship,
            status: parsedStatus,
            permission: resolvedPermission,
            invitedAt: invitedAt,
            hasAccount: hasAccount,
            linkedAt: linkedAt,
            sosReady: sosReady,
            sosBlockers: sosBlockers,
            debugOTP: debugOTP
        )
    }
    
    public enum Permission: String, CaseIterable, Sendable, Identifiable {
        public var id: String { rawValue }
        case always = "Always"
        case journeyOnly = "Journey Only"
        case sos = "SOS Only"

        public var apiValue: String {
            switch self {
            case .always:
                return "always"
            case .journeyOnly:
                return "journey_only"
            case .sos:
                return "sos_only"
            }
        }

        public var summaryDescription: String {
            switch self {
            case .always:
                return "Sees your live status and location anytime."
            case .journeyOnly:
                return "Sees you only during an active journey."
            case .sos:
                return "Notified only when you trigger an SOS."
            }
        }

        public init?(apiValue: String?) {
            guard let raw = apiValue?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased(),
                !raw.isEmpty else {
                return nil
            }

            switch raw {
            case "always":
                self = .always
            case "journey_only", "journey only":
                self = .journeyOnly
            case "sos_only", "sos only", "sos":
                self = .sos
            default:
                return nil
            }
        }
    }
    
    public var permissions: Permission {
        get { permission }
        set { permission = newValue }
    }
}

public typealias Permission = GuardianEntity.Permission
public typealias GuardianStatus = Status
