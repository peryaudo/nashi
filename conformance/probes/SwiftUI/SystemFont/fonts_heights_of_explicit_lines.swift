// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func fitted<V: View>(_ view: V) -> CGSize {
    let host = UIHostingController(rootView: view.environment(\.locale, Locale(identifier: "en_US")))
    return host.sizeThatFits(in: CGSize(width: 100000, height: 100000))
}

@MainActor
private func record<V: View>(_ r: Recorder, _ key: String, _ view: V, length: Int) {
    let size = fitted(view)
    let width = Double(size.width), height = Double(size.height)
    r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: length, width: width, height: height)],
                                        width: width, height: height))
}

@MainActor
private func same<A: View, B: View>(_ first: A, _ second: B) -> Bool {
    let a = fitted(first), b = fitted(second)
    return abs(a.width - b.width) < 0.01 && abs(a.height - b.height) < 0.01
}

private let weights: [(String, Font.Weight)] = [
    ("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("regular", .regular),
    ("medium", .medium), ("semibold", .semibold), ("bold", .bold), ("heavy", .heavy), ("black", .black)
]

@MainActor
func probe_SwiftUI_SystemFont_fonts_heights_of_explicit_lines(_ r: Recorder) {
    let fonts: [(String, Font)] = [("footnote", .footnote), ("body", .body), ("thirteen", .system(size: 13))]
    for (label, font) in fonts {
        var heights: [Double] = []
        for count in [1, 4, 10] {
            let string = Array(repeating: "Hg", count: count).joined(separator: "\n")
            heights.append(Double(fitted(Text(verbatim: string).font(font)).height))
        }
        r.record(label, heights, as: .geometry)
    }
}
