// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:SignedNumeric, extension CGFloat : SignedNumeric.
import Foundation
import ProbeKit

private func requiresSignedNumeric<T: SignedNumeric>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_SignedNumeric(_ r: Recorder) {
    r.record("compiles", requiresSignedNumeric(CGFloat.self))
}
