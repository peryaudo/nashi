// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitPower: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitPower(_ r: Recorder) {
    let type: AnyObject.Type = UnitPower.self
    _ = type
    r.record("compiled", true)
}
