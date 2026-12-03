// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_CharacterSet_decimalDigits(_ r: Recorder) {
    let v: CharacterSet = CharacterSet.decimalDigits
    _ = v
    r.record("compiled", true)
}
