// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_row_background(_ r: Recorder) {
    let reference = {
        let _ = Text("a").listRowBackground(Color.red)
        let _ = Text("a").listRowBackground(nil as Color?)
        let _ = Text("a").listRowBackground(Optional(Text("b")))
        let _ = Text("a").listRowBackground(EmptyView())
    }
    _ = reference
    r.record("compiles", true)
}
