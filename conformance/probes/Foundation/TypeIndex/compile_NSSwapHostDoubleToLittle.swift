// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostDoubleToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostDoubleToLittle(_ r: Recorder) {
    let ref = NSSwapHostDoubleToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
