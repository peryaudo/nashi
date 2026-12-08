// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull_init(_ r: Recorder) {
    let f: () -> NSNull = { NSNull() }
    _ = f
    r.record("compiled", true)
}
