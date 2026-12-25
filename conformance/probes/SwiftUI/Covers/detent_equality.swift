// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private struct First: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? { 100 }
}

private struct Second: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? { 100 }
}

@MainActor
func probe_SwiftUI_Covers_detent_equality(_ r: Recorder) {
    let pairs: [(String, PresentationDetent, PresentationDetent)] = [
        ("sameHeight", .height(400), .height(400)), ("otherHeight", .height(400), .height(401)),
        ("sameFraction", .fraction(0.5), .fraction(0.5)), ("fullFraction", .fraction(1), .large),
        ("halfFraction", .fraction(0.5), .medium), ("large", .large, .large), ("largeMedium", .large, .medium),
        ("sameCustom", .custom(First.self), .custom(First.self)),
        ("otherCustom", .custom(First.self), .custom(Second.self)),
        ("customHeight", .custom(First.self), .height(100))
    ]
    for (name, a, b) in pairs {
        r.record(name, a == b)
    }
    let set: Set<PresentationDetent> = [.height(300), .height(300), .large, .fraction(1)]
    r.record("setCount", set.count)
}
