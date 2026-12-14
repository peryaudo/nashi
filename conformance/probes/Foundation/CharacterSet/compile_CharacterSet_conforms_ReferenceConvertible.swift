// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_conforms_ReferenceConvertible(_ r: Recorder) {
    func need<T: ReferenceConvertible>(_: T.Type) {}
    need(CharacterSet.self)
    r.record("compiles", true)
}
