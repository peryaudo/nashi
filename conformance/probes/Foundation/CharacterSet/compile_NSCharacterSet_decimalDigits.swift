// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_decimalDigits(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.decimalDigits
    r.record("compiles", true)
}
