// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_encode_to(_ r: Recorder) {
    let _: (CharacterSet, any Encoder) throws -> Void = { receiver, value in try receiver.encode(to: value) }
    r.record("compiles", true)
}
