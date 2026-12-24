// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

private func references() {
    let _: () -> DCDevice = { DCDevice.current }
    let _: (DCDevice) -> Bool = { $0.isSupported }
    let _: (DCDevice, @escaping @Sendable (Data?, (any Error)?) -> Void) -> Void = {
        $0.generateToken(completionHandler: $1)
    }
    let _: (DCDevice) async throws -> Data = { try await $0.generateToken() }
}

@MainActor
func probe_DeviceCheck_AppAttest_compile_device_members(_ r: Recorder) {
    references()
    r.record("compiles", true)
}
