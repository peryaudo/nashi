// SPDX-License-Identifier: Apache-2.0
// Compile probe: AnyHashable made from an NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_toCustomAnyHashable(_ r: Recorder) {
    let f: (NSIndexPath) -> AnyHashable = { AnyHashable($0) }
    _ = f
    r.record("compiles", true)
}
