// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

private func references() {
    let _: () -> DCAppAttestService = { DCAppAttestService.shared }
    let _: (DCAppAttestService) -> Bool = { $0.isSupported }
    let _: (DCAppAttestService, @escaping @Sendable (String?, (any Error)?) -> Void) -> Void = {
        $0.generateKey(completionHandler: $1)
    }
    let _: (DCAppAttestService) async throws -> String = { try await $0.generateKey() }
    let _: (DCAppAttestService, String, Data, @escaping @Sendable (Data?, (any Error)?) -> Void) -> Void = {
        $0.attestKey($1, clientDataHash: $2, completionHandler: $3)
    }
    let _: (DCAppAttestService, String, Data) async throws -> Data = {
        try await $0.attestKey($1, clientDataHash: $2)
    }
    let _: (DCAppAttestService, String, Data, @escaping @Sendable (Data?, (any Error)?) -> Void) -> Void = {
        $0.generateAssertion($1, clientDataHash: $2, completionHandler: $3)
    }
    let _: (DCAppAttestService, String, Data) async throws -> Data = {
        try await $0.generateAssertion($1, clientDataHash: $2)
    }
}

@MainActor
func probe_DeviceCheck_AppAttest_compile_service_members(_ r: Recorder) {
    references()
    r.record("compiles", true)
}
