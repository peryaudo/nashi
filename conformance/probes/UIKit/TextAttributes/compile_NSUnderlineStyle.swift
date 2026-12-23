// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_NSUnderlineStyle(_ r: Recorder) {
    let styles: [NSUnderlineStyle] = [
        .single, .thick, .double, .patternDot, .patternDash, .patternDashDot,
        .patternDashDotDot, .byWord,
    ]
    let made: (Int) -> NSUnderlineStyle = NSUnderlineStyle.init(rawValue:)
    let raw: Int = made(0).rawValue
    _ = (styles, raw)
    r.record("compiled", true)
}
