
//
//  UserResponse.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 04/09/26.
//


// MARK: - UserResponse
import Domain

struct GuardianListResponseDTO: Decodable, Sendable {
    let success: Bool
    let message: String
    let data: [Guardian]
    let meta, errors: Errors
    
    func guardianListEntity() -> [GuardianEntity] {
        data.map { $0.toEntity() }
    }
}

// MARK: - Datum
struct Guardian: Decodable, Sendable {
    let id, fullName, email, phone: String
    let relationshipLabel, status, invitedAt, createdAt: String
    let updatedAt: String
    let accessLevel: String?
    let hasAccount: Bool?
    let linkedAt: String?
    let sosReady: Bool?
    let sosBlockers: [String]?

    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case email, phone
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
    }
    
    func toEntity() -> GuardianEntity {
        return GuardianEntity(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone,
            relationship: relationshipLabel,
            status: status,
            accessLevel: accessLevel,
            invitedAt: invitedAt,
            hasAccount: hasAccount ?? false,
            linkedAt: linkedAt,
            sosReady: sosReady ?? true,
            sosBlockers: sosBlockers ?? []
        )
    }
    
}
/*
 parsedError: {
     data =     (
                 {
             id = "1bb27a90-885a-4695-b8af-decb542904eb";
             "invited_at" = "2026-09-24T01:18:30.331031";
             "relationship_label" = Self;
             requester =             {
                 email = "Dilshad.haidari@gmail.com";
                 "full_name" = "Aman kumar";
                 id = "1a718127-3d68-4c0f-b2e2-76db5dc4f9b6";
                 phone = "+918083170499";
             };
             status = invited;
         }
     );
     errors = "<null>";
     message = "You have 1 pending invitation(s)";
     meta =     {
         count = 1;
     };
     success = 1;
 }
 
 */
