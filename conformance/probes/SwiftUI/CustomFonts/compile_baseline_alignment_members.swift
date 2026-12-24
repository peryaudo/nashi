// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_compile_baseline_alignment_members(_ r: Recorder) {
    let reference = {
        let _: [VerticalAlignment] = [.firstTextBaseline, .lastTextBaseline]
        let _: [Alignment] = [.leadingFirstTextBaseline, .centerFirstTextBaseline, .trailingFirstTextBaseline,
                              .leadingLastTextBaseline, .centerLastTextBaseline, .trailingLastTextBaseline]
    }
    _ = reference
    r.record("compiles", true)
}
