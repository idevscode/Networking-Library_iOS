//
//  GuardianJourneyDataTests.swift
//  DataTests
//
//  Created by Dilshad Haidari on 18/10/26.
//

import XCTest
import Domain
@testable import Data

// MARK: - MockNetworkClient
private final class MockNetworkClient: NetworkClient, @unchecked Sendable {
    var executedRequest: RequestProtocol?
    var resultToReturn: Any?
    var errorToThrow: Error?

    func execute<T: Decodable & Sendable>(_ request: RequestProtocol) async throws -> T {
        self.executedRequest = request
        if let error = errorToThrow {
            throw error
        }
        guard let result = resultToReturn as? T else {
            fatalError("MockNetworkClient resultToReturn type mismatch or nil for type \(T.self)")
        }
        return result
    }
}

final class GuardianJourneyDataTests: XCTestCase {

    func testWatchingJourneyShareResponseDTODecoding() throws {
        let jsonString = """
        {
          "success": 1,
          "message": "Watch token issued",
          "data": {
            "guardian_id": "28b17989-65fc-4033-b1d9-7d21b624fed6",
            "guardian_name": "Sandeep kumar",
            "share_token": "token-test-123",
            "websocket_url": "/ws/journeys/2754b4c4-db4d-42f6-8fe9-7e6754afeef1?token=xyz",
            "expires_in_hours": 12
          },
          "meta": null,
          "errors": null
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(WatchingJourneyShareResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Watch token issued")
        XCTAssertEqual(dto.data?.guardianId, "28b17989-65fc-4033-b1d9-7d21b624fed6")
        XCTAssertEqual(dto.data?.guardianName, "Sandeep kumar")
        XCTAssertEqual(dto.data?.shareToken, "token-test-123")
        XCTAssertEqual(dto.data?.websocketUrl, "/ws/journeys/2754b4c4-db4d-42f6-8fe9-7e6754afeef1?token=xyz")
        XCTAssertEqual(dto.data?.expiresInHours, 12)

        let entities = dto.toEntity()
        XCTAssertEqual(entities.count, 1)
        XCTAssertEqual(entities[0].guardianId, "28b17989-65fc-4033-b1d9-7d21b624fed6")
        XCTAssertEqual(entities[0].guardianName, "Sandeep kumar")
        XCTAssertEqual(entities[0].shareToken, "token-test-123")
        XCTAssertEqual(entities[0].websocketUrl, "/ws/journeys/2754b4c4-db4d-42f6-8fe9-7e6754afeef1?token=xyz")
        XCTAssertEqual(entities[0].expiresInHours, 12)
    }

    func testJourneySharesResponseDTODecoding() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": [
            {
              "guardian_id": "guardian-123",
              "guardian_name": "Alice Smith",
              "share_token": "token-xyz-789",
              "websocket_url": "wss://api.safecircle.com/ws/journeys/shares",
              "expires_in_hours": 24
            }
          ],
          "meta": {},
          "errors": {}
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(JourneySharesResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Request completed successfully")
        XCTAssertEqual(dto.data?.count, 1)

        let share = dto.data?.first
        XCTAssertEqual(share?.guardianId, "guardian-123")
        XCTAssertEqual(share?.guardianName, "Alice Smith")
        XCTAssertEqual(share?.shareToken, "token-xyz-789")
        XCTAssertEqual(share?.websocketUrl, "wss://api.safecircle.com/ws/journeys/shares")
        XCTAssertEqual(share?.expiresInHours, 24)

        let entities = dto.toEntity()
        XCTAssertEqual(entities.count, 1)
        XCTAssertEqual(entities[0].id, "guardian-123")
        XCTAssertEqual(entities[0].guardianId, "guardian-123")
        XCTAssertEqual(entities[0].guardianName, "Alice Smith")
        XCTAssertEqual(entities[0].shareToken, "token-xyz-789")
        XCTAssertEqual(entities[0].websocketUrl, "wss://api.safecircle.com/ws/journeys/shares")
        XCTAssertEqual(entities[0].expiresInHours, 24)
    }

    func testJourneySharesResponseDTODecodingSingleDictionary() throws {
        let jsonString = """
        {
          "success": 1,
          "message": "Watch token issued",
          "data": {
            "guardian_id": "g-single",
            "guardian_name": "Single Guardian",
            "share_token": "tok-single",
            "websocket_url": "/ws/single",
            "expires_in_hours": 6
          }
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(JourneySharesResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.data?.count, 1)
        XCTAssertEqual(dto.data?.first?.guardianId, "g-single")
        XCTAssertEqual(dto.toEntity().count, 1)
    }

    func testJourneySharesResponseDTODecodingWithNullOrEmptyData() throws {
        let jsonStringEmptyData = """
        {
          "success": true,
          "message": "No shares active",
          "data": [],
          "meta": {},
          "errors": {}
        }
        """

        let emptyData = jsonStringEmptyData.data(using: .utf8)!
        let emptyDTO = try JSONDecoder().decode(JourneySharesResponseDTO.self, from: emptyData)
        XCTAssertTrue(emptyDTO.success)
        XCTAssertEqual(emptyDTO.toEntity().count, 0)

        let jsonStringNullData = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": null,
          "meta": {},
          "errors": {}
        }
        """

        let nullData = jsonStringNullData.data(using: .utf8)!
        let nullDTO = try JSONDecoder().decode(JourneySharesResponseDTO.self, from: nullData)
        XCTAssertTrue(nullDTO.success)
        XCTAssertEqual(nullDTO.toEntity().count, 0)
    }

    func testGetJourneySharesRequestProperties() {
        let guardianId = "test-guardian-999"
        let request = GetJourneySharesRequest(guardianId: guardianId)

        XCTAssertEqual(request.path, "api/v1/guardian/me/watching/test-guardian-999/journey-share")
        XCTAssertEqual(request.methodType, .POST)
        XCTAssertNil(request.parameters)
    }

    func testGuardianJourneyRepoImplSuccess() async throws {
        let mockClient = MockNetworkClient()
        let fakeShareDTO = WatchingJourneyShareResponseDTO(
            success: true,
            message: "Watch token issued",
            data: JourneyShareDTO(
                guardianId: "g-1",
                guardianName: "Bob",
                shareToken: "token-abc",
                websocketUrl: "wss://safecircle/ws",
                expiresInHours: 12
            )
        )
        mockClient.resultToReturn = fakeShareDTO

        let repo = GuardianJourneyRepoImpl(networkClient: mockClient)
        let shares = try await repo.getJourneyShares(guardianId: "guardian-456")

        XCTAssertEqual(mockClient.executedRequest?.path, "api/v1/guardian/me/watching/guardian-456/journey-share")
        XCTAssertEqual(mockClient.executedRequest?.methodType, .POST)
        XCTAssertEqual(shares.count, 1)
        XCTAssertEqual(shares[0].guardianId, "g-1")
        XCTAssertEqual(shares[0].guardianName, "Bob")
        XCTAssertEqual(shares[0].shareToken, "token-abc")
        XCTAssertEqual(shares[0].websocketUrl, "wss://safecircle/ws")
        XCTAssertEqual(shares[0].expiresInHours, 12)
    }

    func testGuardianJourneyRepoImplConvenienceGetShares() async throws {
        let mockClient = MockNetworkClient()
        let fakeShareDTO = WatchingJourneyShareResponseDTO(
            success: true,
            message: "Success",
            data: nil
        )
        mockClient.resultToReturn = fakeShareDTO

        let repo = GuardianJourneyRepoImpl(networkClient: mockClient)
        let shares = try await repo.getShares(journeyId: "journey-convenience")

        XCTAssertEqual(mockClient.executedRequest?.path, "api/v1/guardian/me/watching/journey-convenience/journey-share")
        XCTAssertEqual(mockClient.executedRequest?.methodType, .POST)
        XCTAssertEqual(shares.count, 0)
    }

    func testGuardianJourneyRepoImplThrowsError() async {
        let mockClient = MockNetworkClient()
        mockClient.errorToThrow = NetworkError.invalidResponse

        let repo = GuardianJourneyRepoImpl(networkClient: mockClient)

        do {
            _ = try await repo.getJourneyShares(guardianId: "journey-fail")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }

    func testSnapshotEventActiveWatchersDecoding() throws {
        let jsonString = """
        {
          "journey_id": "j-123",
          "status": "in_progress",
          "active_watchers": [
            {
              "guardian_id": "g-101",
              "name": "Sandeep Kumar",
              "role": "Father"
            },
            {
              "guardian_id": "g-102",
              "name": "Pooja Sharma",
              "role": "Mother"
            }
          ]
        }
        """
        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(JourneySnapshotEventDTO.self, from: data)
        let entity = dto.toEntity(fallbackId: "j-123")

        XCTAssertEqual(entity.activeWatchers.count, 2)
        XCTAssertEqual(entity.activeWatchers[0].guardianId, "g-101")
        XCTAssertEqual(entity.activeWatchers[0].name, "Sandeep Kumar")
        XCTAssertEqual(entity.activeWatchers[0].role, "Father")
        XCTAssertEqual(entity.activeWatchers[1].guardianId, "g-102")
        XCTAssertEqual(entity.activeWatchers[1].name, "Pooja Sharma")
    }

    func testWatchersEventDecoding() throws {
        let jsonString = """
        {
          "active_watchers": [
            {
              "guardian_id": "g-103",
              "guardian_name": "Rahul Verma"
            }
          ]
        }
        """
        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(JourneyWatchersEventDTO.self, from: data)
        let entities = dto.toEntities()

        XCTAssertEqual(entities.count, 1)
        XCTAssertEqual(entities[0].guardianId, "g-103")
        XCTAssertEqual(entities[0].name, "Rahul Verma")
    }

    func testSnapshotEventDecodingWithBattery() throws {
        let jsonString = """
        {
          "journey_id": "j-bat-1",
          "status": "in_progress",
          "battery_level": 88,
          "last_location": {
            "lat": 28.5355,
            "lng": 77.3910,
            "battery_level": 88,
            "recorded_at": "2026-10-24T12:00:00Z"
          }
        }
        """
        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(JourneySnapshotEventDTO.self, from: data)
        let entity = dto.toEntity(fallbackId: "j-bat-1")

        XCTAssertEqual(dto.batteryLevel, 88)
        XCTAssertEqual(dto.lastLocation?.batteryLevel, 88)
        XCTAssertEqual(entity.batteryLevel, 88)
        XCTAssertEqual(entity.lastLocation?.batteryLevel, 88)
    }

    func testLocationEventDecodingWithFlexibleBatteryKeys() throws {
        let jsonString1 = """
        {
          "lat": 28.5355,
          "lng": 77.3910,
          "battery": 74
        }
        """
        let dto1 = try JSONDecoder().decode(JourneyLocationEventDTO.self, from: jsonString1.data(using: .utf8)!)
        XCTAssertEqual(dto1.batteryLevel, 74)

        let jsonString2 = """
        {
          "lat": 28.5355,
          "lng": 77.3910,
          "battery_percentage": 52
        }
        """
        let dto2 = try JSONDecoder().decode(JourneyLocationEventDTO.self, from: jsonString2.data(using: .utf8)!)
        XCTAssertEqual(dto2.batteryLevel, 52)
    }

    func testEnvelopeWithoutDataFallback() throws {
        let jsonString = """
        {
          "event": "journey.location",
          "journey_id": "j-123",
          "lat": 28.5355,
          "lng": 77.3910,
          "battery_level": 91
        }
        """
        let data = jsonString.data(using: .utf8)!
        let envelope = try JSONDecoder().decode(JourneyWebSocketEnvelopeDTO.self, from: data)

        XCTAssertEqual(envelope.event, "journey.location")
        XCTAssertEqual(envelope.journeyId, "j-123")
        XCTAssertNotNil(envelope.rawData)

        if let raw = envelope.rawData {
            let locDTO = try JSONDecoder().decode(JourneyLocationEventDTO.self, from: raw)
            XCTAssertEqual(locDTO.batteryLevel, 91)
            XCTAssertEqual(locDTO.lat, 28.5355)
        }
    }
}
