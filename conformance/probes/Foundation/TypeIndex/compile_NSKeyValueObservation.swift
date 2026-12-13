// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservation: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueObservation(_ r: Recorder) {
    let type: AnyObject.Type = NSKeyValueObservation.self
    _ = type
    r.record("compiled", true)
}
