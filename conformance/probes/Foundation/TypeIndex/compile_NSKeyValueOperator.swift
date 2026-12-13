// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueOperator(_ r: Recorder) {
    let type: Any.Type = NSKeyValueOperator.self
    _ = type
    r.record("compiled", true)
}
