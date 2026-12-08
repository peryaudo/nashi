// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_init(_ r: Recorder) {
    let f: () -> NSMutableSet = { NSMutableSet() }
    _ = f
    r.record("compiled", true)
}
