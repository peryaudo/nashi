// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init(_ r: Recorder) {
    let f: () -> CharacterSet = CharacterSet.init
    _ = f
    r.record("compiled", true)
}
