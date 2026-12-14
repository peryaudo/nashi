// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_insert_charactersIn_half_open(_ r: Recorder) {
    let _: (inout CharacterSet, Range<Unicode.Scalar>) -> Void = { receiver, value in receiver.insert(charactersIn: value) }
    r.record("compiles", true)
}
