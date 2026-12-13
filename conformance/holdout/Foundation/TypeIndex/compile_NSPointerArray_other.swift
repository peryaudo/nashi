// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPointerArray as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPointerArray_other(_ r: Recorder) {
    let type: Any.Type = NSPointerArray.self
    r.record("isType", type == type)
}
