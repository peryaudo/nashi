// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init(_ r: Recorder) {
    _ = NSIndexSet()
    r.record("compiled", true)
}
