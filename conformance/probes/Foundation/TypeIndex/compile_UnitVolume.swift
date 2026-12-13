// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitVolume: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitVolume(_ r: Recorder) {
    let type: AnyObject.Type = UnitVolume.self
    _ = type
    r.record("compiled", true)
}
