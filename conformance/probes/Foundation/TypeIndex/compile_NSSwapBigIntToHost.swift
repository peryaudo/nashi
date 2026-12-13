// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapBigIntToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapBigIntToHost(_ r: Recorder) {
    let ref = NSSwapBigIntToHost(_:)
    _ = ref
    r.record("compiled", true)
}
