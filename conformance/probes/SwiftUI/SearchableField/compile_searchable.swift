// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SearchableField_compile_searchable(_ r: Recorder) {
    let reference = { (view: Text, text: Binding<String>, placement: SearchFieldPlacement, prompt: Text?) in
        view.searchable(text: text, placement: placement, prompt: prompt)
    }
    let automatic: () -> SearchFieldPlacement = { .automatic }
    _ = reference
    _ = automatic
    r.record("compiles", true)
}
