// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitPower as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitPower_other(_ r: Recorder) {
    let type: Any.Type = UnitPower.self
    r.record("isType", type == type)
}
