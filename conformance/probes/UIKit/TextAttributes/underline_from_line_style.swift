// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

func probe_UIKit_TextAttributes_underline_from_line_style(_ r: Recorder) {
    r.record("plain", NSUnderlineStyle(Text.LineStyle(pattern: .solid, color: nil)).rawValue)
    r.record("dot", NSUnderlineStyle(Text.LineStyle(pattern: .dot, color: nil)).rawValue)
    r.record("dash", NSUnderlineStyle(Text.LineStyle(pattern: .dash, color: nil)).rawValue)
    r.record("dashDot", NSUnderlineStyle(Text.LineStyle(pattern: .dashDot, color: nil)).rawValue)
    r.record("dashDotDot", NSUnderlineStyle(Text.LineStyle(pattern: .dashDotDot, color: nil)).rawValue)
    r.record("colored", NSUnderlineStyle(Text.LineStyle(pattern: .dot, color: .red)).rawValue)
}
