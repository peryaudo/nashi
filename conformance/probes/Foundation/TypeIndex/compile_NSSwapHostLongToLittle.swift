// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostLongToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostLongToLittle(_ r: Recorder) {
    let ref = NSSwapHostLongToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
