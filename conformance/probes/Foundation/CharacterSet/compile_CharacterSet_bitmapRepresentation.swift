// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_CharacterSet_bitmapRepresentation(_ r: Recorder) {
    let _: (CharacterSet) -> Data = { $0.bitmapRepresentation }
    r.record("compiles", true)
}
