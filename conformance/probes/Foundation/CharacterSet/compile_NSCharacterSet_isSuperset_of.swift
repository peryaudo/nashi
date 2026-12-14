// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_isSuperset_of(_ r: Recorder) {
    let _: (NSCharacterSet, CharacterSet) -> Bool = { receiver, value in receiver.isSuperset(of: value) }
    r.record("compiles", true)
}
