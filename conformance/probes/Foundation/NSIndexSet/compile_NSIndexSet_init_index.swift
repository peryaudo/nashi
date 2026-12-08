// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(index:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init_index(_ r: Recorder) {
    _ = NSIndexSet(index: 1)
    r.record("compiled", true)
}
