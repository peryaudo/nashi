// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_removeCharacters_in_nsrange(_ r: Recorder) {
    let _: (NSMutableCharacterSet, NSRange) -> Void = { receiver, value in receiver.removeCharacters(in: value) }
    r.record("compiles", true)
}
