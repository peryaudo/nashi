// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet(_ r: Recorder) {
    let t: CharacterSet.Type = CharacterSet.self
    _ = t
    r.record("compiled", true)
}
