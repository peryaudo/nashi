// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_decomposables(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.decomposables
    r.record("compiles", true)
}
