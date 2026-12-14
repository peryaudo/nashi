// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_NSCharacterSet_bitmapRepresentation(_ r: Recorder) {
    let _: (NSCharacterSet) -> Data = { $0.bitmapRepresentation }
    r.record("compiles", true)
}
