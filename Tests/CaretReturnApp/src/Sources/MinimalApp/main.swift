// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

@MainActor
private func recordEditingViews(_ event: String) {
    guard let window = (UIApplication.shared.delegate as? CaretReturnAppDelegate)?.window else { return }
    func field(in view: UIView) -> UITextField? {
        if let field = view as? UITextField { return field }
        return view.subviews.lazy.compactMap { field(in: $0) }.first
    }
    guard let field = field(in: window) else { return }
    func frames(in view: UIView) -> [CGRect] {
        view.subviews.flatMap { child in
            let publicFrames = type(of: child) == UIView.self ? [child.convert(child.bounds, to: field)] : []
            return publicFrames + frames(in: child)
        }
    }
    print("CaretReturn \(event) text=\(field.text ?? "") focused=\(field.isFirstResponder) views=\(frames(in: field))")
    fflush(nil)
}

private struct CaretReturnView: View {
    @State private var text = ""
    @State private var submitted: String?

    var body: some View {
        VStack {
            TextField("Item", text: Binding(get: { text }, set: {
                text = $0
                recordEditingViews("edit")
            }))
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 20))
                .submitLabel(.done)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit {
                    recordEditingViews("submit")
                    submitted = text
                }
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
