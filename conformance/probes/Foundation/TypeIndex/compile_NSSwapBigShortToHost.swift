// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapBigShortToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapBigShortToHost(_ r: Recorder) {
    let ref = NSSwapBigShortToHost(_:)
    _ = ref
    r.record("compiled", true)
}
