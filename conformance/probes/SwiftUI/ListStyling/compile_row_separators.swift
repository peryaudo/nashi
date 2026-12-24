// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_row_separators(_ r: Recorder) {
    let reference = {
        let _ = Text("a").listRowSeparator(.hidden)
        let _ = Text("a").listRowSeparator(.visible, edges: .top)
        let _ = Text("a").listRowSeparator(.automatic, edges: [.top, .bottom])
        let _ = Text("a").listRowSeparatorTint(Color.red)
        let _ = Text("a").listRowSeparatorTint(nil)
        let _ = Text("a").listRowSeparatorTint(.blue, edges: .all)
    }
    _ = reference
    r.record("compiles", true)
}
