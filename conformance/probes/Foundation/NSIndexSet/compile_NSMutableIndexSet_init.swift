// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_init(_ r: Recorder) {
    _ = NSMutableIndexSet()
    r.record("compiled", true)
}
