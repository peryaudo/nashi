// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTTypesetter_hashValue(_ r: Recorder) {
    let _: (CTTypesetter) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
