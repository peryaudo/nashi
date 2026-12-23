// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetter_equal(_ r: Recorder) {
    let _: (CTTypesetter, CTTypesetter) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
