// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.nan, static var nan: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_nan(_ r: Recorder) {
    let v: CGFloat = CGFloat.nan
    _ = v
    r.record("compiles", true)
}
