// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSIndexPath? = { NSIndexPath(coder: $0) }
    _ = f
    r.record("compiles", true)
}
