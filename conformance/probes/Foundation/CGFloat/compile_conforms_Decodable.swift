// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Decodable, extension CGFloat : Decodable.
import Foundation
import ProbeKit

private func requiresDecodable<T: Decodable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Decodable(_ r: Recorder) {
    r.record("compiles", requiresDecodable(CGFloat.self))
}
