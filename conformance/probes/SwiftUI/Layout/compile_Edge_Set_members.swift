// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_Edge_Set_members(_ r: Recorder) {
    let reference = {
        let _: Edge.Set = .vertical
        let _: Edge.Set = Edge.Set(Edge.top)
    }
    _ = reference
    r.record("compiles", true)
}
