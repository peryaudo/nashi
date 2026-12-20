// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_compile_TupleView_value(_ r: Recorder) {
    let reference = {
        let _: (EmptyView, EmptyView) = TupleView((EmptyView(), EmptyView())).value
    }
    _ = reference
    r.record("compiles", true)
}
