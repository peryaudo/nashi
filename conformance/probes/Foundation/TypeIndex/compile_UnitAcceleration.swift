// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitAcceleration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitAcceleration(_ r: Recorder) {
    let type: AnyObject.Type = UnitAcceleration.self
    _ = type
    r.record("compiled", true)
}
