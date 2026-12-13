// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueOperator_other(_ r: Recorder) {
    let type: Any.Type = NSKeyValueOperator.self
    r.record("isType", type == type)
}
