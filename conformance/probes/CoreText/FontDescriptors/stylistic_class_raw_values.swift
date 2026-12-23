// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_stylistic_class_raw_values(_ r: Recorder) {
    r.record("classOldStyleSerifs", CTFontStylisticClass.classOldStyleSerifs.rawValue)
    r.record("classTransitionalSerifs", CTFontStylisticClass.classTransitionalSerifs.rawValue)
    r.record("classModernSerifs", CTFontStylisticClass.classModernSerifs.rawValue)
    r.record("classClarendonSerifs", CTFontStylisticClass.classClarendonSerifs.rawValue)
    r.record("classSlabSerifs", CTFontStylisticClass.classSlabSerifs.rawValue)
    r.record("classFreeformSerifs", CTFontStylisticClass.classFreeformSerifs.rawValue)
    r.record("classSansSerif", CTFontStylisticClass.classSansSerif.rawValue)
    r.record("classOrnamentals", CTFontStylisticClass.classOrnamentals.rawValue)
    r.record("classScripts", CTFontStylisticClass.classScripts.rawValue)
    r.record("classSymbolic", CTFontStylisticClass.classSymbolic.rawValue)
    r.record("oldStyleSerifsClass", CTFontStylisticClass.oldStyleSerifsClass.rawValue)
    r.record("transitionalSerifsClass", CTFontStylisticClass.transitionalSerifsClass.rawValue)
    r.record("modernSerifsClass", CTFontStylisticClass.modernSerifsClass.rawValue)
    r.record("clarendonSerifsClass", CTFontStylisticClass.clarendonSerifsClass.rawValue)
    r.record("slabSerifsClass", CTFontStylisticClass.slabSerifsClass.rawValue)
    r.record("freeformSerifsClass", CTFontStylisticClass.freeformSerifsClass.rawValue)
    r.record("sansSerifClass", CTFontStylisticClass.sansSerifClass.rawValue)
    r.record("ornamentalsClass", CTFontStylisticClass.ornamentalsClass.rawValue)
    r.record("scriptsClass", CTFontStylisticClass.scriptsClass.rawValue)
    r.record("symbolicClass", CTFontStylisticClass.symbolicClass.rawValue)
    r.record("empty", CTFontStylisticClass().rawValue)
    r.record("classMaskShift", kCTFontClassMaskShift)
}
