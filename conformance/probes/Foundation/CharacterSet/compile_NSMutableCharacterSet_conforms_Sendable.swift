// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_conforms_Sendable(_ r: Recorder) {
    func need<T: SendableMetatype>(_: T.Type) {}
    need(NSMutableCharacterSet.self)
    r.record("compiles", true)
}
