// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressReporter: not in the SDK the oracle builds with; records whether the runtime has the type by name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressReporter(_ r: Recorder) {
    r.record("present", NSClassFromString("Foundation.ProgressReporter") != nil)
}
