// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet(_ r: Recorder) {
    let _: NSCharacterSet.Type = NSCharacterSet.self
    r.record("compiles", true)
}
