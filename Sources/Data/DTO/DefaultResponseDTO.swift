//
//  VerifyOTPDTO.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 29/08/26.
//
/*
{
  "success": true,
  "message": "Request completed successfully",
  "data": null,
  "meta": {},
  "errors": {}
}
*/
import Foundation
import Domain

nonisolated struct DefaultResponseDTO: Decodable, Sendable {
    let success: Bool
    let message: String
    let data: MetaDTO?
    let meta: MetaDTO?
//    let errors: [String: Any]

    private enum CodingKeys: String, CodingKey {
        case success
        case message
        case data
        case meta
    }

    init(success: Bool, message: String, data: MetaDTO? = nil, meta: MetaDTO? = nil) {
        self.success = success
        self.message = message
        self.data = data
        self.meta = meta
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.success = try container.decode(Bool.self, forKey: .success)
        self.message = try container.decode(String.self, forKey: .message)
        self.data = try? container.decodeIfPresent(MetaDTO.self, forKey: .data)
        self.meta = try? container.decodeIfPresent(MetaDTO.self, forKey: .meta)
    }

    func toEntity() -> DefaultEntity {
        let resolvedOTP = meta?.debugOtp ?? data?.debugOtp
        let resolvedMeta = (resolvedOTP != nil || meta != nil || data != nil)
            ? MetaEntity(otp: resolvedOTP)
            : nil
        return DefaultEntity(success: success, message: message, meta: resolvedMeta)
    }
}
