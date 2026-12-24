// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

@MainActor
func probe_SwiftUI_ListStyling_compile_section_footers(_ r: Recorder) {
    let reference = {
        let _ = Section { Text("a") } footer: { Text("f") }
        let _ = Section { Text("a") } header: { Text("h") } footer: { Text("f") }
        let _ = Section(header: Text("h"), footer: Text("f")) { Text("a") }
        let _ = Section(footer: Text("f")) { Text("a") }
    }
    _ = reference
    r.record("compiles", true)
}
