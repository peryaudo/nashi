// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_debugDescription(_ r: Recorder) {
    let _: (CharacterSet) -> String = { $0.debugDescription }
    r.record("compiles", true)
}
