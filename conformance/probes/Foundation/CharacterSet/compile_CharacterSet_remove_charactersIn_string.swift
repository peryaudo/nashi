// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_remove_charactersIn_string(_ r: Recorder) {
    let _: (inout CharacterSet, String) -> Void = { receiver, value in receiver.remove(charactersIn: value) }
    r.record("compiles", true)
}
