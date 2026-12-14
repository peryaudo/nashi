// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_punctuationCharacters(_ r: Recorder) {
    let _: CharacterSet = CharacterSet.punctuationCharacters
    r.record("compiles", true)
}
