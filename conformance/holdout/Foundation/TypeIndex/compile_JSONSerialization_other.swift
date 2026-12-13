// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_JSONSerialization_other(_ r: Recorder) {
    let type: Any.Type = JSONSerialization.self
    r.record("isType", type == type)
}
