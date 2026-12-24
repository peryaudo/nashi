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

private extension View {
    func inColumn() -> some View { VStack(spacing: 0) { self } }
}

@MainActor
func probe_SwiftUI_SystemFont_fonts_view_modifiers_against_text(_ r: Recorder) {
    let string = "Waffle 111.0"
    let font = Font.system(size: 33)
    record(r, "textDigits", Text(verbatim: string).monospacedDigit().font(font), length: 12)
    record(r, "viewDigits", Text(verbatim: string).inColumn().monospacedDigit().font(font), length: 12)
    record(r, "textItalic", Text(verbatim: string).italic().font(font), length: 12)
    record(r, "viewItalic", Text(verbatim: string).inColumn().italic().font(font), length: 12)
    record(r, "viewBold", Text(verbatim: string).inColumn().bold().font(font), length: 12)
    r.record("textOffUnderItalicView", same(
        Text(verbatim: string).italic(false).inColumn().italic().font(font), Text(verbatim: string).font(font)))
    r.record("italicOnThenOff", same(
        Text(verbatim: string).italic().italic(false).font(font), Text(verbatim: string).font(font)))
    r.record("viewDigitsAsFont", same(
        Text(verbatim: string).inColumn().monospacedDigit().font(font),
        Text(verbatim: string).font(font.monospacedDigit())))
    r.record("viewDigitsReachExplicitFont", same(
        Text(verbatim: string).font(font).inColumn().monospacedDigit(),
        Text(verbatim: string).font(font.monospacedDigit())))
}
