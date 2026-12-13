// SPDX-License-Identifier: Apache-2.0
// Compile probe of RelativeDateTimeFormatter as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_RelativeDateTimeFormatter_other(_ r: Recorder) {
    let type: Any.Type = RelativeDateTimeFormatter.self
    r.record("isType", type == type)
}
