// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_didMove(_ r: Recorder) {
    let reference = {
        let _: (UIViewController?) -> Void = UIHostingController(rootView: EmptyView()).didMove(toParent:)
    }
    _ = reference
    r.record("compiles", true)
}
