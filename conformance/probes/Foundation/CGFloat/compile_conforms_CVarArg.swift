// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:CVarArg, extension CGFloat : CVarArg.
import Foundation
import ProbeKit

private func requiresCVarArg<T: CVarArg>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_CVarArg(_ r: Recorder) {
    r.record("compiles", requiresCVarArg(CGFloat.self))
}
