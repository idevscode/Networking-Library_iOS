//
//  InvitationResponse.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 13/10/26.
//


import Foundation
import Domain

struct InvitationResponse: Codable {
    let data: [Invitation]
    let message: String
    let meta: InvitationMeta?
    let success: Bool

    private enum CodingKeys: String, CodingKey {
        case data
        case message
        case meta
        case success
    }

    init(data: [Invitation], message: String, meta: InvitationMeta?, success: Bool) {
        self.data = data
        self.message = message
        self.meta = meta
        self.success = success
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.data = try container.decodeIfPresent([Invitation].self, forKey: .data) ?? []
        self.message = try container.decode(String.self, forKey: .message)
        self.meta = try container.decodeIfPresent(InvitationMeta.self, forKey: .meta)
        self.success = try container.decode(Bool.self, forKey: .success)
    }
    
    func requesterListEntity() -> [GuardianRequesterEntity] {
        return data.map { model in
            GuardianRequesterEntity(
                id: model.id,
                requesterId: model.requester.id,
                fullName: model.requester.fullName,
                email: model.requester.email ?? "",
                phone: model.requester.phone ?? "",
                relationship: model.relationshipLabel ?? "",
                status: model.status
            )
        }
    }
}

struct Invitation: Codable, Identifiable {
    let id: String
    let invitedAt: String?
    let relationshipLabel: String?
    let requester: InvitationRequester
    let status: String

    enum CodingKeys: String, CodingKey {
        case id
        case invitedAt = "invited_at"
        case relationshipLabel = "relationship_label"
        case requester
        case status
    }
}

struct InvitationRequester: Codable {
    let email: String?
    let fullName: String
    let id: String
    let phone: String?

    enum CodingKeys: String, CodingKey {
        case email
        case fullName = "full_name"
        case id
        case phone
    }
}

struct InvitationMeta: Codable {
    let count: Int?
}
