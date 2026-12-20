// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_View_id(_ r: Recorder) {
    let reference = {
        let _: any View = EmptyView().id(7)
    }
    _ = reference
    r.record("compiles", true)
}
