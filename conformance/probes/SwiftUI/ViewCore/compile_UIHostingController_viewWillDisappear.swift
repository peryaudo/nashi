// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_viewWillDisappear(_ r: Recorder) {
    let reference = {
        let _: (Bool) -> Void = UIHostingController(rootView: EmptyView()).viewWillDisappear(_:)
    }
    _ = reference
    r.record("compiles", true)
}
