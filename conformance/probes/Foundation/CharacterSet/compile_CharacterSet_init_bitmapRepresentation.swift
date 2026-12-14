// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_init_bitmapRepresentation(_ r: Recorder) {
    let _: (Data) -> CharacterSet = { value in CharacterSet(bitmapRepresentation: value) }
    r.record("compiles", true)
}
