// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_decimalDigit(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.decimalDigit
    r.record("compiles", true)
}
