// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init_contentsOfFile_string(_ r: Recorder) {
    let _: (String) -> CharacterSet? = { value in CharacterSet(contentsOfFile: value) }
    r.record("compiles", true)
}
