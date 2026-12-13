// SPDX-License-Identifier: Apache-2.0
// Compile probe of CFBridgingRetain(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CFBridgingRetain(_ r: Recorder) {
    let ref = CFBridgingRetain(_:)
    _ = ref
    r.record("compiled", true)
}
