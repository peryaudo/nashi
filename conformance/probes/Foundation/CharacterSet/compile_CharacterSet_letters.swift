// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_letters(_ r: Recorder) {
    let v: CharacterSet = CharacterSet.letters
    _ = v
    r.record("compiled", true)
}
