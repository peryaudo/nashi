// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat, @frozen struct CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_type_CGFloat(_ r: Recorder) {
    let v: CGFloat = CGFloat()
    r.record("compiles", v == 0)
}
