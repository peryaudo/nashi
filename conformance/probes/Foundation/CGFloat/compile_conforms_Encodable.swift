// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Encodable, extension CGFloat : Encodable.
import Foundation
import ProbeKit

private func requiresEncodable<T: Encodable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Encodable(_ r: Recorder) {
    r.record("compiles", requiresEncodable(CGFloat.self))
}
