// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_maple_harbor_evening(_ r: Recorder) {
    let font = UIFont.systemFont(ofSize: 22)
    r.record("ascender", Double(font.ascender))
    r.record("descender", Double(font.descender))
    r.record("lineHeight", Double(font.lineHeight))
    r.record("leading", Double(font.leading))
    for (key, string) in [("latin", "Osaka"), ("kana", "さくらサクラ"), ("kanji", "京都府宇治市"), ("mixed", "Osaka 大阪のまち")] {
        let size = (string as NSString).size(withAttributes: [.font: font])
        let width = Double(size.width)
        let height = Double(size.height)
        r.record(key + ".measure", text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
    }
}
