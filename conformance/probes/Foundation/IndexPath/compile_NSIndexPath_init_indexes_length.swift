// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.init(indexes:length:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_init_indexes_length(_ r: Recorder) {
    let f: (UnsafePointer<Int>?, Int) -> NSIndexPath = { NSIndexPath(indexes: $0, length: $1) }
    _ = f
    r.record("compiles", true)
}
