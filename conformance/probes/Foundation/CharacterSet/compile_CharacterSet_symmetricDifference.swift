// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_symmetricDifference(_ r: Recorder) {
    let _: (CharacterSet, CharacterSet) -> CharacterSet = { receiver, value in receiver.symmetricDifference(value) }
    r.record("compiles", true)
}
