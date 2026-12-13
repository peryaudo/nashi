// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivityDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUserActivityDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSUserActivityDelegate).self
    _ = type
    r.record("compiled", true)
}
