// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_fixed_getHue(_ r: Recorder) {
    let colors: [(String, UIColor)] = [
        ("black", .black),
        ("darkGray", .darkGray),
        ("gray", .gray),
        ("lightGray", .lightGray),
        ("white", .white),
        ("clear", .clear),
        ("red", .red),
        ("green", .green),
        ("blue", .blue),
        ("cyan", .cyan),
        ("magenta", .magenta),
        ("yellow", .yellow),
        ("brown", .brown),
        ("orange", .orange),
        ("purple", .purple),
        ("darkText", .darkText),
        ("lightText", .lightText)
    ]
    for (name, color) in colors {
        var v0: CGFloat = 11
        var v1: CGFloat = 12
        var v2: CGFloat = 13
        var v3: CGFloat = 14
        let ok = color.getHue(&v0, saturation: &v1, brightness: &v2, alpha: &v3)
        let values = [v0, v1, v2, v3]
        r.record(name + ".success", ok)
        r.record(name + ".values", values.map { Double($0) })
        r.record(name + ".bits", values.map { String(Double($0).bitPattern, radix: 16) })
    }
}
