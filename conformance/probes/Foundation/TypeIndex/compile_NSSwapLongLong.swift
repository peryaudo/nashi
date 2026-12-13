// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLongLong(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLongLong(_ r: Recorder) {
    let ref = NSSwapLongLong(_:)
    _ = ref
    r.record("compiled", true)
}
