// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapBigLongToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapBigLongToHost(_ r: Recorder) {
    let ref = NSSwapBigLongToHost(_:)
    _ = ref
    r.record("compiled", true)
}
