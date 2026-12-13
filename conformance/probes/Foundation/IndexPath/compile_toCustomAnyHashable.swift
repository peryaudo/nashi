// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath._toCustomAnyHashable().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_toCustomAnyHashable(_ r: Recorder) {
    let f: (NSIndexPath) -> AnyHashable? = { $0._toCustomAnyHashable() }
    _ = f
    r.record("compiles", true)
}
