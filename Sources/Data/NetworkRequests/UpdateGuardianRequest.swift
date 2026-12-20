//
//  UpdateGuardianRequest.swift
//  Data
//

import Foundation

struct UpdateGuardianRequest: RequestProtocol {
    let guardianId: String
    let fullName: String
    let phone: String
    let relationshipLabel: String
    let accessLevel: String

    var path: String {
        "api/v1/user/guardians/\(guardianId)"
    }

    var methodType: HTTPMethodType {
        .PATCH
    }

    var parameters: [String: Any]? {
        [
            "full_name": fullName,
            "phone": phone,
            "relationship_label": relationshipLabel,
            "access_level": accessLevel
        ]
    }
}
