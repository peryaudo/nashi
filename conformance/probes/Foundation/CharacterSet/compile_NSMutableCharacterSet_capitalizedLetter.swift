// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_capitalizedLetter(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.capitalizedLetter
    r.record("compiles", true)
}
