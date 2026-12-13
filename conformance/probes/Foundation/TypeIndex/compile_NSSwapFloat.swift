// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapFloat(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapFloat(_ r: Recorder) {
    let ref = NSSwapFloat(_:)
    _ = ref
    r.record("compiled", true)
}
