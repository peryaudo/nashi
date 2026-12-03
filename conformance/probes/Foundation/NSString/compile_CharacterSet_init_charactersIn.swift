// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_CharacterSet_init_charactersIn(_ r: Recorder) {
    let f: (String) -> CharacterSet = CharacterSet.init(charactersIn:)
    _ = f
    r.record("compiled", true)
}
