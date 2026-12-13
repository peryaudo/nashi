// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_supportsSecureCoding(_ r: Recorder) {
    let b: Bool = NSIndexPath.supportsSecureCoding
    _ = b
    r.record("compiles", true)
}
