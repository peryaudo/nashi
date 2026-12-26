// SPDX-License-Identifier: Apache-2.0
// An app of the item harness/scenario-swipe: what a drag of one finger reaches.
// It is recorded twice, to see whether drags that rest end at the same places both times.
import SwiftUI

struct SwipeForm: View {
    @State private var volume = 0.5
    @State private var tapped = false

    var body: some View {
        VStack(spacing: 16) {
            // Stays on the screen while the form scrolls.
            Text("Drag")
                .accessibilityIdentifier("title")
                .padding(.top, 8)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(0..<12) { index in
                        Text("Tile \(index)")
                            .frame(width: 80, height: 44)
                            .background(Color.blue)
                    }
                }
            }
            .frame(width: 300, height: 44)
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0..<4) { index in
                        Text("Page \(index)")
                            .frame(width: 300, height: 100)
                            .background(index % 2 == 0 ? Color.yellow : Color.green)
                    }
                }
            }
            .scrollTargetBehavior(.paging)
            .frame(width: 300, height: 100)
            Form {
                Slider(value: $volume, onEditingChanged: { editing in
                    if !editing { print("Swipe: slider \(Int((volume * 100).rounded()))") }
                })
                .accessibilityLabel("Volume")
                ForEach(0..<18) { index in
                    if index == 16 {
                        // The label fills the row: the tap at the row's middle is not what this app is about.
                        Button {
                            print("Swipe: tapped")
                            tapped = true
                        } label: {
                            Text(tapped ? "Row 16 tapped" : "Row 16")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        Text("Row \(index)")
                    }
                }
            }
        }
    }
}

struct SwipeRoot: View {
    @State private var shown = true

    var body: some View {
        Text("Behind the sheet")
            .sheet(isPresented: $shown) {
                SwipeForm().interactiveDismissDisabled()
            }
    }
}

struct SwipeApp: App {
    var body: some Scene {
        WindowGroup { SwipeRoot() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
SwipeApp.main()
