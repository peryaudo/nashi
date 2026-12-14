// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet(_ r: Recorder) {
    let _: NSMutableCharacterSet.Type = NSMutableCharacterSet.self
    r.record("compiles", true)
}
