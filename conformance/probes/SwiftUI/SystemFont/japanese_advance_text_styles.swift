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
func probe_SwiftUI_SystemFont_japanese_advance_text_styles(_ r: Recorder) {
    let styles: [(String, Font)] = [("body", .body), ("headline", .headline), ("caption", .caption), ("largeTitle", .largeTitle)]
    for (styleName, font) in styles {
        for string in ["ひらがなカタカナ", "東京都渋谷区", "Tokyo 東京のかな"] {
            record(r, "\(styleName).\(string)", string.utf16.count, Text(verbatim: string).font(font))
        }
    }
}
