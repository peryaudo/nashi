// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_content_margins(_ r: Recorder) {
    let placements: [ContentMarginPlacement] = [.automatic, .scrollContent, .scrollIndicators]
    let reference = {
        let _ = Text("a").contentMargins(20)
        let _ = Text("a").contentMargins(20, for: .scrollContent)
        let _ = Text("a").contentMargins(.horizontal, 20)
        let _ = Text("a").contentMargins(.all, CGFloat?.none, for: .scrollIndicators)
        let _ = Text("a").contentMargins(.all, EdgeInsets())
        let _ = Text("a").contentMargins(.vertical, EdgeInsets(), for: .automatic)
    }
    _ = reference
    r.record("compiles", placements.count)
}
