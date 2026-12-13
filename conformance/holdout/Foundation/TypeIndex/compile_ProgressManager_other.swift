// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressManager: records whether the runtime is at iOS 26.0, one major below the documented introduction version.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressManager_other(_ r: Recorder) {
    var atLeast26 = false
    if #available(iOS 26.0, macOS 26.0, *) { atLeast26 = true }
    r.record("previousMajorReached", atLeast26)
}
