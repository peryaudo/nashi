// SPDX-License-Identifier: Apache-2.0
// Probe of ProgressManager: not in the SDK the oracle builds with; records whether the runtime has the type by name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressManager(_ r: Recorder) {
    r.record("present", NSClassFromString("Foundation.ProgressManager") != nil)
}
