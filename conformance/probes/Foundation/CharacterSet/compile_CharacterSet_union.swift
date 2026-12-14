// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_union(_ r: Recorder) {
    let _: (CharacterSet, CharacterSet) -> CharacterSet = { receiver, value in receiver.union(value) }
    r.record("compiles", true)
}
