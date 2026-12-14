// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSMutableCharacterSet_init_bitmapRepresentation(_ r: Recorder) {
    let _: (Data) -> NSMutableCharacterSet = { value in NSMutableCharacterSet(bitmapRepresentation: value) }
    r.record("compiles", true)
}
