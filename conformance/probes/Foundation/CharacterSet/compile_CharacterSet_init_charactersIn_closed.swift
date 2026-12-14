// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init_charactersIn_closed(_ r: Recorder) {
    let _: (ClosedRange<Unicode.Scalar>) -> CharacterSet = { value in CharacterSet(charactersIn: value) }
    r.record("compiles", true)
}
