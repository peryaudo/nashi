// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:BinaryFloatingPoint, extension CGFloat : BinaryFloatingPoint.
import Foundation
import ProbeKit

private func requiresBinaryFloatingPoint<T: BinaryFloatingPoint>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_BinaryFloatingPoint(_ r: Recorder) {
    r.record("compiles", requiresBinaryFloatingPoint(CGFloat.self))
}
