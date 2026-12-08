// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:BitwiseCopyable, extension CGFloat : BitwiseCopyable.
import Foundation
import ProbeKit

private func requiresBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_BitwiseCopyable(_ r: Recorder) {
    r.record("compiles", requiresBitwiseCopyable(CGFloat.self))
}
