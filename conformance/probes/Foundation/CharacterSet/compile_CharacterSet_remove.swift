// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_remove(_ r: Recorder) {
    let _: (inout CharacterSet, Unicode.Scalar) -> Unicode.Scalar? = { receiver, value in receiver.remove(value) }
    r.record("compiles", true)
}
