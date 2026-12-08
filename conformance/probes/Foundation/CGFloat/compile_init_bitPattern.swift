// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(bitPattern:), init(bitPattern: UInt).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_bitPattern(_ r: Recorder) {
    let f: (UInt) -> CGFloat = CGFloat.init(bitPattern:)
    _ = f
    r.record("compiles", true)
}
