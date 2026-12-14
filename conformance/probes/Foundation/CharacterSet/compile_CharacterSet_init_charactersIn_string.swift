// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init_charactersIn_string(_ r: Recorder) {
    let f: (String) -> CharacterSet = CharacterSet.init(charactersIn:)
    _ = f
    r.record("compiled", true)
}
