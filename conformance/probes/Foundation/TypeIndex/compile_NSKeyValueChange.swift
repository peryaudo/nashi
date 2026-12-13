// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueChange(_ r: Recorder) {
    let type: Any.Type = NSKeyValueChange.self
    _ = type
    r.record("compiled", true)
}
