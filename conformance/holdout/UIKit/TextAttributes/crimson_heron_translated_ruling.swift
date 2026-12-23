// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

func probe_UIKit_TextAttributes_crimson_heron_translated_ruling(_ r: Recorder) {
    r.record("dot", NSUnderlineStyle(Text.LineStyle(pattern: .dot, color: .blue)).rawValue)
    r.record("dashDotDot", NSUnderlineStyle(Text.LineStyle(pattern: .dashDotDot, color: .green)).rawValue)
}
