// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_compile_Alignment_members(_ r: Recorder) {
    let reference = {
        let _: [Alignment] = [.topLeading, .top, .topTrailing, .bottomLeading, .bottom]
        let _: HorizontalAlignment = Alignment.center.horizontal
        let _: VerticalAlignment = Alignment.center.vertical
        let _: Alignment = Alignment(horizontal: .trailing, vertical: .top)
    }
    _ = reference
    r.record("compiles", true)
}
