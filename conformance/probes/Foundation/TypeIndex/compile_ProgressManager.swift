// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressManager: the name is not writable with the SDK the oracle builds with; records whether the runtime is at the documented introduction version (iOS 27.0).
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressManager(_ r: Recorder) {
    var atLeast27 = false
    if #available(iOS 27.0, macOS 27.0, *) { atLeast27 = true }
    r.record("introducedVersionReached", atLeast27)
}
