// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_table_tag_values(_ r: Recorder) {
    let tags: [(String, Int)] = [("BASE", kCTFontTableBASE), ("CFF", kCTFontTableCFF), ("DSIG", kCTFontTableDSIG), ("EBDT", kCTFontTableEBDT), ("EBLC", kCTFontTableEBLC), ("EBSC", kCTFontTableEBSC), ("GDEF", kCTFontTableGDEF), ("GPOS", kCTFontTableGPOS), ("GSUB", kCTFontTableGSUB), ("JSTF", kCTFontTableJSTF), ("LTSH", kCTFontTableLTSH), ("OS2", kCTFontTableOS2), ("PCLT", kCTFontTablePCLT), ("VDMX", kCTFontTableVDMX), ("VORG", kCTFontTableVORG), ("Zapf", kCTFontTableZapf), ("Acnt", kCTFontTableAcnt), ("Avar", kCTFontTableAvar), ("Bdat", kCTFontTableBdat), ("Bhed", kCTFontTableBhed), ("Bloc", kCTFontTableBloc), ("Bsln", kCTFontTableBsln), ("Cmap", kCTFontTableCmap), ("Cvar", kCTFontTableCvar), ("Cvt", kCTFontTableCvt), ("Fdsc", kCTFontTableFdsc), ("Feat", kCTFontTableFeat), ("Fmtx", kCTFontTableFmtx), ("Fpgm", kCTFontTableFpgm), ("Fvar", kCTFontTableFvar), ("Gasp", kCTFontTableGasp), ("Glyf", kCTFontTableGlyf), ("Gvar", kCTFontTableGvar), ("Hdmx", kCTFontTableHdmx), ("Head", kCTFontTableHead), ("Hhea", kCTFontTableHhea), ("Hmtx", kCTFontTableHmtx), ("Hsty", kCTFontTableHsty), ("Just", kCTFontTableJust), ("Kern", kCTFontTableKern), ("Kerx", kCTFontTableKerx), ("Lcar", kCTFontTableLcar), ("Loca", kCTFontTableLoca), ("Maxp", kCTFontTableMaxp), ("Mort", kCTFontTableMort), ("Morx", kCTFontTableMorx), ("Name", kCTFontTableName), ("Opbd", kCTFontTableOpbd), ("Post", kCTFontTablePost), ("Prep", kCTFontTablePrep), ("Prop", kCTFontTableProp), ("Sbit", kCTFontTableSbit), ("Sbix", kCTFontTableSbix), ("Trak", kCTFontTableTrak), ("Vhea", kCTFontTableVhea), ("Vmtx", kCTFontTableVmtx)]
    for (label, tag) in tags { r.record(label, tag) }
    r.record("excludeSynthetic", CTFontTableOptions.excludeSynthetic.rawValue)
}
