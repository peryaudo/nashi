// SPDX-License-Identifier: Apache-2.0
// Compile probe of ProgressReporting: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ProgressReporting(_ r: Recorder) {
    func check<T: ProgressReporting>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
