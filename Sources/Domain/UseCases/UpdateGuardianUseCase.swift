//
//  UpdateGuardianUseCase.swift
//  Domain
//

import Foundation

public final class UpdateGuardianUseCase {
    private let repository: MainRepository

    public init(repository: MainRepository) {
        self.repository = repository
    }

    public func execute(
        guardianId: String,
        fullName: String,
        phone: String,
        relationship: String,
        accessLevel: String
    ) async throws -> GuardianEntity {
        try await repository.updateGuardian(
            guardianId: guardianId,
            fullName: fullName,
            phone: phone,
            relationship: relationship,
            accessLevel: accessLevel
        )
    }
}
