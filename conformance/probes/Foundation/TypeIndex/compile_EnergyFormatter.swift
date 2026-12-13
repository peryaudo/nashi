// SPDX-License-Identifier: Apache-2.0
// Compile probe of EnergyFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_EnergyFormatter(_ r: Recorder) {
    let type: AnyObject.Type = EnergyFormatter.self
    _ = type
    r.record("compiled", true)
}
