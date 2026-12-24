// SPDX-License-Identifier: Apache-2.0
// Text fields in a session: their picture, taps, typing and the return key (docs/spec/SwiftUI/TextFields.md).
import SwiftUI

private struct Root: View {
    enum Spot: Hashable { case name, mail }

    @State private var name = ""
    @State private var mail = ""
    @State private var notes = "first\nsecond"
    @State private var secret = ""
    @State private var long = "one\ntwo"
    @State private var submits = 0
    @FocusState private var spot: Spot?

    var body: some View {
        VStack(spacing: 20) {
            TextField("Name", text: $name).focused($spot, equals: .name)
            TextField("Mail", text: $mail, prompt: Text("you@example.org"))
                .textFieldStyle(.roundedBorder)
                .focused($spot, equals: .mail)
                .onSubmit { submits += 1 }
            TextField("Notes", text: $notes, axis: .vertical)
            SecureField("Password", text: $secret)
            Text("focus \(spot == .name ? "name" : spot == .mail ? "mail" : "none")")
                .accessibilityAddTraits(.isHeader)
            Text("submits \(submits) \(name) \(mail)")
            TextField("Long", text: $long, axis: .vertical)
                .frame(height: 40)
                .accessibilityAddTraits([.isHeader, .isButton])
                .accessibilityRemoveTraits(.isButton)
            Spacer()
        }
        .padding(20)
    }
}

@main private struct TextFieldPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
