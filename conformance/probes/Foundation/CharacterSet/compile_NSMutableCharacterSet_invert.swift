// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_invert(_ r: Recorder) {
    let _: (NSMutableCharacterSet) -> Void = { receiver in receiver.invert() }
    r.record("compiles", true)
}
