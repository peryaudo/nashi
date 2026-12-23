// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_SystemFont_willow_canyon_daybreak(_ r: Recorder) {
    let font = CTFontCreateWithName("NashiNoSuchFont" as CFString, 23, nil)
    r.record("postScriptName", CTFontCopyPostScriptName(font) as String)
    r.record("ascent", Double(CTFontGetAscent(font)))
    r.record("descent", Double(CTFontGetDescent(font)))
    r.record("leading", Double(CTFontGetLeading(font)))
    for (key, string) in [("latin", "Osaka"), ("kana", "さくらサクラ"), ("kanji", "京都府宇治市"), ("mixed", "Osaka 大阪のまち")] {
        let attributed = NSAttributedString(string: string, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]) as CFAttributedString
        let line = CTLineCreateWithAttributedString(attributed)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        r.record(key + ".metrics", [Double(ascent), Double(descent), Double(leading)])
        let height = Double(ascent + descent + leading)
        r.record(key + ".measure", text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
    }
}
