// SPDX-License-Identifier: Apache-2.0

// The app of test_swiftui_form_parts_picture_and_taps: a form with each part the area draws,
// and behind a button a ContentUnavailableView with each of its parts.

import Foundation
import SwiftUI

private struct Screen: View {
    @State private var sound = true
    @State private var trash = true
    @State private var empty = false
    var body: some View {
        if empty {
            ContentUnavailableView {
                Label("Nothing", systemImage: "trash")
            } description: {
                Text("No items yet")
            } actions: {
                Button(action: { record("add") }) { Text("Add") }
            }
        } else {
            Form {
                Section {
                    Toggle("Sound", isOn: Binding(get: { sound }, set: { sound = $0; record("sound \($0)") }))
                    Toggle("Trash", systemImage: "trash",
                           isOn: Binding(get: { trash }, set: { trash = $0; record("trash \($0)") }))
                    LabeledContent("Name", value: "Harbor")
                    Button(action: { record("open"); empty = true }) { Text("Open") }
                }
                Section {
                    Text("Last")
                } header: {
                    Text("Tail")
                }
            }
        }
    }
}

private func record(_ event: String) {
    print("form \(event)")
    fflush(nil)
}

@main struct FormPartsApp: App {
    var body: some Scene {
        WindowGroup { Screen() }
    }
}
