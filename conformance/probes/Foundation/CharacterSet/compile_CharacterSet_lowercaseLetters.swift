// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_lowercaseLetters(_ r: Recorder) {
    let _: CharacterSet = CharacterSet.lowercaseLetters
    r.record("compiles", true)
}
