// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_letter(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.letter
    r.record("compiles", true)
}
