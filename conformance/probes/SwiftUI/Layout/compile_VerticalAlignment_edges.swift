// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_VerticalAlignment_edges(_ r: Recorder) {
    let reference = {
        let _: [VerticalAlignment] = [.top, .bottom]
    }
    _ = reference
    r.record("compiles", true)
}
