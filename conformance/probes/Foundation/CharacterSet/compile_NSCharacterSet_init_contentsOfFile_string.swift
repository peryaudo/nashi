// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_init_contentsOfFile_string(_ r: Recorder) {
    let _: (String) -> NSCharacterSet? = { value in NSCharacterSet(contentsOfFile: value) }
    r.record("compiles", true)
}
