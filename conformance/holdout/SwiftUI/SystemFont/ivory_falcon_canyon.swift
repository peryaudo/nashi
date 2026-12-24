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
func probe_SwiftUI_SystemFont_ivory_falcon_canyon(_ r: Recorder) {
    let designs: [(String, Font.Design)] = [("default", .default), ("serif", .serif),
                                            ("rounded", .rounded), ("monospaced", .monospaced)]
    for size in [13, 28] as [CGFloat] {
        let base = fitted(Text(verbatim: "Grasp 4180 iW").font(.system(size: size)))
        for (label, design) in designs {
            let key = label + "_" + String(Int(size))
            let text = Text(verbatim: "Grasp 4180 iW").font(.system(size: size, design: design))
            record(r, key, text, length: 13)
            r.record(key + "_heightAsOmitted", abs(fitted(text).height - base.height) < 0.01)
            r.record(key + "_narrowAsWide", same(
                Text(verbatim: "iiiiii").font(.system(size: size, design: design)),
                Text(verbatim: "WWWWWW").font(.system(size: size, design: design))))
        }
    }
}
