// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_EdgeInsets_members(_ r: Recorder) {
    let reference = {
        let insets = EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
        let _: [CGFloat] = [insets.top, insets.leading, insets.bottom, insets.trailing]
    }
    _ = reference
    r.record("compiles", true)
}
