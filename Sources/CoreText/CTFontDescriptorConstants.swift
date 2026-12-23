// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

public let kCTFontURLAttribute: CFString = "NSCTFontFileURLAttribute"
public let kCTFontNameAttribute: CFString = "NSFontNameAttribute"
public let kCTFontDisplayNameAttribute: CFString = "NSFontVisibleNameAttribute"
public let kCTFontFamilyNameAttribute: CFString = "NSFontFamilyAttribute"
public let kCTFontStyleNameAttribute: CFString = "NSFontFaceAttribute"
public let kCTFontTraitsAttribute: CFString = "NSCTFontTraitsAttribute"
public let kCTFontVariationAttribute: CFString = "NSCTFontVariationAttribute"
public let kCTFontSizeAttribute: CFString = "NSFontSizeAttribute"
public let kCTFontMatrixAttribute: CFString = "NSCTFontMatrixAttribute"
public let kCTFontCascadeListAttribute: CFString = "NSCTFontCascadeListAttribute"
public let kCTFontCharacterSetAttribute: CFString = "NSCTFontCharacterSetAttribute"
public let kCTFontLanguagesAttribute: CFString = "NSCTFontLanguagesAttribute"
public let kCTFontBaselineAdjustAttribute: CFString = "NSCTFontBaselineAdjustAttribute"
public let kCTFontMacintoshEncodingsAttribute: CFString = "NSCTFontMacintoshEncodingsAttribute"
public let kCTFontFeaturesAttribute: CFString = "NSCTFontFeaturesAttribute"
public let kCTFontFeatureSettingsAttribute: CFString = "NSCTFontFeatureSettingsAttribute"
public let kCTFontFixedAdvanceAttribute: CFString = "NSCTFontFixedAdvanceAttribute"
public let kCTFontOrientationAttribute: CFString = "NSCTFontOrientationAttribute"
public let kCTFontFormatAttribute: CFString = "NSCTFontFormatAttribute"
public let kCTFontRegistrationScopeAttribute: CFString = "NSCTFontRegistrationScopeAttribute"
public let kCTFontPriorityAttribute: CFString = "NSCTFontPriorityAttribute"
public let kCTFontEnabledAttribute: CFString = "NSCTFontEnabledAttribute"
public let kCTFontDownloadableAttribute: CFString = "NSCTFontDownloadableAttribute"
public let kCTFontDownloadedAttribute: CFString = "NSCTFontDownloadedAttribute"
public let kCTFontSymbolicTrait: CFString = "NSCTFontSymbolicTrait"
public let kCTFontWeightTrait: CFString = "NSCTFontWeightTrait"
public let kCTFontWidthTrait: CFString = "NSCTFontProportionTrait"
public let kCTFontSlantTrait: CFString = "NSCTFontSlantTrait"

public let kCTFontClassMaskShift: Int = 28

@frozen public struct CTFontSymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static var traitItalic: CTFontSymbolicTraits { .init(rawValue: 0x00000001) }
    public static var traitBold: CTFontSymbolicTraits { .init(rawValue: 0x00000002) }
    public static var traitExpanded: CTFontSymbolicTraits { .init(rawValue: 0x00000020) }
    public static var traitCondensed: CTFontSymbolicTraits { .init(rawValue: 0x00000040) }
    public static var traitMonoSpace: CTFontSymbolicTraits { .init(rawValue: 0x00000400) }
    public static var traitVertical: CTFontSymbolicTraits { .init(rawValue: 0x00000800) }
    public static var traitUIOptimized: CTFontSymbolicTraits { .init(rawValue: 0x00001000) }
    public static var traitColorGlyphs: CTFontSymbolicTraits { .init(rawValue: 0x00002000) }
    public static var traitComposite: CTFontSymbolicTraits { .init(rawValue: 0x00004000) }
    public static var traitClassMask: CTFontSymbolicTraits { .init(rawValue: 0xF0000000) }
    @available(*, deprecated)
    public static var italicTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000001) }
    @available(*, deprecated)
    public static var boldTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000002) }
    @available(*, deprecated)
    public static var expandedTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000020) }
    @available(*, deprecated)
    public static var condensedTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000040) }
    @available(*, deprecated)
    public static var monoSpaceTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000400) }
    @available(*, deprecated)
    public static var verticalTrait: CTFontSymbolicTraits { .init(rawValue: 0x00000800) }
    @available(*, deprecated)
    public static var uiOptimizedTrait: CTFontSymbolicTraits { .init(rawValue: 0x00001000) }
    @available(*, deprecated)
    public static var colorGlyphsTrait: CTFontSymbolicTraits { .init(rawValue: 0x00002000) }
    @available(*, deprecated)
    public static var compositeTrait: CTFontSymbolicTraits { .init(rawValue: 0x00004000) }
    @available(*, deprecated)
    public static var classMaskTrait: CTFontSymbolicTraits { .init(rawValue: 0xF0000000) }
}

