// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

public let kCTFontURLAttribute: CFString = { nashiUnimplemented("kCTFontURLAttribute") }()
public let kCTFontNameAttribute: CFString = { nashiUnimplemented("kCTFontNameAttribute") }()
public let kCTFontDisplayNameAttribute: CFString = { nashiUnimplemented("kCTFontDisplayNameAttribute") }()
public let kCTFontFamilyNameAttribute: CFString = { nashiUnimplemented("kCTFontFamilyNameAttribute") }()
public let kCTFontStyleNameAttribute: CFString = { nashiUnimplemented("kCTFontStyleNameAttribute") }()
public let kCTFontTraitsAttribute: CFString = { nashiUnimplemented("kCTFontTraitsAttribute") }()
public let kCTFontVariationAttribute: CFString = { nashiUnimplemented("kCTFontVariationAttribute") }()
public let kCTFontSizeAttribute: CFString = { nashiUnimplemented("kCTFontSizeAttribute") }()
public let kCTFontMatrixAttribute: CFString = { nashiUnimplemented("kCTFontMatrixAttribute") }()
public let kCTFontCascadeListAttribute: CFString = { nashiUnimplemented("kCTFontCascadeListAttribute") }()
public let kCTFontCharacterSetAttribute: CFString = { nashiUnimplemented("kCTFontCharacterSetAttribute") }()
public let kCTFontLanguagesAttribute: CFString = { nashiUnimplemented("kCTFontLanguagesAttribute") }()
public let kCTFontBaselineAdjustAttribute: CFString = { nashiUnimplemented("kCTFontBaselineAdjustAttribute") }()
public let kCTFontMacintoshEncodingsAttribute: CFString = { nashiUnimplemented("kCTFontMacintoshEncodingsAttribute") }()
public let kCTFontFeaturesAttribute: CFString = { nashiUnimplemented("kCTFontFeaturesAttribute") }()
public let kCTFontFeatureSettingsAttribute: CFString = { nashiUnimplemented("kCTFontFeatureSettingsAttribute") }()
public let kCTFontFixedAdvanceAttribute: CFString = { nashiUnimplemented("kCTFontFixedAdvanceAttribute") }()
public let kCTFontOrientationAttribute: CFString = { nashiUnimplemented("kCTFontOrientationAttribute") }()
public let kCTFontFormatAttribute: CFString = { nashiUnimplemented("kCTFontFormatAttribute") }()
public let kCTFontRegistrationScopeAttribute: CFString = { nashiUnimplemented("kCTFontRegistrationScopeAttribute") }()
public let kCTFontPriorityAttribute: CFString = { nashiUnimplemented("kCTFontPriorityAttribute") }()
public let kCTFontEnabledAttribute: CFString = { nashiUnimplemented("kCTFontEnabledAttribute") }()
public let kCTFontDownloadableAttribute: CFString = { nashiUnimplemented("kCTFontDownloadableAttribute") }()
public let kCTFontDownloadedAttribute: CFString = { nashiUnimplemented("kCTFontDownloadedAttribute") }()
public let kCTFontSymbolicTrait: CFString = { nashiUnimplemented("kCTFontSymbolicTrait") }()
public let kCTFontWeightTrait: CFString = { nashiUnimplemented("kCTFontWeightTrait") }()
public let kCTFontWidthTrait: CFString = { nashiUnimplemented("kCTFontWidthTrait") }()
public let kCTFontSlantTrait: CFString = { nashiUnimplemented("kCTFontSlantTrait") }()

public var kCTFontClassMaskShift: Int { nashiUnimplemented("kCTFontClassMaskShift") }

