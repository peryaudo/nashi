// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_loadView(_ r: Recorder) {
    let reference = {
        let _: () -> Void = UIHostingController(rootView: EmptyView()).loadView
    }
    _ = reference
    r.record("compiles", true)
}
