// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortDescriptor as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSortDescriptor_other(_ r: Recorder) {
    let type: Any.Type = NSSortDescriptor.self
    r.record("isType", type == type)
}
