// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_contains(_ r: Recorder) {
    let _: (CharacterSet) -> (Unicode.Scalar) -> Bool = CharacterSet.contains
    r.record("compiles", true)
}
