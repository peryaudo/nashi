// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineTruncationType_rawValue(_ r: Recorder) {
    let _: KeyPath<CTLineTruncationType, UInt32> = \CTLineTruncationType.rawValue
    r.record("compiled", true)
}
