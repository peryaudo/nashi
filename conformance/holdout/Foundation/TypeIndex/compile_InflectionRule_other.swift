// SPDX-License-Identifier: Apache-2.0
// Compile probe of InflectionRule as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_InflectionRule_other(_ r: Recorder) {
    let type: Any.Type = InflectionRule.self
    r.record("isType", type == type)
}
