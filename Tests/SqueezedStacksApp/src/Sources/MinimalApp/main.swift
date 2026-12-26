// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// A stack that the software keyboard leaves too little room for (docs/spec/SwiftUI/Layout.md).
// Each view says its frame through a preference, and one text outside the stack's layout lists them
// all, so the recorded tree holds every frame.
private struct Frames: PreferenceKey {
    static var defaultValue: [String: String] { [:] }

    static func reduce(value: inout [String: String], nextValue: () -> [String: String]) {
        value.merge(nextValue()) { $1 }
    }
}

extension View {
    fileprivate func reported(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let frame = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [
                    name: String(format: "%.1f %.1f %.1f %.1f", frame.minX, frame.minY, frame.width, frame.height),
                ])
            }
        }
    }
}

private struct Root: View {
    @State private var name = ""
    @State private var frames: [String: String] = [:]
    @FocusState private var focused: Bool
    private let picture: UIImage = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 600, height: 300)
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }()

    private func font(_ size: CGFloat) -> Font { .custom("LiberationSans", size: size) }

    private var card: some View {
        VStack(spacing: 16) {
            Text("Join the reading room")
                .font(font(24))
                .reported("title")
            Text("Write the name your neighbors know you by, so that they can find you.")
                .font(font(18))
                .multilineTextAlignment(.center)
                .reported("message")
            HStack(spacing: 8) {
                TextField("Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .focused($focused)
                    .reported("field")
                Button("Enter") {}
                    .reported("button")
            }
            .font(font(17))
            .reported("row")
        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .reported("card")
        .padding(28)
        .reported("padded")
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(uiImage: picture)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 240)
                .reported("picture")
            Spacer(minLength: 0)
            card
            Spacer(minLength: 0)
        }
        .reported("stack")
        // Outside the stack's layout, so that the scenario finds it whatever the stack does.
        .overlay(alignment: .topTrailing) {
            Button("Close") { focused = false }
                .font(font(17))
                .padding(8)
        }
        .onPreferenceChange(Frames.self) { value in MainActor.assumeIsolated { frames = value } }
        .overlay(alignment: .topLeading) {
            Text(frames.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: "\n"))
                .font(font(10))
                .allowsHitTesting(false)
        }
    }
}

@MainActor
final class SqueezedStacksAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(SqueezedStacksAppDelegate.self))
