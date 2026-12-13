// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleLongToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleLongToHost(_ r: Recorder) {
    let ref = NSSwapLittleLongToHost(_:)
    _ = ref
    r.record("compiled", true)
}
