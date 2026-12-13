// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueChange as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueChange_other(_ r: Recorder) {
    let type: Any.Type = NSKeyValueChange.self
    r.record("isType", type == type)
}
