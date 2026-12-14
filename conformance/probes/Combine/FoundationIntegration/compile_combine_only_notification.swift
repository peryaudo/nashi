// SPDX-License-Identifier: Apache-2.0
// Spec memo M2.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_combine_only_notification(_ r: Recorder) {
    func check() {
        _ = NotificationCenter.default.publisher(for: .init("event"))
    }
    _ = check
    r.record("compiles", true)
}
