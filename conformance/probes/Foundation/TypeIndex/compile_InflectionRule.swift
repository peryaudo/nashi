// SPDX-License-Identifier: Apache-2.0
// Compile probe of InflectionRule: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_InflectionRule(_ r: Recorder) {
    let type: Any.Type = InflectionRule.self
    _ = type
    r.record("compiled", true)
}
