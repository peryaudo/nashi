// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_NSUnderlineStyle(_ r: Recorder) {
    let styles: [(String, NSUnderlineStyle)] = [
        ("empty", []), ("single", .single), ("thick", .thick), ("double", .double),
        ("patternDot", .patternDot), ("patternDash", .patternDash),
        ("patternDashDot", .patternDashDot), ("patternDashDotDot", .patternDashDotDot),
        ("byWord", .byWord),
    ]
    for (name, style) in styles { r.record(name, style.rawValue) }
}
