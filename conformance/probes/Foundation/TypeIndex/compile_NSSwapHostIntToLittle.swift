// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostIntToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostIntToLittle(_ r: Recorder) {
    let ref = NSSwapHostIntToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
