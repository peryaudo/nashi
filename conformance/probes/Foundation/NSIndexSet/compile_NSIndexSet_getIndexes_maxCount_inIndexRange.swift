// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.getIndexes(_:maxCount:inIndexRange:): the declaration api-docs records.
// NSRangePointer is spelled out as UnsafeMutablePointer<NSRange>, the type it aliases.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_getIndexes_maxCount_inIndexRange(_ r: Recorder) {
    let f: (NSIndexSet, UnsafeMutablePointer<Int>, Int, UnsafeMutablePointer<NSRange>?) -> Int = { $0.getIndexes($1, maxCount: $2, inIndexRange: $3) }
    _ = f
    r.record("compiled", true)
}
