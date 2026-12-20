//
//  AddGuardianResponseDTO.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 14/09/26.
//

import Foundation
import Domain

struct AddGuardianResponseDTO: Decodable, Sendable {
    let success: Bool
    let message: String
    let data: AddGuardianDataDTO
    let meta: MetaDTO?

    private enum CodingKeys: String, CodingKey {
        case success
        case message
        case data
        case meta
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.success = try container.decode(Bool.self, forKey: .success)
        self.message = try container.decode(String.self, forKey: .message)
        self.data = try container.decode(AddGuardianDataDTO.self, forKey: .data)
        self.meta = try? container.decodeIfPresent(MetaDTO.self, forKey: .meta)
    }
    
    func toEntity() -> GuardianEntity {
        data.toEntity(metaDebugOTP: meta?.debugOtp)
    }
}

struct AddGuardianDataDTO: Decodable, Sendable {
    let id: String
    let fullName: String
    let email: String
    let phone: String?
    let relationshipLabel: String?
    let accessLevel: String?
    let status: String
    let invitedAt: String?
    let hasAccount: Bool?
    let linkedAt: String?
    let sosReady: Bool?
    let sosBlockers: [String]?
    let createdAt: String?
    let updatedAt: String?
    let debugOtp: String?

    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case email
        case phone
        case relationshipLabel = "relationship_label"
        case accessLevel = "access_level"
        case status
        case invitedAt = "invited_at"
        case hasAccount = "has_account"
        case linkedAt = "linked_at"
        case sosReady = "sos_ready"
        case sosBlockers = "sos_blockers"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case debugOtp = "debug_otp"
        case otp
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.fullName = try container.decode(String.self, forKey: .fullName)
        self.email = try container.decode(String.self, forKey: .email)
        self.phone = try container.decodeIfPresent(String.self, forKey: .phone)
        self.relationshipLabel = try container.decodeIfPresent(String.self, forKey: .relationshipLabel)
        self.accessLevel = try container.decodeIfPresent(String.self, forKey: .accessLevel)
        self.status = try container.decode(String.self, forKey: .status)
        self.invitedAt = try container.decodeIfPresent(String.self, forKey: .invitedAt)
        self.hasAccount = try container.decodeIfPresent(Bool.self, forKey: .hasAccount)
        self.linkedAt = try container.decodeIfPresent(String.self, forKey: .linkedAt)
        self.sosReady = try container.decodeIfPresent(Bool.self, forKey: .sosReady)
        self.sosBlockers = try container.decodeIfPresent([String].self, forKey: .sosBlockers)
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
        self.debugOtp = MetaDTO.decodeOTP(from: container, forKey: .debugOtp)
            ?? MetaDTO.decodeOTP(from: container, forKey: .otp)
    }

    func toEntity(metaDebugOTP: String? = nil) -> GuardianEntity {
        GuardianEntity(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone ?? "",
            relationship: relationshipLabel ?? "",
            status: status,
            accessLevel: accessLevel,
            invitedAt: invitedAt,
            hasAccount: hasAccount ?? false,
            linkedAt: linkedAt,
            sosReady: sosReady ?? true,
            sosBlockers: sosBlockers ?? [],
            debugOTP: debugOtp ?? metaDebugOTP
        )
    }
}
