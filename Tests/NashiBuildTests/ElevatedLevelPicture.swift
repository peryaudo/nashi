// SPDX-License-Identifier: Apache-2.0
// Presented content in the picture of a session: background, a box of a system color and, in SwiftUI, a text
// (docs/spec/UIKit/ElevatedLevel.md). NASHI_TEST_SCREEN names the screen.
import Foundation
import SwiftUI
import UIKit

private let screen = ProcessInfo.processInfo.environment["NASHI_TEST_SCREEN"]!

private struct Parts: View {
    let title: String

    var body: some View {
        VStack(spacing: 0) {
            Color(uiColor: .secondarySystemBackground).frame(width: 200, height: 60)
            Text(title)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct Lower: View {
    @State private var shown = true

    var body: some View {
        Parts(title: "Lower").sheet(isPresented: $shown) { Parts(title: "Upper") }
    }
}

private struct Root: View {
    @State private var shown = true

    var body: some View {
        let under = Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
        if screen == "cover" {
            under.fullScreenCover(isPresented: $shown) { Parts(title: "Cover") }
        } else if screen == "stack" {
            under.sheet(isPresented: $shown) { Lower() }
        } else {
            under.sheet(isPresented: $shown) { Parts(title: "Sheet") }
        }
    }
}

private final class Presenter: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard presentedViewController == nil else { return }
        let sheet = UIViewController()
        let box = UIView(frame: CGRect(x: 101, y: 100, width: 200, height: 60))
        box.backgroundColor = .secondarySystemBackground
        sheet.view.addSubview(box)
        sheet.modalPresentationStyle = .pageSheet
        present(sheet, animated: false)
    }
}

private final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let root = Presenter()
        root.view.backgroundColor = .systemBackground
        window.rootViewController = root
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

private struct ElevatedPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}

@main @MainActor private enum Main {
    static func main() {
        if screen == "controller" {
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
        } else {
            ElevatedPictureApp.main()
        }
    }
}
