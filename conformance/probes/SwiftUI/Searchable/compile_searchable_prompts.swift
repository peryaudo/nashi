// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Searchable_compile_searchable_prompts(_ r: Recorder) {
    func stringPrompt<S: StringProtocol>(_ text: Binding<String>, _ prompt: S) -> some View {
        Color.clear.searchable(text: text, prompt: prompt)
    }
    let keyPrompt = { (text: Binding<String>, prompt: LocalizedStringKey) in
        Color.clear.searchable(text: text, prompt: prompt)
    }
    let placementPrompt = { (text: Binding<String>, placement: SearchFieldPlacement, prompt: Substring) in
        Color.clear.searchable(text: text, placement: placement, prompt: prompt)
    }
    let runtimePrompt = { (text: Binding<String>, prompt: String) in stringPrompt(text, prompt) }
    _ = runtimePrompt
    _ = keyPrompt
    _ = placementPrompt
    r.record("compiles", true)
}
