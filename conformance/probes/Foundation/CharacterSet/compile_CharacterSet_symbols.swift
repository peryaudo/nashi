// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_symbols(_ r: Recorder) {
    let _: CharacterSet = CharacterSet.symbols
    r.record("compiles", true)
}
