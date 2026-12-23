// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_symbolic_trait_raw_values(_ r: Recorder) {
    r.record("traitItalic", CTFontSymbolicTraits.traitItalic.rawValue)
    r.record("traitBold", CTFontSymbolicTraits.traitBold.rawValue)
    r.record("traitExpanded", CTFontSymbolicTraits.traitExpanded.rawValue)
    r.record("traitCondensed", CTFontSymbolicTraits.traitCondensed.rawValue)
    r.record("traitMonoSpace", CTFontSymbolicTraits.traitMonoSpace.rawValue)
    r.record("traitVertical", CTFontSymbolicTraits.traitVertical.rawValue)
    r.record("traitUIOptimized", CTFontSymbolicTraits.traitUIOptimized.rawValue)
    r.record("traitColorGlyphs", CTFontSymbolicTraits.traitColorGlyphs.rawValue)
    r.record("traitComposite", CTFontSymbolicTraits.traitComposite.rawValue)
    r.record("traitClassMask", CTFontSymbolicTraits.traitClassMask.rawValue)
    r.record("italicTrait", CTFontSymbolicTraits.italicTrait.rawValue)
    r.record("boldTrait", CTFontSymbolicTraits.boldTrait.rawValue)
    r.record("expandedTrait", CTFontSymbolicTraits.expandedTrait.rawValue)
    r.record("condensedTrait", CTFontSymbolicTraits.condensedTrait.rawValue)
    r.record("monoSpaceTrait", CTFontSymbolicTraits.monoSpaceTrait.rawValue)
    r.record("verticalTrait", CTFontSymbolicTraits.verticalTrait.rawValue)
    r.record("uiOptimizedTrait", CTFontSymbolicTraits.uiOptimizedTrait.rawValue)
    r.record("colorGlyphsTrait", CTFontSymbolicTraits.colorGlyphsTrait.rawValue)
    r.record("compositeTrait", CTFontSymbolicTraits.compositeTrait.rawValue)
    r.record("classMaskTrait", CTFontSymbolicTraits.classMaskTrait.rawValue)
    r.record("empty", CTFontSymbolicTraits().rawValue)
}
