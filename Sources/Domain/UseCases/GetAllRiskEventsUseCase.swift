//
//  GetAllRiskEventsUseCase.swift
//  Domain
//
//  Returns all risk events for the authenticated user across all journeys.
//  Used by the Alerts & History screen to build the full safety timeline.
//

import Foundation

public final class GetAllRiskEventsUseCase: Sendable {
    private let repository: RiskDetectionRepository

    public init(repository: RiskDetectionRepository) {
        self.repository = repository
    }

    public func execute() async throws -> [RiskEventEntity] {
        return try await repository.getAllRiskEvents()
    }
}
