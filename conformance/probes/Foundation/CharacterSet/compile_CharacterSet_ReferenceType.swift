// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_ReferenceType(_ r: Recorder) {
    let _: NSCharacterSet.Type = CharacterSet.ReferenceType.self
    r.record("compiles", true)
}
