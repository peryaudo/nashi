// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRoundUpToMultipleOfPageSize(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSRoundUpToMultipleOfPageSize(_ r: Recorder) {
    let ref = NSRoundUpToMultipleOfPageSize(_:)
    _ = ref
    r.record("compiled", true)
}
