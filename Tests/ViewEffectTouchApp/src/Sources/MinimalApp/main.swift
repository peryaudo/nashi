// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// What no probe can do (docs/spec/SwiftUI/ViewEffects.md): taps on a gesture written outside an
// effect. Each row is 70 points high and centered, so the scenario's points find it; the text below
// the rows counts the taps each gesture received.
private struct Root: View {
    @State private var counts = Array(repeating: 0, count: 11)

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 70)
            row(Color.blue.frame(width: 100, height: 40).allowsHitTesting(false).padding(15)
                .onTapGesture { counts[0] += 1 })
            row(Color.blue.frame(width: 100, height: 40).allowsHitTesting(false).frame(width: 200, height: 60)
                .onTapGesture { counts[1] += 1 })
            row(Color.blue.frame(width: 100, height: 40).padding(15)
                .onTapGesture { counts[2] += 1 })
            row(Color.blue.frame(width: 60, height: 60).clipShape(Circle())
                .onTapGesture { counts[3] += 1 })
            row(Color.blue.frame(width: 200, height: 40).frame(width: 100, height: 40).clipped()
                .onTapGesture { counts[4] += 1 })
            row(Color.blue.frame(width: 120, height: 60).scaleEffect(0.5)
                .onTapGesture { counts[5] += 1 })
            row(Color.blue.frame(width: 60, height: 20).rotationEffect(.degrees(90))
                .onTapGesture { counts[6] += 1 })
            row(Color.blue.frame(width: 100, height: 40).scaleEffect(0.5).padding(15)
                .onTapGesture { counts[7] += 1 })
            row(Color.blue.frame(width: 60, height: 40).position(x: 50, y: 30).frame(width: 200, height: 60)
                .onTapGesture { counts[8] += 1 })
            row(Color.blue.frame(width: 60, height: 60).clipShape(Circle()).padding(5)
                .onTapGesture { counts[9] += 1 })
            row(Color.blue.frame(width: 100, height: 40).allowsHitTesting(false).padding(15).contentShape(Rectangle())
                .onTapGesture { counts[10] += 1 })
            Text(counts.map(String.init).joined(separator: " "))
            Spacer()
        }
        .ignoresSafeArea()
    }

    private func row(_ content: some View) -> some View {
        content.frame(height: 70)
    }
}

@MainActor
final class ViewEffectTouchAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(ViewEffectTouchAppDelegate.self))
