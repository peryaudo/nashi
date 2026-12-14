// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_hash_into(_ r: Recorder) {
    let _: (CharacterSet, inout Hasher) -> Void = { receiver, value in receiver.hash(into: &value) }
    r.record("compiles", true)
}
