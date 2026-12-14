// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_init_charactersInString_string(_ r: Recorder) {
    let _: (String) -> NSCharacterSet = { value in NSCharacterSet(charactersInString: value) }
    r.record("compiles", true)
}
