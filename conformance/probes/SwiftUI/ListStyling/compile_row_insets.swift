// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_row_insets(_ r: Recorder) {
    let reference = {
        let _ = Text("a").listRowInsets(nil)
        let _ = Text("a").listRowInsets(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
        let _ = Text("a").listRowInsets(.init())
        let _ = Text("a").listRowInsets(.leading, 25)
        let _ = Text("a").listRowInsets(.all, nil)
        let _ = Text("a").listRowInsets(.horizontal, CGFloat?.none)
    }
    _ = reference
    r.record("compiles", true)
}
