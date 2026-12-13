// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.adding(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_adding(_ r: Recorder) {
    let f: (NSIndexPath, Int) -> IndexPath = { $0.adding($1) }
    _ = f
    r.record("compiles", true)
}
