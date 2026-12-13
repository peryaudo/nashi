// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChangeKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueChangeKey(_ r: Recorder) {
    let type: Any.Type = NSKeyValueChangeKey.self
    _ = type
    r.record("compiled", true)
}
