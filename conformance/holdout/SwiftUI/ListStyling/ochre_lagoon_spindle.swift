// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_ochre_lagoon_spindle(_ r: Recorder) {
    let reference = {
        let _ = Text("a").listRowInsets(.bottom, 3)
        let _ = Text("a").listRowSeparator(.visible, edges: VerticalEdge.Set(.bottom))
        let _ = Text("a").contentMargins(.leading, 4, for: .scrollContent)
        let _ = Section(footer: EmptyView()) { Text("a") }
        let _ = List { Text("a") }.listStyle(.inset).scrollContentBackground(.visible)
    }
    _ = reference
    r.record("compiles", true)
}
