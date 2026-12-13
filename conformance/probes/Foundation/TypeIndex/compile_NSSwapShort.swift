// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapShort(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapShort(_ r: Recorder) {
    let ref = NSSwapShort(_:)
    _ = ref
    r.record("compiled", true)
}
