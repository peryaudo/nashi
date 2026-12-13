// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitSpeed: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitSpeed(_ r: Recorder) {
    let type: AnyObject.Type = UnitSpeed.self
    _ = type
    r.record("compiled", true)
}
