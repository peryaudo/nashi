// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_init_charactersIn_string(_ r: Recorder) {
    let _: (String) -> NSMutableCharacterSet = { value in NSMutableCharacterSet(charactersIn: value) }
    r.record("compiles", true)
}
