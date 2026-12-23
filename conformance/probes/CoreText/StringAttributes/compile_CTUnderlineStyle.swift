// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_compile_CTUnderlineStyle(_ r: Recorder) {
    let _: CTUnderlineStyle = CTUnderlineStyle.single
    let _: CTUnderlineStyle = CTUnderlineStyle.thick
    let _: CTUnderlineStyle = CTUnderlineStyle.double
    let _: (Int32) -> CTUnderlineStyle = CTUnderlineStyle.init(rawValue:)
    let _: CTUnderlineStyle = CTUnderlineStyle()
    let _: KeyPath<CTUnderlineStyle, Int32> = \CTUnderlineStyle.rawValue
    r.record("compiled", true)
}
