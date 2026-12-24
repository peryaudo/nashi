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

private let categories: [(String, ContentSizeCategory, UIContentSizeCategory)] = [
    ("extraSmall", .extraSmall, .extraSmall),
    ("large", .large, .large),
    ("accessibilityExtraExtraExtraLarge", .accessibilityExtraExtraExtraLarge, .accessibilityExtraExtraExtraLarge)
]

@MainActor
func probe_SwiftUI_SystemFont_fonts_sizes_under_categories(_ r: Recorder) {
    for (label, category, _) in categories {
        record(r, label + "_size", Text(verbatim: "Hamburgefons").font(.system(size: 21))
            .environment(\.sizeCategory, category), length: 12)
        record(r, label + "_body", Text(verbatim: "Hamburgefons").font(.body)
            .environment(\.sizeCategory, category), length: 12)
    }
}
