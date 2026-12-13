// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSStringFromProtocol(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSStringFromProtocol(_ r: Recorder) {
    let ref = NSStringFromProtocol(_:)
    _ = ref
    r.record("compiled", true)
}
