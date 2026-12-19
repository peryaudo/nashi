// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_fixed_cgcolor(_ r: Recorder) {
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
        let quartz = color.cgColor
        r.record(name + ".space", quartz.colorSpace?.name as String?)
        r.record(name + ".count", quartz.numberOfComponents)
        r.record(name + ".components", quartz.components?.map { Double($0) })
        r.record(name + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        r.record(name + ".alpha", Double(quartz.alpha))
    }
}
