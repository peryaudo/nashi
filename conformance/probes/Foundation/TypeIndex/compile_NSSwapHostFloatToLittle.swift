// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostFloatToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostFloatToLittle(_ r: Recorder) {
    let ref = NSSwapHostFloatToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