@frozen public struct CTFontStylisticClass: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static var classOldStyleSerifs: CTFontStylisticClass { .init(rawValue: 0x10000000) }
    public static var classTransitionalSerifs: CTFontStylisticClass { .init(rawValue: 0x20000000) }
    public static var classModernSerifs: CTFontStylisticClass { .init(rawValue: 0x30000000) }
    public static var classClarendonSerifs: CTFontStylisticClass { .init(rawValue: 0x40000000) }
    public static var classSlabSerifs: CTFontStylisticClass { .init(rawValue: 0x50000000) }
    public static var classFreeformSerifs: CTFontStylisticClass { .init(rawValue: 0x70000000) }
    public static var classSansSerif: CTFontStylisticClass { .init(rawValue: 0x80000000) }
    public static var classOrnamentals: CTFontStylisticClass { .init(rawValue: 0x90000000) }
    public static var classScripts: CTFontStylisticClass { .init(rawValue: 0xA0000000) }
    public static var classSymbolic: CTFontStylisticClass { .init(rawValue: 0xC0000000) }
    @available(*, deprecated)
    public static var oldStyleSerifsClass: CTFontStylisticClass { .init(rawValue: 0x10000000) }
    @available(*, deprecated)
    public static var transitionalSerifsClass: CTFontStylisticClass { .init(rawValue: 0x20000000) }
    @available(*, deprecated)
    public static var modernSerifsClass: CTFontStylisticClass { .init(rawValue: 0x30000000) }
    @available(*, deprecated)
    public static var clarendonSerifsClass: CTFontStylisticClass { .init(rawValue: 0x40000000) }
    @available(*, deprecated)
    public static var slabSerifsClass: CTFontStylisticClass { .init(rawValue: 0x50000000) }
    @available(*, deprecated)
    public static var freeformSerifsClass: CTFontStylisticClass { .init(rawValue: 0x70000000) }
    @available(*, deprecated)
    public static var sansSerifClass: CTFontStylisticClass { .init(rawValue: 0x80000000) }
    @available(*, deprecated)
    public static var ornamentalsClass: CTFontStylisticClass { .init(rawValue: 0x90000000) }
    @available(*, deprecated)
    public static var scriptsClass: CTFontStylisticClass { .init(rawValue: 0xA0000000) }
    @available(*, deprecated)
    public static var symbolicClass: CTFontStylisticClass { .init(rawValue: 0xC0000000) }
}

@frozen public struct CTFontTableOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { self.rawValue = rawValue }

    @available(*, unavailable)
    public static var excludeSynthetic: CTFontTableOptions { nashiUnimplemented("CTFontTableOptions.excludeSynthetic") }
}

public typealias CTFontTableTag = FourCharCode

public let kCTFontTableBASE: Int = 0x42415345
public let kCTFontTableCFF: Int = 0x43464620
public let kCTFontTableDSIG: Int = 0x44534947
public let kCTFontTableEBDT: Int = 0x45424454
public let kCTFontTableEBLC: Int = 0x45424C43
public let kCTFontTableEBSC: Int = 0x45425343
public let kCTFontTableGDEF: Int = 0x47444546
public let kCTFontTableGPOS: Int = 0x47504F53
public let kCTFontTableGSUB: Int = 0x47535542
public let kCTFontTableJSTF: Int = 0x4A535446
public let kCTFontTableLTSH: Int = 0x4C545348
public let kCTFontTableOS2: Int = 0x4F532F32
public let kCTFontTablePCLT: Int = 0x50434C54
public let kCTFontTableVDMX: Int = 0x56444D58
public let kCTFontTableVORG: Int = 0x564F5247
public let kCTFontTableZapf: Int = 0x5A617066
public let kCTFontTableAcnt: Int = 0x61636E74
public let kCTFontTableAvar: Int = 0x61766172
public let kCTFontTableBdat: Int = 0x62646174
public let kCTFontTableBhed: Int = 0x62686564
public let kCTFontTableBloc: Int = 0x626C6F63
public let kCTFontTableBsln: Int = 0x62736C6E
public let kCTFontTableCmap: Int = 0x636D6170
public let kCTFontTableCvar: Int = 0x63766172
public let kCTFontTableCvt: Int = 0x63767420
public let kCTFontTableFdsc: Int = 0x66647363
public let kCTFontTableFeat: Int = 0x66656174
public let kCTFontTableFmtx: Int = 0x666D7478
public let kCTFontTableFpgm: Int = 0x6670676D
public let kCTFontTableFvar: Int = 0x66766172
public let kCTFontTableGasp: Int = 0x67617370
public let kCTFontTableGlyf: Int = 0x676C7966
public let kCTFontTableGvar: Int = 0x67766172
public let kCTFontTableHdmx: Int = 0x68646D78
public let kCTFontTableHead: Int = 0x68656164
public let kCTFontTableHhea: Int = 0x68686561
public let kCTFontTableHmtx: Int = 0x686D7478
public let kCTFontTableHsty: Int = 0x68737479
public let kCTFontTableJust: Int = 0x6A757374
public let kCTFontTableKern: Int = 0x6B65726E
public let kCTFontTableKerx: Int = 0x6B657278
public let kCTFontTableLcar: Int = 0x6C636172
public let kCTFontTableLoca: Int = 0x6C6F6361
public let kCTFontTableMaxp: Int = 0x6D617870
public let kCTFontTableMort: Int = 0x6D6F7274
public let kCTFontTableMorx: Int = 0x6D6F7278
public let kCTFontTableName: Int = 0x6E616D65
public let kCTFontTableOpbd: Int = 0x6F706264
public let kCTFontTablePost: Int = 0x706F7374
public let kCTFontTablePrep: Int = 0x70726570
public let kCTFontTableProp: Int = 0x70726F70
public let kCTFontTableSbit: Int = 0x73626974
public let kCTFontTableSbix: Int = 0x73626978
public let kCTFontTableTrak: Int = 0x7472616B
public let kCTFontTableVhea: Int = 0x76686561
public let kCTFontTableVmtx: Int = 0x766D7478
