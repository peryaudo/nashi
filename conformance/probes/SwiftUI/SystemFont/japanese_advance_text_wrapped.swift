// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func fitted<V: View>(_ view: V, width: CGFloat = 10000) -> CGSize {
    let host = UIHostingController(rootView: view.environment(\.locale, Locale(identifier: "en_US")))
    return host.sizeThatFits(in: CGSize(width: width, height: 10000))
}

@MainActor
private func record<V: View>(_ r: Recorder, _ key: String, _ length: Int, _ view: V) {
    let size = fitted(view)
    let width = Double(size.width)
    let height = Double(size.height)
    r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: length, width: width, height: height)], width: width, height: height))
}

@MainActor
func probe_SwiftUI_SystemFont_japanese_advance_text_wrapped(_ r: Recorder) {
    let strings: [(String, String)] = [
        ("hiragana", "かわうそぺりかんもぐらやどかりふくろうあざらしこうもりはりねずみらくだしまうまき"),
        ("kanji", "東京都渋谷区神南公園通郵便局前交差点北側歩道橋下自転車駐輪場利用案内掲示板設置場"),
        ("sentence", "灯台の猫は、霧の夜に鐘を三度鳴らす。「船が来たぞ」と亀が叫ぶと、鴎は屋根へ逃げた。")
    ]
    let font = Font.system(size: 17, weight: .regular)
    let oneLine = Double(fitted(Text(verbatim: "あ").font(font)).height)
    for (name, string) in strings {
        for width in [100, 160, 200, 257] {
            let size = fitted(Text(verbatim: string).font(font), width: CGFloat(width))
            let height = Double(size.height)
            r.record("\(name)@w\(width).lines", Int((height / oneLine).rounded()))
            r.record("\(name)@w\(width).measure", text: TextMeasurement(lines: [], width: Double(size.width), height: height))
        }
    }
}
