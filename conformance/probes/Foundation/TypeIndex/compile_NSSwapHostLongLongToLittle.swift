// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostLongLongToLittle(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostLongLongToLittle(_ r: Recorder) {
    let ref = NSSwapHostLongLongToLittle(_:)
    _ = ref
    r.record("compiled", true)
}
