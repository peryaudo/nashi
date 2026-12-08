// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(), init().
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init(_ r: Recorder) {
    let f: () -> CGFloat = CGFloat.init
    _ = f
    r.record("compiles", true)
}
