// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_compile_main_actor_calls(_ r: Recorder) {
    let _: @MainActor () async throws -> Void = {
        _ = try await DCAppAttestService.shared.generateKey()
        _ = try await DCAppAttestService.shared.attestKey("key", clientDataHash: Data(count: 32))
        _ = try await DCAppAttestService.shared.generateAssertion("key", clientDataHash: Data(count: 32))
        _ = try await DCDevice.current.generateToken()
    }
    r.record("compiles", true)
}
