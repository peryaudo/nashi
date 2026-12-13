// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapBigDoubleToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapBigDoubleToHost(_ r: Recorder) {
    let ref = NSSwapBigDoubleToHost(_:)
    _ = ref
    r.record("compiled", true)
}
