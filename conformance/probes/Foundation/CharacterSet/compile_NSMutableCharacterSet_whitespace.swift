// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_whitespace(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.whitespace
    r.record("compiles", true)
}
