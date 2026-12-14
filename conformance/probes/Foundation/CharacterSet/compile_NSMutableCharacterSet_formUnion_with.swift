// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_formUnion_with(_ r: Recorder) {
    let _: (NSMutableCharacterSet, CharacterSet) -> Void = { receiver, value in receiver.formUnion(with: value) }
    r.record("compiles", true)
}
