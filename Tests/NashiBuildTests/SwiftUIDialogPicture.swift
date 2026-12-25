// SPDX-License-Identifier: Apache-2.0
// An alert, an alert with a text field and a confirmation dialog in the picture of a session, and what
// taps on them do (docs/spec/SwiftUI/Dialogs.md).
import SwiftUI
import UIKit

private func log(_ line: String) {
    print(line)
    fflush(nil)
}

// What the field with the focus asks of the keyboard.
@MainActor private func logTraits() {
    func field(_ view: UIView) -> UITextField? {
        if let field = view as? UITextField { return field }
        return view.subviews.lazy.compactMap(field).first
    }
    let windows = UIApplication.shared.connectedScenes.flatMap { ($0 as? UIWindowScene)?.windows ?? [] }
    guard let found = windows.lazy.compactMap(field).first else { return log("no field") }
    log("traits \(found.keyboardType == .emailAddress) \(found.returnKeyType == .done) \(found.autocapitalizationType == .none)")
}

// A page over the root whose alert closes it.
private struct Leaving: View {
    let leave: (DismissAction) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var asking = false

    var body: some View {
        Color.white
            .onAppear { asking = true }
            .alert("Leave", isPresented: $asking) {
                Button("Discard", role: .destructive) { leave(dismiss) }
            }
    }
}

private struct Root: View {
    @State private var asking = true
    @State private var naming = false
    @State private var choosing = false
    @State private var listing = false
    @State private var sheeted = false
    @State private var covered = false
    @State private var name = ""

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Color.white.frame(height: 40)
                Button("Name") { naming = true }
                Button("List") { listing = true }
                Button("Sheet") { sheeted = true }
                Button("Cover") { covered = true }
                Spacer()
            }
            Button("Open") { choosing = true }
                .confirmationDialog("Share photo", isPresented: $choosing, titleVisibility: .visible) {
                    Button("Copy link") { log("copy") }
                    Button("Remove", role: .destructive) { log("remove") }
                } message: {
                    Text("Anyone with the link can see it.")
                }
        }
        .alert("Delete draft", isPresented: $asking) {
            Button("Delete", role: .destructive) { log("delete") }.accessibilityIdentifier("delete")
            Button("Keep", role: .cancel) { log("keep") }
        } message: {
            Text("This cannot be undone.")
        }
        .alert("Sign in", isPresented: $naming) {
            TextField("Account", text: $name)
                .keyboardType(.emailAddress).submitLabel(.done).textInputAutocapitalization(.never)
                .onSubmit { log("submit") }
                .onChange(of: name) { _, new in log("name \(new)") }
            Button("Enter") {
                logTraits()
                log("enter")
            }
        }
        .alert("Sixteen", isPresented: $listing) {
            ForEach(1..<17, id: \.self) { number in Button("Entry \(number)") { log("entry \(number)") } }
        }
        .sheet(isPresented: $sheeted, onDismiss: { log("sheet closed") }) {
            Leaving { dismiss in dismiss() }
        }
        .fullScreenCover(isPresented: $covered, onDismiss: { log("cover closed") }) {
            Leaving { _ in covered = false }
        }
        .onChange(of: asking) { log("asking \(asking)") }
        .onChange(of: choosing) { log("choosing \(choosing)") }
    }
}

@main private struct DialogPictureApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
