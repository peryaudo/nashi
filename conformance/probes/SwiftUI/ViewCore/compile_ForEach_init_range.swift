// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_ForEach_init_range(_ r: Recorder) {
    let reference = {
        let _: ForEach<Range<Int>, Int, EmptyView> = ForEach(0..<2) { _ in EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
