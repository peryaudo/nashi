// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_willMove(_ r: Recorder) {
    let reference = {
        let _: (UIViewController?) -> Void = UIHostingController(rootView: EmptyView()).willMove(toParent:)
    }
    _ = reference
    r.record("compiles", true)
}
