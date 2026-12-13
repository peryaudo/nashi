// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressReporter: records whether the runtime is at iOS 26.0, one major below the documented introduction version.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressReporter_previous(_ r: Recorder) {
    var atLeast26 = false
    if #available(iOS 26.0, macOS 26.0, *) { atLeast26 = true }
    r.record("previousMajorReached", atLeast26)
}
