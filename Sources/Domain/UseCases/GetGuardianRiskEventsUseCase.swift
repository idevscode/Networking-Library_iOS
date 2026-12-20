//
//  GetGuardianRiskEventsUseCase.swift
//  Domain
//
//  Created by SafeCircle Team.
//

import Foundation

public protocol GetGuardianRiskEventsUseCase: Sendable {
    func execute() async throws -> [RiskEventEntity]
}

public final class DefaultGetGuardianRiskEventsUseCase: GetGuardianRiskEventsUseCase {
    private let repository: RiskDetectionRepository

    public init(repository: RiskDetectionRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [RiskEventEntity] {
        return try await repository.getGuardianRiskEvents()
    }
}

