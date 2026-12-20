// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_viewWillLayoutSubviews(_ r: Recorder) {
    let reference = {
        let _: () -> Void = UIHostingController(rootView: EmptyView()).viewWillLayoutSubviews
    }
    _ = reference
    r.record("compiles", true)
}
