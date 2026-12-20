// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_View_transformEnvironment(_ r: Recorder) {
    let reference = {
        let _: any View = EmptyView().transformEnvironment(\.colorScheme) { $0 = .dark }
    }
    _ = reference
    r.record("compiles", true)
}
