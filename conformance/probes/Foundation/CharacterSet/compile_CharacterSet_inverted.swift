// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_inverted(_ r: Recorder) {
    let _: (CharacterSet) -> CharacterSet = { $0.inverted }
    r.record("compiles", true)
}
