// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init_from(_ r: Recorder) {
    let _: (any Decoder) throws -> CharacterSet = { value in try CharacterSet(from: value) }
    r.record("compiles", true)
}
