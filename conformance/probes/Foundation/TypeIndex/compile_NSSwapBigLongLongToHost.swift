// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapBigLongLongToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapBigLongLongToHost(_ r: Recorder) {
    let ref = NSSwapBigLongLongToHost(_:)
    _ = ref
    r.record("compiled", true)
}
