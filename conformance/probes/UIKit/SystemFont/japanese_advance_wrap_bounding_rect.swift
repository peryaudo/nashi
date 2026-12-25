// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

private func block(_ r: Recorder, _ key: String, _ size: CGSize, _ font: UIFont) {
    let width = Double(size.width)
    let height = Double(size.height)
    r.record(key + ".lines", Int((height / Double(font.lineHeight)).rounded()))
    r.record(key + ".measure", text: TextMeasurement(lines: [], width: width, height: height))
}

func probe_UIKit_SystemFont_japanese_advance_wrap_bounding_rect(_ r: Recorder) {
    let strings: [(String, String)] = [
        ("hiragana", "かわうそぺりかんもぐらやどかりふくろうあざらしこうもりはりねずみらくだしまうまき"),
        ("kanji", "東京都渋谷区神南公園通郵便局前交差点北側歩道橋下自転車駐輪場利用案内掲示板設置場"),
        ("sentence", "灯台の猫は、霧の夜に鐘を三度鳴らす。「船が来たぞ」と亀が叫ぶと、鴎は屋根へ逃げた。")
    ]
    for size in [12, 17, 34] {
        let font = UIFont.systemFont(ofSize: CGFloat(size), weight: .regular)
        for (name, string) in strings {
            for width in [100, 160, 200, 257, 343] {
                let rect = (string as NSString).boundingRect(with: CGSize(width: CGFloat(width), height: 10000),
                                                             options: .usesLineFragmentOrigin,
                                                             attributes: [.font: font], context: nil)
                block(r, "\(name)@\(size)w\(width)", rect.size, font)
            }
        }
    }
}
