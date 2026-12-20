// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SearchableField_compile_toolbar_empty(_ r: Recorder) {
    let reference = { (view: Text) in
        view.toolbar { ToolbarItem { } }
    }
    _ = reference
    r.record("compiles", true)
}
