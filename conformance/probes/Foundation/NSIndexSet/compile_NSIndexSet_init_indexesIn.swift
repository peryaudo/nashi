// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(indexesIn:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init_indexesIn(_ r: Recorder) {
    _ = NSIndexSet(indexesIn: NSRange(location: 0, length: 2))
    r.record("compiled", true)
}
