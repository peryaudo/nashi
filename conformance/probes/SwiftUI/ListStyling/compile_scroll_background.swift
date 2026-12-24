// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_scroll_background(_ r: Recorder) {
    let reference = {
        let _ = List { Text("a") }.scrollContentBackground(.hidden)
        let _ = List { Text("a") }.scrollContentBackground(Visibility.visible)
        let _ = List { Text("a") }.scrollContentBackground(.automatic)
    }
    _ = reference
    r.record("compiles", true)
}
