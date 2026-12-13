// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.getIndexes(_:range:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_getIndexes_range(_ r: Recorder) {
    let f: (NSIndexPath, UnsafeMutablePointer<Int>, NSRange) -> Void = { $0.getIndexes($1, range: $2) }
    _ = f
    r.record("compiles", true)
}
