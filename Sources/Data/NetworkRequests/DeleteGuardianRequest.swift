//
//  DeleteGuardianRequest.swift
//  Data
//

import Foundation

struct DeleteGuardianRequest: RequestProtocol {
    let guardianId: String

    var path: String {
        "api/v1/user/guardians/\(guardianId)"
    }

    var methodType: HTTPMethodType {
        .DELETE
    }

    var parameters: [String: Any]? {
        nil
    }
}
