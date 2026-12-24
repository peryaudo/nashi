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
func probe_SwiftUI_SystemFont_saffron_newt_glacier(_ r: Recorder) {
    let font = Font.system(size: 18, weight: .semibold)
    for string in ["111111", "000000", "Wide ilk"] {
        let plain = Text(verbatim: string).font(font)
        let fixed = Text(verbatim: string).font(font.monospacedDigit())
        record(r, string + "_plain", plain, length: string.utf16.count)
        record(r, string + "_digits", fixed, length: string.utf16.count)
        r.record(string + "_unchanged", same(plain, fixed))
    }
    r.record("onesAsZeros", same(Text(verbatim: "111111").font(font.monospacedDigit()),
                                 Text(verbatim: "000000").font(font.monospacedDigit())))
}
