// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

private struct CaretReturnView: View {
    @State private var text = ""
    @State private var submitted: String?

    var body: some View {
        VStack {
            TextField("Item", text: $text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 20))
                .submitLabel(.done)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit { submitted = text }
                .frame(height: 40)
            if let submitted {
                Text("Submitted: \(submitted)")
            }
            Spacer()
        }
        .padding(.horizontal)
    }
}

@MainActor
final class CaretReturnAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: CaretReturnView())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(CaretReturnAppDelegate.self))
