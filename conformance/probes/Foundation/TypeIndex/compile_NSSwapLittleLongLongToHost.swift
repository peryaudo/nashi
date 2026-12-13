// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleLongLongToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleLongLongToHost(_ r: Recorder) {
    let ref = NSSwapLittleLongLongToHost(_:)
    _ = ref
    r.record("compiled", true)
}
