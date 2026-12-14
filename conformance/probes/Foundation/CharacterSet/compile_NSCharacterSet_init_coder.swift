// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSCharacterSet? = { value in NSCharacterSet(coder: value) }
    r.record("compiles", true)
}
