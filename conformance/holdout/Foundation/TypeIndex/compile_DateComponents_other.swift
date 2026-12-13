// SPDX-License-Identifier: Apache-2.0
// Compile probe of DateComponents as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DateComponents_other(_ r: Recorder) {
    let type: Any.Type = DateComponents.self
    r.record("isType", type == type)
}
