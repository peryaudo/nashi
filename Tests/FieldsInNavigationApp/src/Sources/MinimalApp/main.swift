// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// The frame and the safe area insets of what it lies over, logged at first and at each change.
private struct Reader: View {
    let name: String

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            let report = "\(name) \(frame.minY) \(frame.height) \(insets.top) \(insets.bottom)"
            Color.clear.onChange(of: report, initial: true) {
                print("frame \(report)")
                fflush(nil)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct Page: View {
    @State private var note = ""
    @State private var sent = ""

    var body: some View {
        ScrollView {
            Text("Sent \(sent)")
        }
        .overlay { Reader(name: "content") }
        .safeAreaInset(edge: .bottom) {
            TextField("Note", text: $note)
                .submitLabel(.send)
                .onSubmit { sent = note }
                .frame(height: 40)
                .overlay { Reader(name: "inset") }
        }
        .navigationTitle("Page")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Root: View {
    @State private var name = ""
    @State private var sent = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name).onSubmit { sent = name }
                NavigationLink("Page") { Page() }
                Text("Sent \(sent)")
            }
            .overlay { Reader(name: "form") }
            .navigationTitle("Form")
            .navigationBarTitleDisplayMode(.inline)
        }
        .overlay { Reader(name: "stack") }
    }
}

@MainActor
final class FieldsAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(FieldsAppDelegate.self))
