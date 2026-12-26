// SPDX-License-Identifier: Apache-2.0
// An app of the item harness/recording-pictures: a long press on the line opens its context menu.
import SwiftUI

struct PressMenu: View {
    @State private var state = "Not copied"

    var body: some View {
        VStack(spacing: 24) {
            Text(state)
            Text("Hold me")
                .padding(24)
                .contextMenu {
                    Button("Copy item") {
                        print("PressMenu: copy")
                        state = "Copied"
                    }
                    Button("Keep item") { print("PressMenu: keep") }
                }
        }
    }
}

struct PressMenuApp: App {
    var body: some Scene {
        WindowGroup { PressMenu() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
PressMenuApp.main()
