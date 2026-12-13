// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostShortToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostShortToLittle(_ r: Recorder) {
    let ref = NSSwapHostShortToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
