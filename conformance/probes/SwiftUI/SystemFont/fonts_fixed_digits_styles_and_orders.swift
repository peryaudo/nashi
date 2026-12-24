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

@MainActor
func probe_SwiftUI_SystemFont_fonts_fixed_digits_styles_and_orders(_ r: Recorder) {
    for (label, font) in [("body", Font.body), ("headline", Font.headline)] {
        let string = "1111.1111"
        record(r, label + "_digits", Text(verbatim: string).font(font.monospacedDigit()), length: 9)
        record(r, label + "_boldAfter", Text(verbatim: string).font(font.monospacedDigit().bold()), length: 9)
        record(r, label + "_boldBefore", Text(verbatim: string).font(font.bold().monospacedDigit()), length: 9)
        record(r, label + "_heavyAfter", Text(verbatim: string).font(font.monospacedDigit().weight(.heavy)), length: 9)
        record(r, label + "_heavyBefore", Text(verbatim: string).font(font.weight(.heavy).monospacedDigit()), length: 9)
        r.record(label + "_onesAsZeros", same(
            Text(verbatim: "1111").font(font.bold().monospacedDigit()),
            Text(verbatim: "0000").font(font.bold().monospacedDigit())))
    }
}
