// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_capitalizedLetters(_ r: Recorder) {
    let _: CharacterSet = CharacterSet.capitalizedLetters
    r.record("compiles", true)
}
