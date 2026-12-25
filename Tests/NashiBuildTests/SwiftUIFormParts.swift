// SPDX-License-Identifier: Apache-2.0

// The app of test_swiftui_form_parts_picture_and_taps: a form with each part the area draws,
// behind a button a ContentUnavailableView with each of its parts, and behind that the two searches, each
// followed by a view built with the words it should show.

import Foundation
import SwiftUI

private struct Screen: View {
    @State private var sound = true
    @State private var trash = true
    @State private var subtitled = true
    @State private var empty = false
    @State private var search = 0
    var body: some View {
        if search > 0 {
            Group {
                if search == 1 {
                    ContentUnavailableView.search(text: "harbor")
                } else if search == 2 {
                    worded("No Results for \u{201C}harbor\u{201D}")
                } else if search == 3 {
                    ContentUnavailableView.search
                } else {
                    worded("No Results")
                }
            }
            .onTapGesture { record("search \(search)"); search += 1 }
        } else if empty {
            ContentUnavailableView {
                Label("Nothing", systemImage: "trash")
            } description: {
                Text("No items yet")
            } actions: {
                Button(action: { record("add"); search = 1 }) { Text("Add") }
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
                    LabeledContent {
                        Text("Value")
                    } label: {
                        Text("Title")
                        Text("Under the title")
                    }
                    Toggle(isOn: Binding(get: { subtitled }, set: { subtitled = $0; record("subtitled \($0)") })) {
                        Text("Switch")
                        Text("Under the switch")
                    }
                } header: {
                    Text("Tail")
                }
            }
        }
    }
}

private func worded(_ title: String) -> some View {
    ContentUnavailableView {
        Label(title, systemImage: "magnifyingglass")
    } description: {
        Text("Check the spelling or try a new search.")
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
