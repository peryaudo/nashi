// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_simulator_support_flags(_ r: Recorder) {
    r.record("appAttest", DCAppAttestService.shared.isSupported)
    r.record("device", DCDevice.current.isSupported)
}
