// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_update_with(_ r: Recorder) {
    let _: (inout CharacterSet, Unicode.Scalar) -> Unicode.Scalar? = { receiver, value in receiver.update(with: value) }
    r.record("compiles", true)
}
