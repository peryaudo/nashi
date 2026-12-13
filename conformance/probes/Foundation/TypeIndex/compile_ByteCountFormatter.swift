// SPDX-License-Identifier: Apache-2.0
// Compile probe of ByteCountFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ByteCountFormatter(_ r: Recorder) {
    let type: AnyObject.Type = ByteCountFormatter.self
    _ = type
    r.record("compiled", true)
}
