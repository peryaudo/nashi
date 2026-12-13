// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitDispersion: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitDispersion(_ r: Recorder) {
    let type: AnyObject.Type = UnitDispersion.self
    _ = type
    r.record("compiled", true)
}
