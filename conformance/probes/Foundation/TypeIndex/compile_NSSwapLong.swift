// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLong(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLong(_ r: Recorder) {
    let ref = NSSwapLong(_:)
    _ = ref
    r.record("compiled", true)
}
