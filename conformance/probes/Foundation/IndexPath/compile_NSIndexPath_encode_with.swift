// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.encode(with:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_encode_with(_ r: Recorder) {
    let f: (NSIndexPath, NSCoder) -> Void = { $0.encode(with: $1) }
    _ = f
    r.record("compiles", true)
}
