//
//  DataTests.swift
//  Networking-Library_iOS
//

import XCTest
import CryptoKit
@testable import Data

final class DataTests: XCTestCase {
    func testSPKI() {
        let privateKey = P256.Signing.PrivateKey()
        let publicKey = privateKey.publicKey
        let x963 = publicKey.x963Representation
        
        // P-256 SPKI Header (26 bytes)
        let spkiHeader = Data([
            0x30, 0x59, // SEQUENCE, 89 bytes
            0x30, 0x13, // SEQUENCE (AlgorithmIdentifier), 19 bytes
            0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, // OID 1.2.840.10045.2.1 (id-ecPublicKey)
            0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07, // OID 1.2.840.10045.3.1.7 (secp256r1)
            0x03, 0x42, 0x00 // BIT STRING, 66 bytes (0 unused bits)
        ])
        
        let spkiDer = spkiHeader + x963
        XCTAssertEqual(spkiDer.count, 91)
        print("SPKI Base64: \(spkiDer.base64EncodedString())")
    }

    func testRegisterAccountDTODecodingWithActualApiResponse() throws {
        let jsonString = """
        {
            "data": {
                "user": {
                    "biometric_enabled": 0,
                    "created_at": "2026-09-14T01:02:35.870308",
                    "email": "Mail2dilshadali@gmail.com",
                    "emergency_contacts": [
                        {
                            "id": "34f530e6-45a4-4478-b49d-371f01aa5ae6",
                            "name": "Emergency Contact 1",
                            "phone": "+917827543536",
                            "priority": 1,
                            "relationship_label": "Primary Contact"
                        }
                    ],
                    "full_name": "Mani Raj",
                    "gender": "Male",
                    "id": "13ecd4bf-92b2-4345-a721-388a328894cf",
                    "phone": "+919569569560",
                    "phone_verified": 0,
                    "updated_at": "2026-09-14T01:02:35.870319"
                }
            },
            "errors": null,
            "message": "Account created! Please verify your phone number with the OTP sent to your mobile.",
            "meta": {
                "debug_otp": 389212
            },
            "success": true
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(RegisterAccountDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Account created! Please verify your phone number with the OTP sent to your mobile.")
        XCTAssertEqual(dto.data.user.id, "13ecd4bf-92b2-4345-a721-388a328894cf")
        XCTAssertEqual(dto.data.user.fullName, "Mani Raj")
        XCTAssertEqual(dto.data.user.email, "Mail2dilshadali@gmail.com")
        XCTAssertEqual(dto.data.user.phone, "+919569569560")
        XCTAssertEqual(dto.data.user.gender, "Male")
        XCTAssertFalse(dto.data.user.biometricEnabled)
        XCTAssertFalse(dto.data.user.phoneVerified)
        XCTAssertEqual(dto.data.user.emergencyContacts.count, 1)
        XCTAssertEqual(dto.meta?.debugOtp, "389212")

        let entity = dto.toEntity()
        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.user.fullName, "Mani Raj")
        XCTAssertEqual(entity.metaEntity?.otp, "389212")
    }

    func testRegisterAccountDTODecodingWithBooleansAndNullMeta() throws {
        let jsonString = """
        {
            "data": {
                "user": {
                    "biometric_enabled": true,
                    "created_at": "2026-09-14T01:02:35.870308",
                    "email": "test@example.com",
                    "emergency_contacts": [],
                    "full_name": "Test User",
                    "gender": "Female",
                    "id": "abc-123",
                    "phone": "+911234567890",
                    "phone_verified": true
                }
            },
            "errors": null,
            "message": "Success",
            "meta": null,
            "success": true
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(RegisterAccountDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertTrue(dto.data.user.biometricEnabled)
        XCTAssertTrue(dto.data.user.phoneVerified)
        XCTAssertNil(dto.meta)

        let entity = dto.toEntity()
        XCTAssertNil(entity.metaEntity?.otp)
    }

    func testAddGuardianResponseDTODecoding() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "g-123",
            "full_name": "Rohan Sharma",
            "email": "rohan@example.com",
            "phone": "+919876543213",
            "relationship_label": "Brother",
            "status": "invited",
            "invited_at": "2026-09-14T02:19:09.311Z",
            "created_at": "2026-09-14T02:19:09.311Z",
            "updated_at": "2026-09-14T02:19:09.311Z"
          },
          "meta": {},
          "errors": {}
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(AddGuardianResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Request completed successfully")
        XCTAssertEqual(dto.data.id, "g-123")
        XCTAssertEqual(dto.data.fullName, "Rohan Sharma")
        XCTAssertEqual(dto.data.email, "rohan@example.com")
        XCTAssertEqual(dto.data.phone, "+919876543213")
        XCTAssertEqual(dto.data.relationshipLabel, "Brother")
        XCTAssertEqual(dto.data.status, "invited")

        let entity = dto.toEntity()
        XCTAssertEqual(entity.id, "g-123")
        XCTAssertEqual(entity.fullName, "Rohan Sharma")
        XCTAssertEqual(entity.email, "rohan@example.com")
        XCTAssertEqual(entity.phone, "+919876543213")
        XCTAssertEqual(entity.relationship, "Brother")
        XCTAssertEqual(entity.status, .invited)
    }

    func testAcceptGuardianResponseDTODecoding() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "guardian-456",
            "full_name": "Aanya Sharma",
            "email": "aanya@example.com",
            "phone": "+14155550188",
            "relationship_label": "Mother",
            "status": "invited",
            "invited_at": "2026-09-25T03:51:11.277Z",
            "created_at": "2026-09-25T03:51:11.277Z",
            "updated_at": "2026-09-25T03:51:11.277Z"
          },
          "meta": {},
          "errors": {}
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(AcceptGuardianResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Request completed successfully")
        XCTAssertEqual(dto.data.id, "guardian-456")
        XCTAssertEqual(dto.data.fullName, "Aanya Sharma")
        XCTAssertEqual(dto.data.email, "aanya@example.com")
        XCTAssertEqual(dto.data.phone, "+14155550188")
        XCTAssertEqual(dto.data.relationshipLabel, "Mother")
        XCTAssertEqual(dto.data.status, "invited")

        let entity = dto.toEntity()
        XCTAssertEqual(entity.id, "guardian-456")
        XCTAssertEqual(entity.fullName, "Aanya Sharma")
        XCTAssertEqual(entity.email, "aanya@example.com")
        XCTAssertEqual(entity.phone, "+14155550188")
        XCTAssertEqual(entity.relationship, "Mother")
        XCTAssertEqual(entity.status, .invited)
    }

