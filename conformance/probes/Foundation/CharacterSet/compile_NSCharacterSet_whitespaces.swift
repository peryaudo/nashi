// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_whitespaces(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.whitespaces
    r.record("compiles", true)
}
