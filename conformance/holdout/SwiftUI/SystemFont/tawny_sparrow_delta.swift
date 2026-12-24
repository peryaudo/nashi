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
func probe_SwiftUI_SystemFont_tawny_sparrow_delta(_ r: Recorder) {
    let string = "Hamburgefons fjord"
    let fonts: [(String, Font)] = [("sized", .system(size: 19)), ("title", .title), ("caption", .caption)]
    for (label, font) in fonts {
        let upright = Text(verbatim: string).font(font)
        let slanted = Text(verbatim: string).font(font.italic())
        record(r, label + "_upright", upright, length: 18)
        record(r, label + "_italic", slanted, length: 18)
        r.record(label + "_sameSize", same(upright, slanted))
        r.record(label + "_textAsFont", same(Text(verbatim: string).font(font).italic(), slanted))
    }
}
