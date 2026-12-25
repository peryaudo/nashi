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
func probe_SwiftUI_SystemFont_japanese_advance_text_weights(_ r: Recorder) {
    let strings: [(String, String)] = [("ぬx10", "ぬぬぬぬぬぬぬぬぬぬ"), ("アx10", "アアアアアアアアアア"), ("東x10", "東東東東東東東東東東"), ("、x10", "、、、、、、、、、、"), ("Ａx10", "ＡＡＡＡＡＡＡＡＡＡ"), ("ｱx10", "ｱｱｱｱｱｱｱｱｱｱ")]
    let weights: [(String, Font.Weight)] = [("medium", .medium), ("semibold", .semibold), ("bold", .bold)]
    for size in [12, 17, 34] {
        for (weightName, weight) in weights {
            let font = Font.system(size: CGFloat(size), weight: weight)
            for (label, string) in strings {
                record(r, "\(weightName).\(label)@\(size)", string.utf16.count, Text(verbatim: string).font(font))
            }
        }
    }
}