    func testGrantConsentResponseDTODecoding() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "consent-789",
            "subject_type": "guardian",
            "subject_id": "guardian-123",
            "scope": "journey",
            "level": "journey_only",
            "granted_at": "2026-09-28T06:58:03.329Z",
            "revoked_at": null
          },
          "meta": {},
          "errors": {}
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(GrantConsentResponseDTO.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "Request completed successfully")
        XCTAssertEqual(dto.data.id, "consent-789")
        XCTAssertEqual(dto.data.subjectType, "guardian")
        XCTAssertEqual(dto.data.subjectId, "guardian-123")
        XCTAssertEqual(dto.data.scope, "journey")
        XCTAssertEqual(dto.data.level, "journey_only")
        XCTAssertEqual(dto.data.grantedAt, "2026-09-28T06:58:03.329Z")
        XCTAssertNil(dto.data.revokedAt)

        let entity = dto.toEntity()
        XCTAssertEqual(entity.id, "consent-789")
        XCTAssertEqual(entity.subjectType, "guardian")
        XCTAssertEqual(entity.subjectId, "guardian-123")
        XCTAssertEqual(entity.scope, "journey")
        XCTAssertEqual(entity.level, "journey_only")
        XCTAssertEqual(entity.grantedAt, "2026-09-28T06:58:03.329Z")
        XCTAssertNil(entity.revokedAt)
    }

    func testInvitationResponseDTODecoding() throws {
        let jsonString = """
        {
            "data": [
                {
                    "id": "1bb27a90-885a-4695-b8af-decb542904eb",
                    "invited_at": "2026-09-24T01:18:30.331031",
                    "relationship_label": "Self",
                    "requester": {
                        "email": "Dilshad.haidari@gmail.com",
                        "full_name": "Aman kumar",
                        "id": "1a718127-3d68-4c0f-b2e2-76db5dc4f9b6",
                        "phone": "+918083170499"
                    },
                    "status": "invited"
                }
            ],
            "errors": null,
            "message": "You have 1 pending invitation(s)",
            "meta": {
                "count": 1
            },
            "success": true
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(InvitationResponse.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "You have 1 pending invitation(s)")
        XCTAssertEqual(dto.data.count, 1)

        let item = dto.data[0]
        XCTAssertEqual(item.id, "1bb27a90-885a-4695-b8af-decb542904eb")
        XCTAssertEqual(item.invitedAt, "2026-09-24T01:18:30.331031")
        XCTAssertEqual(item.relationshipLabel, "Self")
        XCTAssertEqual(item.requester.id, "1a718127-3d68-4c0f-b2e2-76db5dc4f9b6")
        XCTAssertEqual(item.requester.fullName, "Aman kumar")
        XCTAssertEqual(item.requester.email, "Dilshad.haidari@gmail.com")
        XCTAssertEqual(item.requester.phone, "+918083170499")
        XCTAssertEqual(item.status, "invited")

        let entities = dto.requesterListEntity()
        XCTAssertEqual(entities.count, 1)
        let entity = entities[0]
        XCTAssertEqual(entity.id, "1bb27a90-885a-4695-b8af-decb542904eb")
        XCTAssertEqual(entity.requesterId, "1a718127-3d68-4c0f-b2e2-76db5dc4f9b6")
        XCTAssertEqual(entity.fullName, "Aman kumar")
        XCTAssertEqual(entity.email, "Dilshad.haidari@gmail.com")
        XCTAssertEqual(entity.phone, "+918083170499")
        XCTAssertEqual(entity.relationship, "Self")
        XCTAssertEqual(entity.status, "invited")
        XCTAssertEqual(entity.permission, .always)
        XCTAssertEqual(entity.permissions, .always)
    }

    func testInvitationResponseDTODecodingWithNullData() throws {
        let jsonString = """
        {
            "data": null,
            "errors": null,
            "message": "No pending invitations",
            "meta": null,
            "success": true
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(InvitationResponse.self, from: data)

        XCTAssertTrue(dto.success)
        XCTAssertEqual(dto.message, "No pending invitations")
        XCTAssertTrue(dto.data.isEmpty)
        XCTAssertTrue(dto.requesterListEntity().isEmpty)
    }

    func testDefaultResponseDTODecodingForgotPinResponseWithDataDebugOTP() throws {
        let jsonString = """
        {
            "success": true,
            "message": "If that number is registered, we've sent a verification code to it.",
            "data": {
                "debug_otp": "164263"
            },
            "meta": null,
            "errors": null
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(DefaultResponseDTO.self, from: data)
        let entity = dto.toEntity()

        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.message, "If that number is registered, we've sent a verification code to it.")
        XCTAssertEqual(entity.metaEntity?.otp, "164263")
    }

    func testDefaultResponseDTODecodingMetaDebugOTPWhenDataIsUnrelated() throws {
        let jsonString = """
        {
            "success": true,
            "message": "Request completed successfully",
            "data": {
                "device_id": "device-123"
            },
            "meta": {
                "debug_otp": 389212
            },
            "errors": null
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(DefaultResponseDTO.self, from: data)
        let entity = dto.toEntity()

        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.metaEntity?.otp, "389212")
    }

    func testDefaultResponseDTODecodingEmptyMetaFallsBackToDataOTP() throws {
        let jsonString = """
        {
            "success": true,
            "message": "OTP sent",
            "data": {
                "otp": "778899"
            },
            "meta": {},
            "errors": null
        }
        """

        let data = jsonString.data(using: .utf8)!
        let dto = try JSONDecoder().decode(DefaultResponseDTO.self, from: data)
        let entity = dto.toEntity()

        XCTAssertEqual(entity.metaEntity?.otp, "778899")
    }

    func testAuthRepoImplForgotPinExtractsDebugOTPFromData() async throws {
        let jsonString = """
        {
            "success": true,
            "message": "If that number is registered, we've sent a verification code to it.",
            "data": {
                "debug_otp": "164263"
            },
            "meta": null,
            "errors": null
        }
        """
        let stubClient = StubNetworkClient(responseData: jsonString.data(using: .utf8)!)
        let repo = AuthRepoImpl(networkClient: stubClient)

        let entity = try await repo.forgotPin(phone: "+919595959595")

        XCTAssertEqual(stubClient.lastRequestPath, "api/v1/auth/forgot-pin")
        XCTAssertEqual(stubClient.lastParameters?["phone"] as? String, "+919595959595")
        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.metaEntity?.otp, "164263")
    }

    func testAddGuardianResponseDTODecodingWithMetaDebugOTP() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "g-123",
            "full_name": "Rohan Sharma",
            "email": "rohan@example.com",
            "phone": "+919876543213",
            "relationship_label": "Brother",
            "status": "invited"
          },
          "meta": {
            "debug_otp": 456789
          },
          "errors": {}
        }
        """

        let dto = try JSONDecoder().decode(AddGuardianResponseDTO.self, from: jsonString.data(using: .utf8)!)
        let entity = dto.toEntity()

        XCTAssertEqual(entity.id, "g-123")
        XCTAssertEqual(entity.status, .invited)
        XCTAssertEqual(entity.debugOTP, "456789")
    }

    func testAddGuardianResponseDTODecodingWithDataDebugOTP() throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "g-124",
            "full_name": "Aanya Sharma",
            "email": "aanya@example.com",
            "phone": "+919876543214",
            "relationship_label": "Sister",
            "status": "invited",
            "debug_otp": "654321"
          },
          "meta": null,
          "errors": null
        }
        """

        let dto = try JSONDecoder().decode(AddGuardianResponseDTO.self, from: jsonString.data(using: .utf8)!)
        let entity = dto.toEntity()

        XCTAssertEqual(entity.id, "g-124")
        XCTAssertEqual(entity.debugOTP, "654321")
    }

    func testGetMyProfileDTODecodingMapsEmergencyContactsSortedByPriority() throws {
        let jsonString = """
        {
          "success": 1,
          "message": "Profile retrieved successfully",
          "data": {
            "id": "2d7f295d-99d7-4237-bb02-ac2feb2708c4",
            "full_name": "Sandeep kumar",
            "email": "Sand@email.com",
            "phone": "+919595959595",
            "gender": "Male",
            "biometric_enabled": 1,
            "phone_verified": 1,
            "created_at": "2026-08-29T05:32:18.656608",
            "emergency_contacts": [
              {
                "id": "ec-2",
                "name": "Emergency Contact 2",
                "phone": "+919888888888",
                "priority": 2,
                "relationship_label": "Sister"
              },
              {
                "id": "9b8a7fb0-b150-4fb6-99f0-49535c7d98b5",
                "name": "Emergency Contact 1",
                "phone": "+919439439439",
                "priority": 1,
                "relationship_label": "Primary Contact"
              }
            ]
          },
          "meta": null,
          "errors": null
        }
        """

        let dto = try JSONDecoder().decode(GetMyProfileDTO.self, from: jsonString.data(using: .utf8)!)
        let entity = dto.toEntity()

        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.user.fullName, "Sandeep kumar")
        XCTAssertEqual(entity.user.emergencyContacts.count, 2)
        XCTAssertEqual(entity.user.emergencyContacts[0].id, "9b8a7fb0-b150-4fb6-99f0-49535c7d98b5")
        XCTAssertEqual(entity.user.emergencyContacts[0].name, "Emergency Contact 1")
        XCTAssertEqual(entity.user.emergencyContacts[0].phone, "+919439439439")
        XCTAssertEqual(entity.user.emergencyContacts[0].priority, 1)
        XCTAssertEqual(entity.user.emergencyContacts[0].relationshipLabel, "Primary Contact")
        XCTAssertEqual(entity.user.emergencyContacts[1].id, "ec-2")
        XCTAssertEqual(entity.user.emergencyContacts[1].priority, 2)
    }

    func testUpdateGuardianRequestAndResponseDTODecoding() async throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": {
            "id": "guardian-999",
            "full_name": "Rohan Sharma",
            "email": "rohan@example.com",
            "phone": "+919876543213",
            "relationship_label": "Brother",
            "access_level": "journey_only",
            "status": "invited",
            "invited_at": "2026-12-20T08:30:26.322Z",
            "has_account": false,
            "linked_at": null,
            "sos_ready": true,
            "sos_blockers": ["Pending invite acceptance"],
            "created_at": "2026-12-20T08:30:26.322Z",
            "updated_at": "2026-12-20T08:30:26.322Z"
          },
          "meta": {},
          "errors": {}
        }
        """

        let request = UpdateGuardianRequest(
            guardianId: "guardian-999",
            fullName: "Rohan Sharma",
            phone: "+919876543213",
            relationshipLabel: "Brother",
            accessLevel: "journey_only"
        )
        XCTAssertEqual(request.path, "api/v1/user/guardians/guardian-999")
        XCTAssertEqual(request.methodType, .PATCH)
        XCTAssertEqual(request.parameters?["full_name"] as? String, "Rohan Sharma")
        XCTAssertEqual(request.parameters?["phone"] as? String, "+919876543213")
        XCTAssertEqual(request.parameters?["relationship_label"] as? String, "Brother")
        XCTAssertEqual(request.parameters?["access_level"] as? String, "journey_only")

        let stubClient = StubNetworkClient(responseData: jsonString.data(using: .utf8)!)
        let repo = MainRepositoryImpl(networkClient: stubClient)
        let entity = try await repo.updateGuardian(
            guardianId: "guardian-999",
            fullName: "Rohan Sharma",
            phone: "+919876543213",
            relationship: "Brother",
            accessLevel: "journey_only"
        )

        XCTAssertEqual(stubClient.lastRequestPath, "api/v1/user/guardians/guardian-999")
        XCTAssertEqual(entity.id, "guardian-999")
        XCTAssertEqual(entity.permission, .journeyOnly)
        XCTAssertEqual(entity.status, .invited)
        XCTAssertFalse(entity.hasAccount)
        XCTAssertNil(entity.linkedAt)
        XCTAssertTrue(entity.sosReady)
        XCTAssertEqual(entity.sosBlockers, ["Pending invite acceptance"])
    }

    func testDeleteGuardianRequestAndDefaultNullDataResponse() async throws {
        let jsonString = """
        {
          "success": true,
          "message": "Request completed successfully",
          "data": null,
          "meta": {},
          "errors": {}
        }
        """

        let request = DeleteGuardianRequest(guardianId: "guardian-999")
        XCTAssertEqual(request.path, "api/v1/user/guardians/guardian-999")
        XCTAssertEqual(request.methodType, .DELETE)
        XCTAssertNil(request.parameters)

        let stubClient = StubNetworkClient(responseData: jsonString.data(using: .utf8)!)
        let repo = MainRepositoryImpl(networkClient: stubClient)
        let entity = try await repo.deleteGuardian(guardianId: "guardian-999")

        XCTAssertEqual(stubClient.lastRequestPath, "api/v1/user/guardians/guardian-999")
        XCTAssertTrue(entity.success)
        XCTAssertEqual(entity.message, "Request completed successfully")
    }
}

private final class StubNetworkClient: NetworkClient, @unchecked Sendable {
    let responseData: Data
    private(set) var lastRequestPath: String?
    private(set) var lastParameters: [String: Any]?

    init(responseData: Data) {
        self.responseData = responseData
    }

    func execute<T>(_ request: RequestProtocol) async throws -> T where T: Decodable & Sendable {
        lastRequestPath = request.path
        lastParameters = request.parameters
        return try JSONDecoder().decode(T.self, from: responseData)
    }
}

