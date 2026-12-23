// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_StringAttributes_compile_CTUnderlineStyleModifiers(_ r: Recorder) {
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.patternSolid
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.patternDot
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.patternDash
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.patternDashDot
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.patternDashDotDot
    let _: (Int32) -> CTUnderlineStyleModifiers = CTUnderlineStyleModifiers.init(rawValue:)
    let _: CTUnderlineStyleModifiers = CTUnderlineStyleModifiers()
    let _: KeyPath<CTUnderlineStyleModifiers, Int32> = \CTUnderlineStyleModifiers.rawValue
    r.record("compiled", true)
}
