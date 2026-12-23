// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_deprecated_members(_ r: Recorder) {
    let _: CTFontSymbolicTraits = .italicTrait
    let _: CTFontSymbolicTraits = .boldTrait
    let _: CTFontSymbolicTraits = .expandedTrait
    let _: CTFontSymbolicTraits = .condensedTrait
    let _: CTFontSymbolicTraits = .monoSpaceTrait
    let _: CTFontSymbolicTraits = .verticalTrait
    let _: CTFontSymbolicTraits = .uiOptimizedTrait
    let _: CTFontSymbolicTraits = .colorGlyphsTrait
    let _: CTFontSymbolicTraits = .compositeTrait
    let _: CTFontSymbolicTraits = .classMaskTrait
    let _: CTFontStylisticClass = .oldStyleSerifsClass
    let _: CTFontStylisticClass = .transitionalSerifsClass
    let _: CTFontStylisticClass = .modernSerifsClass
    let _: CTFontStylisticClass = .clarendonSerifsClass
    let _: CTFontStylisticClass = .slabSerifsClass
    let _: CTFontStylisticClass = .freeformSerifsClass
    let _: CTFontStylisticClass = .sansSerifClass
    let _: CTFontStylisticClass = .ornamentalsClass
    let _: CTFontStylisticClass = .scriptsClass
    let _: CTFontStylisticClass = .symbolicClass
    r.record("compiled", true)
}
