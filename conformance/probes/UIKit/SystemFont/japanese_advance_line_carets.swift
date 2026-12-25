// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_SystemFont_japanese_advance_line_carets(_ r: Recorder) {
    let string = "あア東、「」ＡｱっーA"
    for size in [12, 17, 34] {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .regular)
        let attributed = NSAttributedString(string: string, attributes: [.font: font]) as CFAttributedString
        let line = CTLineCreateWithAttributedString(attributed)
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
        let height = Double(ascent + descent + leading)
        r.record("width@\(size)", text: TextMeasurement(lines: [.init(location: 0, length: string.utf16.count, width: width, height: height)], width: width, height: height))
        for index in 0...string.utf16.count {
            let offset = CTLineGetOffsetForStringIndex(line, index, nil)
            r.record("offset\(index)@\(size)", [Double(offset)], as: .geometry)
        }
    }
}
