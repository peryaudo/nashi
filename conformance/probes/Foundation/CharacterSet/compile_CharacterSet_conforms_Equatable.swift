// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_conforms_Equatable(_ r: Recorder) {
    func need<T: Equatable>(_: T.Type) {}
    need(CharacterSet.self)
    r.record("compiles", true)
}
