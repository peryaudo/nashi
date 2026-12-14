// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_conforms_Hashable(_ r: Recorder) {
    func need<T: Hashable>(_: T.Type) {}
    need(CharacterSet.self)
    r.record("compiles", true)
}
