// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_ForEach_data(_ r: Recorder) {
    let reference = {
        let _: [Int] = ForEach([1], id: \.self) { _ in EmptyView() }.data
    }
    _ = reference
    r.record("compiles", true)
}