@frozen public struct CTFontSymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { nashiUnimplemented("CTFontSymbolicTraits.init(rawValue:)") }

    public static var traitItalic: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitItalic") }
    public static var traitBold: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitBold") }
    public static var traitExpanded: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitExpanded") }
    public static var traitCondensed: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitCondensed") }
    public static var traitMonoSpace: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitMonoSpace") }
    public static var traitVertical: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitVertical") }
    public static var traitUIOptimized: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitUIOptimized") }
    public static var traitColorGlyphs: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitColorGlyphs") }
    public static var traitComposite: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitComposite") }
    public static var traitClassMask: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.traitClassMask") }
    @available(*, deprecated)
    public static var italicTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.italicTrait") }
    @available(*, deprecated)
    public static var boldTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.boldTrait") }
    @available(*, deprecated)
    public static var expandedTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.expandedTrait") }
    @available(*, deprecated)
    public static var condensedTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.condensedTrait") }
    @available(*, deprecated)
    public static var monoSpaceTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.monoSpaceTrait") }
    @available(*, deprecated)
    public static var verticalTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.verticalTrait") }
    @available(*, deprecated)
    public static var uiOptimizedTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.uiOptimizedTrait") }
    @available(*, deprecated)
    public static var colorGlyphsTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.colorGlyphsTrait") }
    @available(*, deprecated)
    public static var compositeTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.compositeTrait") }
    @available(*, deprecated)
    public static var classMaskTrait: CTFontSymbolicTraits { nashiUnimplemented("CTFontSymbolicTraits.classMaskTrait") }
}

@frozen public struct CTFontStylisticClass: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { nashiUnimplemented("CTFontStylisticClass.init(rawValue:)") }

    public static var classOldStyleSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classOldStyleSerifs") }
    public static var classTransitionalSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classTransitionalSerifs") }
    public static var classModernSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classModernSerifs") }
    public static var classClarendonSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classClarendonSerifs") }
    public static var classSlabSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classSlabSerifs") }
    public static var classFreeformSerifs: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classFreeformSerifs") }
    public static var classSansSerif: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classSansSerif") }
    public static var classOrnamentals: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classOrnamentals") }
    public static var classScripts: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classScripts") }
    public static var classSymbolic: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.classSymbolic") }
    @available(*, deprecated)
    public static var oldStyleSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.oldStyleSerifsClass") }
    @available(*, deprecated)
    public static var transitionalSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.transitionalSerifsClass") }
    @available(*, deprecated)
    public static var modernSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.modernSerifsClass") }
    @available(*, deprecated)
    public static var clarendonSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.clarendonSerifsClass") }
    @available(*, deprecated)
    public static var slabSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.slabSerifsClass") }
    @available(*, deprecated)
    public static var freeformSerifsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.freeformSerifsClass") }
    @available(*, deprecated)
    public static var sansSerifClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.sansSerifClass") }
    @available(*, deprecated)
    public static var ornamentalsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.ornamentalsClass") }
    @available(*, deprecated)
    public static var scriptsClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.scriptsClass") }
    @available(*, deprecated)
    public static var symbolicClass: CTFontStylisticClass { nashiUnimplemented("CTFontStylisticClass.symbolicClass") }
}

@frozen public struct CTFontTableOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { nashiUnimplemented("CTFontTableOptions.init(rawValue:)") }

    @available(iOS, introduced: 3.2, deprecated: 6.0)
    public static var excludeSynthetic: CTFontTableOptions { nashiUnimplemented("CTFontTableOptions.excludeSynthetic") }
}

public typealias CTFontTableTag = FourCharCode

