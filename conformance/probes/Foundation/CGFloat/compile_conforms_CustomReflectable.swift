// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:CustomReflectable, extension CGFloat : CustomReflectable.
import Foundation
import ProbeKit

private func requiresCustomReflectable<T: CustomReflectable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_CustomReflectable(_ r: Recorder) {
    r.record("compiles", requiresCustomReflectable(CGFloat.self))
}
