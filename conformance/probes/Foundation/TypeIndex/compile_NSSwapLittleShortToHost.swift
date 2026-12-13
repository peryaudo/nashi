// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleShortToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleShortToHost(_ r: Recorder) {
    let ref = NSSwapLittleShortToHost(_:)
    _ = ref
    r.record("compiled", true)
}
