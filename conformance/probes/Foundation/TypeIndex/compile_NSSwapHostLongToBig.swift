// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostLongToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostLongToBig(_ r: Recorder) {
    let ref = NSSwapHostLongToBig(_:)
    _ = ref
    r.record("compiled", true)
}
