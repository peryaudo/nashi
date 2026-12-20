// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationView_compile_columns_style(_ r: Recorder) {
    let reference = { NavigationView { EmptyView() }.navigationViewStyle(.columns) }
    _ = reference
    r.record("compiles", true)
}
