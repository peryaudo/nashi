// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPredicate as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPredicate_other(_ r: Recorder) {
    let type: Any.Type = NSPredicate.self
    r.record("isType", type == type)
}
