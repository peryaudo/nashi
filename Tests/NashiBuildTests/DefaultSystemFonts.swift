// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreText

let style = CommandLine.arguments[1]
let expectedURL = URL(fileURLWithPath: CommandLine.arguments[2])
let bold = style.hasPrefix("Bold")
let italic = style.hasSuffix("Italic")
let base = bold ? UIFont.boldSystemFont(ofSize: 17) : UIFont.systemFont(ofSize: 17)
var traits: UIFontDescriptor.SymbolicTraits = bold ? [.traitBold] : []
if italic { traits.insert(.traitItalic) }
let system = UIFont(descriptor: base.fontDescriptor.withSymbolicTraits(traits)!, size: 17)
precondition(CTFontManagerRegisterFontsForURL(expectedURL, .process, nil))
let expected = CTFontCreateWithName(expectedURL.lastPathComponent == "BIZUDGothic-Regular.ttf"
    ? "BIZUDGothic-Regular" : "LiberationSans" + (style == "Regular" ? "" : "-" + style), 17, nil)
let name = CTFontCopyPostScriptName(expected) as String
precondition(name != "NashiSystemFont-Regular" && name != "Helvetica")
let named = UIFont(name: name, size: 17)!
precondition(system.fontDescriptor.symbolicTraits.contains(.traitItalic) ==
             named.fontDescriptor.symbolicTraits.contains(.traitItalic))
for text in ["AV To Wa", "The quick brown fox", "fij IIl 123"] {
    let string = text as NSString
    precondition(string.size(withAttributes: [.font: system]).width ==
                 string.size(withAttributes: [.font: named]).width)
}
print("font verified")
