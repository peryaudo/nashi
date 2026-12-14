// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_removeCharacters_in_string(_ r: Recorder) {
    let _: (NSMutableCharacterSet, String) -> Void = { receiver, value in receiver.removeCharacters(in: value) }
    r.record("compiles", true)
}
