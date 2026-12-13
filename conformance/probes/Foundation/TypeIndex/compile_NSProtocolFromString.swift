// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSProtocolFromString(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSProtocolFromString(_ r: Recorder) {
    let ref = NSProtocolFromString(_:)
    _ = ref
    r.record("compiled", true)
}
