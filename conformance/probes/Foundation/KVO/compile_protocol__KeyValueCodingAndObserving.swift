// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_protocol__KeyValueCodingAndObserving(_ r: Recorder) {
    let type: Any.Type = (any _KeyValueCodingAndObserving).self
    _ = type
    r.record("compiled", true)
}
