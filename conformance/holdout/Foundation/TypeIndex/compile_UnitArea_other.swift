// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitArea as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitArea_other(_ r: Recorder) {
    let type: Any.Type = UnitArea.self
    r.record("isType", type == type)
}
