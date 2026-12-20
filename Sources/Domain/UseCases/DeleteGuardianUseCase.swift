//
//  DeleteGuardianUseCase.swift
//  Domain
//

import Foundation

public final class DeleteGuardianUseCase {
    private let repository: MainRepository

    public init(repository: MainRepository) {
        self.repository = repository
    }

    public func execute(guardianId: String) async throws -> DefaultEntity {
        try await repository.deleteGuardian(guardianId: guardianId)
    }
}
