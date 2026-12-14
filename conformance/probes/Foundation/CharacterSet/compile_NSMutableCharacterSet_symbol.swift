// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_symbol(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.symbol
    r.record("compiles", true)
}
