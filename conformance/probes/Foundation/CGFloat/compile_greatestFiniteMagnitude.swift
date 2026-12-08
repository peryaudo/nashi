// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.greatestFiniteMagnitude, static var greatestFiniteMagnitude: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_greatestFiniteMagnitude(_ r: Recorder) {
    let v: CGFloat = CGFloat.greatestFiniteMagnitude
    _ = v
    r.record("compiles", true)
}
