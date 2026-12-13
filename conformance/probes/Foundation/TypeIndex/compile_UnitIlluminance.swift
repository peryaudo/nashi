// SPDX-License-Identifier: Apache-2.0
// Compile probe of UnitIlluminance: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UnitIlluminance(_ r: Recorder) {
    let type: AnyObject.Type = UnitIlluminance.self
    _ = type
    r.record("compiled", true)
}
