// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_AnyView_init_erasing(_ r: Recorder) {
    let reference = {
        let _: AnyView = AnyView(erasing: EmptyView())
    }
    _ = reference
    r.record("compiles", true)
}
