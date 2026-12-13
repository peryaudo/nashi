// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_copy_with(_ r: Recorder) {
    let f: (NSIndexPath) -> Any = { $0.copy(with: nil) }
    _ = f
    r.record("compiles", true)
}
