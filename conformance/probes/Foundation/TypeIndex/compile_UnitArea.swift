// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitArea: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitArea(_ r: Recorder) {
    let type: AnyObject.Type = UnitArea.self
    _ = type
    r.record("compiled", true)
}
