// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init(_ r: Recorder) {
    let f: () -> NSSet = { NSSet() }
    _ = f
    r.record("compiled", true)
}
