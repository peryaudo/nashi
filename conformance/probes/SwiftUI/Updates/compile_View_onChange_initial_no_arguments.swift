// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Updates_compile_View_onChange_initial_no_arguments(_ r: Recorder) {
    let reference = {
        let _: any View = EmptyView().onChange(of: 1, initial: true) { () in }
    }
    _ = reference
    r.record("compiles", true)
}
