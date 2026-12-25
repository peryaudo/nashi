// SPDX-License-Identifier: Apache-2.0
// Effects put around a text field that is already on screen, and taken off again (docs/spec/SwiftUI/ViewEffects.md).
import Glibc
import SwiftUI

private struct Fields: View {
    @State private var text = ""
    @State private var secret = ""
    @State private var loading = false
    @State private var pressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: { loading.toggle() }, label: { Text("loading") }).frame(width: 200, height: 60)
            Button(action: { pressed.toggle() }, label: { Text("pressed") }).frame(width: 200, height: 60)
            TextField("name", text: Binding(get: { text }, set: { if $0 != text { text = $0; log("name \($0)") } }))
                .frame(width: 200, height: 60)
                .allowsHitTesting(!loading)
                .scaleEffect(pressed ? 0.95 : 1)
            SecureField("secret", text: Binding(get: { secret }, set: { if $0 != secret { secret = $0; log("secret \($0)") } }))
                .frame(width: 200, height: 60)
                .rotationEffect(.degrees(pressed ? 2 : 0))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
    }

    private func log(_ line: String) {
        print("effect \(line)")
        fflush(nil)
    }
}

@main private struct ViewEffectsFieldsApp: App {
    var body: some Scene { WindowGroup { Fields() } }
}
