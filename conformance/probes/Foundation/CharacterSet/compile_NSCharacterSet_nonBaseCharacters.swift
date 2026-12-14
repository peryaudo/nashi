// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_nonBaseCharacters(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.nonBaseCharacters
    r.record("compiles", true)
}
