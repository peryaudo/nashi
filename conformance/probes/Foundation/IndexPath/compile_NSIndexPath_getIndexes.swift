// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.getIndexes(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_getIndexes(_ r: Recorder) {
    let f: (NSIndexPath, UnsafeMutablePointer<Int>) -> Void = { $0.getIndexes($1) }
    _ = f
    r.record("compiles", true)
}
