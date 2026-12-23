// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_japanese_preferred_headline(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .headline)
    r.record("ascender", Double(font.ascender))
    r.record("descender", Double(font.descender))
    r.record("lineHeight", Double(font.lineHeight))
    r.record("leading", Double(font.leading))
    for (key, string) in [("latin", "Tokyo"), ("kana", "ひらがなカタカナ"), ("kanji", "東京都渋谷区"), ("mixed", "Tokyo 東京のかな")] {
        let size = (string as NSString).size(withAttributes: [.font: font])
        let width = Double(size.width)
        let height = Double(size.height)
        r.record(key + ".measure", text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
    }
}
