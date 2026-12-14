// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_isSuperset_of(_ r: Recorder) {
    let _: (CharacterSet, CharacterSet) -> Bool = { receiver, value in receiver.isSuperset(of: value) }
    r.record("compiles", true)
}