public var kCTFontTableBASE: Int { nashiUnimplemented("kCTFontTableBASE") }
public var kCTFontTableCFF: Int { nashiUnimplemented("kCTFontTableCFF") }
public var kCTFontTableDSIG: Int { nashiUnimplemented("kCTFontTableDSIG") }
public var kCTFontTableEBDT: Int { nashiUnimplemented("kCTFontTableEBDT") }
public var kCTFontTableEBLC: Int { nashiUnimplemented("kCTFontTableEBLC") }
public var kCTFontTableEBSC: Int { nashiUnimplemented("kCTFontTableEBSC") }
public var kCTFontTableGDEF: Int { nashiUnimplemented("kCTFontTableGDEF") }
public var kCTFontTableGPOS: Int { nashiUnimplemented("kCTFontTableGPOS") }
public var kCTFontTableGSUB: Int { nashiUnimplemented("kCTFontTableGSUB") }
public var kCTFontTableJSTF: Int { nashiUnimplemented("kCTFontTableJSTF") }
public var kCTFontTableLTSH: Int { nashiUnimplemented("kCTFontTableLTSH") }
public var kCTFontTableOS2: Int { nashiUnimplemented("kCTFontTableOS2") }
public var kCTFontTablePCLT: Int { nashiUnimplemented("kCTFontTablePCLT") }
public var kCTFontTableVDMX: Int { nashiUnimplemented("kCTFontTableVDMX") }
public var kCTFontTableVORG: Int { nashiUnimplemented("kCTFontTableVORG") }
public var kCTFontTableZapf: Int { nashiUnimplemented("kCTFontTableZapf") }
public var kCTFontTableAcnt: Int { nashiUnimplemented("kCTFontTableAcnt") }
public var kCTFontTableAvar: Int { nashiUnimplemented("kCTFontTableAvar") }
public var kCTFontTableBdat: Int { nashiUnimplemented("kCTFontTableBdat") }
public var kCTFontTableBhed: Int { nashiUnimplemented("kCTFontTableBhed") }
public var kCTFontTableBloc: Int { nashiUnimplemented("kCTFontTableBloc") }
public var kCTFontTableBsln: Int { nashiUnimplemented("kCTFontTableBsln") }
public var kCTFontTableCmap: Int { nashiUnimplemented("kCTFontTableCmap") }
public var kCTFontTableCvar: Int { nashiUnimplemented("kCTFontTableCvar") }
public var kCTFontTableCvt: Int { nashiUnimplemented("kCTFontTableCvt") }
public var kCTFontTableFdsc: Int { nashiUnimplemented("kCTFontTableFdsc") }
public var kCTFontTableFeat: Int { nashiUnimplemented("kCTFontTableFeat") }
public var kCTFontTableFmtx: Int { nashiUnimplemented("kCTFontTableFmtx") }
public var kCTFontTableFpgm: Int { nashiUnimplemented("kCTFontTableFpgm") }
public var kCTFontTableFvar: Int { nashiUnimplemented("kCTFontTableFvar") }
public var kCTFontTableGasp: Int { nashiUnimplemented("kCTFontTableGasp") }
public var kCTFontTableGlyf: Int { nashiUnimplemented("kCTFontTableGlyf") }
public var kCTFontTableGvar: Int { nashiUnimplemented("kCTFontTableGvar") }
public var kCTFontTableHdmx: Int { nashiUnimplemented("kCTFontTableHdmx") }
public var kCTFontTableHead: Int { nashiUnimplemented("kCTFontTableHead") }
public var kCTFontTableHhea: Int { nashiUnimplemented("kCTFontTableHhea") }
public var kCTFontTableHmtx: Int { nashiUnimplemented("kCTFontTableHmtx") }
public var kCTFontTableHsty: Int { nashiUnimplemented("kCTFontTableHsty") }
public var kCTFontTableJust: Int { nashiUnimplemented("kCTFontTableJust") }
public var kCTFontTableKern: Int { nashiUnimplemented("kCTFontTableKern") }
public var kCTFontTableKerx: Int { nashiUnimplemented("kCTFontTableKerx") }
public var kCTFontTableLcar: Int { nashiUnimplemented("kCTFontTableLcar") }
public var kCTFontTableLoca: Int { nashiUnimplemented("kCTFontTableLoca") }
public var kCTFontTableMaxp: Int { nashiUnimplemented("kCTFontTableMaxp") }
public var kCTFontTableMort: Int { nashiUnimplemented("kCTFontTableMort") }
public var kCTFontTableMorx: Int { nashiUnimplemented("kCTFontTableMorx") }
public var kCTFontTableName: Int { nashiUnimplemented("kCTFontTableName") }
public var kCTFontTableOpbd: Int { nashiUnimplemented("kCTFontTableOpbd") }
public var kCTFontTablePost: Int { nashiUnimplemented("kCTFontTablePost") }
public var kCTFontTablePrep: Int { nashiUnimplemented("kCTFontTablePrep") }
public var kCTFontTableProp: Int { nashiUnimplemented("kCTFontTableProp") }
public var kCTFontTableSbit: Int { nashiUnimplemented("kCTFontTableSbit") }
public var kCTFontTableSbix: Int { nashiUnimplemented("kCTFontTableSbix") }
public var kCTFontTableTrak: Int { nashiUnimplemented("kCTFontTableTrak") }
public var kCTFontTableVhea: Int { nashiUnimplemented("kCTFontTableVhea") }
public var kCTFontTableVmtx: Int { nashiUnimplemented("kCTFontTableVmtx") }
