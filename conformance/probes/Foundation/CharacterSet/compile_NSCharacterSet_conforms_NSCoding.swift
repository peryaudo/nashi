// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_conforms_NSCoding(_ r: Recorder) {
    func need<T: NSCoding>(_: T.Type) {}
    need(NSCharacterSet.self)
    r.record("compiles", true)
}
