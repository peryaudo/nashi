// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_ForEach_content(_ r: Recorder) {
    let reference = {
        let _: (Int) -> EmptyView = ForEach([1], id: \.self) { _ in EmptyView() }.content
    }
    _ = reference
    r.record("compiles", true)
}
