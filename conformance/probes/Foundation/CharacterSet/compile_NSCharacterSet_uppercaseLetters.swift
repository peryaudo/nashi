// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_uppercaseLetters(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.uppercaseLetters
    r.record("compiles", true)
}
