// SPDX-License-Identifier: Apache-2.0
// Compile probe of ValueTransformer as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ValueTransformer_other(_ r: Recorder) {
    let type: Any.Type = ValueTransformer.self
    r.record("isType", type == type)
}
