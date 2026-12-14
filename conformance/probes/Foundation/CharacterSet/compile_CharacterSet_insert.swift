// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_insert(_ r: Recorder) {
    let _: (inout CharacterSet, Unicode.Scalar) -> (inserted: Bool, memberAfterInsert: Unicode.Scalar) = { receiver, value in receiver.insert(value) }
    r.record("compiles", true)
}
