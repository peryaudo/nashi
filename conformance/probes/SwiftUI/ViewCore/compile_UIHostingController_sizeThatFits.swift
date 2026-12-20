// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_sizeThatFits(_ r: Recorder) {
    let reference = {
        let _: (CGSize) -> CGSize = UIHostingController(rootView: EmptyView()).sizeThatFits(in:)
    }
    _ = reference
    r.record("compiles", true)
}
