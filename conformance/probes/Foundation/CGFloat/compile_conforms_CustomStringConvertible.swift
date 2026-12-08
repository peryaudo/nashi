// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:CustomStringConvertible, extension CGFloat : CustomStringConvertible.
import Foundation
import ProbeKit

private func requiresCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_CustomStringConvertible(_ r: Recorder) {
    r.record("compiles", requiresCustomStringConvertible(CGFloat.self))
}
