// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_nonBase(_ r: Recorder) {
    let _: () -> NSMutableCharacterSet = NSMutableCharacterSet.nonBase
    r.record("compiles", true)
}
