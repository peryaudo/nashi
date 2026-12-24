// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// What no probe can do (docs/spec/SwiftUI/TextFields.md): taps and the software keyboard's keys on
// SwiftUI's text fields, and the entries an accessibility client reads of them. The texts below the
// fields say what the app saw. Each field's row is 40 points high, so the scenario's points find it.
private struct Root: View {
    enum Spot: Hashable { case name, secret, mail, notes }

    @State private var name = ""
    @State private var secret = ""
    @State private var mail = ""
    @State private var notes = ""
    @State private var events: [String] = []
    @FocusState private var spot: Spot?

    var body: some View {
        VStack(spacing: 10) {
            TextField("Name", text: $name)
                .focused($spot, equals: .name)
                .onSubmit { events.append("name") }
                .frame(height: 40)
            SecureField("Password", text: $secret)
                .focused($spot, equals: .secret)
                .onSubmit { events.append("secret") }
                .frame(height: 40)
            TextField(text: $mail, prompt: Text("you@example.org")) { Text("Mail") }
                .focused($spot, equals: .mail)
                .submitLabel(.done)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .onSubmit { events.append("mail") }
                .frame(height: 40)
            TextField("Notes", text: $notes, axis: .vertical)
                .focused($spot, equals: .notes)
                .textFieldStyle(.plain)
                .onSubmit { events.append("notes") }
                .frame(height: 40)
            Text("name \(name)")
            Text("secret \(secret)")
            Text("mail \(mail)")
            Text("notes \(notes)")
            Text("focus \(spot.map { "\($0)" } ?? "none")")
            Text("submits \(events.joined(separator: " "))")
            Spacer()
        }
    }
}

@MainActor
final class TextFieldsAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(TextFieldsAppDelegate.self))
