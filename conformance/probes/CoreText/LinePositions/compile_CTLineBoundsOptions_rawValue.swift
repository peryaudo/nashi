// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineBoundsOptions_rawValue(_ r: Recorder) {
    let _: KeyPath<CTLineBoundsOptions, CFOptionFlags> = \CTLineBoundsOptions.rawValue
    r.record("compiled", true)
}
