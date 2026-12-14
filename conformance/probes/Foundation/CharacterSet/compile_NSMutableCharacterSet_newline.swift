// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_newline(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.newline
    r.record("compiles", true)
}
