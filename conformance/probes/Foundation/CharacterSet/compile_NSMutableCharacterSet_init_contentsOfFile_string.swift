// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_init_contentsOfFile_string(_ r: Recorder) {
    let _: (String) -> NSMutableCharacterSet? = { value in NSMutableCharacterSet(contentsOfFile: value) }
    r.record("compiles", true)
}
