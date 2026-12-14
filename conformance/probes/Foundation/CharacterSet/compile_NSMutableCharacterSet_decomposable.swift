// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_decomposable(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.decomposable
    r.record("compiles", true)
}
