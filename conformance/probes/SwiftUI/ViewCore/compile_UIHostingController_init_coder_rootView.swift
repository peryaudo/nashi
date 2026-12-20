// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_UIHostingController_init_coder_rootView(_ r: Recorder) {
    let reference = {
        let _: (NSCoder) -> UIHostingController<EmptyView>? = { UIHostingController(coder: $0, rootView: EmptyView()) }
    }
    _ = reference
    r.record("compiles", true)
}
