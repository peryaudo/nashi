// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_option_set_members(_ r: Recorder) {
    let _: (UInt32) -> CTFontSymbolicTraits = CTFontSymbolicTraits.init(rawValue:)
    let _: (UInt32) -> CTFontStylisticClass = CTFontStylisticClass.init(rawValue:)
    let _: (UInt32) -> CTFontTableOptions = CTFontTableOptions.init(rawValue:)
    let _: UInt32 = CTFontSymbolicTraits().rawValue
    let _: UInt32 = CTFontStylisticClass().rawValue
    let _: UInt32 = CTFontTableOptions().rawValue
    let _: CTFontSymbolicTraits = .traitItalic
    let _: CTFontSymbolicTraits = .traitBold
    let _: CTFontSymbolicTraits = .traitExpanded
    let _: CTFontSymbolicTraits = .traitCondensed
    let _: CTFontSymbolicTraits = .traitMonoSpace
    let _: CTFontSymbolicTraits = .traitVertical
    let _: CTFontSymbolicTraits = .traitUIOptimized
    let _: CTFontSymbolicTraits = .traitColorGlyphs
    let _: CTFontSymbolicTraits = .traitComposite
    let _: CTFontSymbolicTraits = .traitClassMask
    let _: CTFontStylisticClass = .classOldStyleSerifs
    let _: CTFontStylisticClass = .classTransitionalSerifs
    let _: CTFontStylisticClass = .classModernSerifs
    let _: CTFontStylisticClass = .classClarendonSerifs
    let _: CTFontStylisticClass = .classSlabSerifs
    let _: CTFontStylisticClass = .classFreeformSerifs
    let _: CTFontStylisticClass = .classSansSerif
    let _: CTFontStylisticClass = .classOrnamentals
    let _: CTFontStylisticClass = .classScripts
    let _: CTFontStylisticClass = .classSymbolic
    let _: CTFontTableOptions = .excludeSynthetic
    r.record("compiled", true)
}
