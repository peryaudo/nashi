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
func probe_SwiftUI_SystemFont_fonts_weights_agree_with_uikit(_ r: Recorder) {
    let string = "Vexed quilt 70"
    let pairs: [(String, Font.Weight, UIFont.Weight)] = [
        ("ultraLight", .ultraLight, .ultraLight), ("thin", .thin, .thin), ("light", .light, .light),
        ("regular", .regular, .regular), ("medium", .medium, .medium), ("semibold", .semibold, .semibold),
        ("bold", .bold, .bold), ("heavy", .heavy, .heavy), ("black", .black, .black)
    ]
    for (label, weight, uiWeight) in pairs {
        let text = Text(verbatim: string).font(.system(size: 34, weight: weight))
        let reference = (string as NSString).size(withAttributes: [
            .font: UIFont.systemFont(ofSize: 34, weight: uiWeight)])
        r.record(label, abs(fitted(text).width - reference.width) <= 1)
    }
}
