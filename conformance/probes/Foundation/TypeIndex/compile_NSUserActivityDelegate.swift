// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivityDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUserActivityDelegate(_ r: Recorder) {
    func check<T: NSUserActivityDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
