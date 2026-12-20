//
//  VerifyOTPEntity.swift
//  Networking-Library_iOS
//
//  Created by Dilshad Haidari on 29/08/26.
//

public struct DefaultEntity: Sendable {
    public let success: Bool
    public let message: String
    public let metaEntity: MetaEntity?
    
    public init(success: Bool, message: String, meta: MetaEntity? = nil) {
        self.success = success
        self.message = message
        self.metaEntity = meta
    }
}
