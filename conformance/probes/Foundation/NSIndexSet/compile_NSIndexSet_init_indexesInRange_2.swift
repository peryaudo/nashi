// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(indexesInRange:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init_indexesInRange_2(_ r: Recorder) {
    _ = NSMutableIndexSet(indexesInRange: NSRange(location: 0, length: 2))
    r.record("compiled", true)
}
