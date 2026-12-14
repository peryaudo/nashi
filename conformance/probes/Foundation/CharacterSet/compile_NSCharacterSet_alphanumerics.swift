// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_alphanumerics(_ r: Recorder) {
    let _: CharacterSet = NSCharacterSet.alphanumerics
    r.record("compiles", true)
}
