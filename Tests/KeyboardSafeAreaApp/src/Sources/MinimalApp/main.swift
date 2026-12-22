// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

// A marker is a plain UIView told apart in the recorded tree by its red component.
private struct Marker: UIViewRepresentable {
    let id: Int

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = UIColor(red: CGFloat(id) / 255, green: 0.5, blue: 0, alpha: 0.2)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}

private struct Report: UIViewRepresentable {
    let text: String

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.isUserInteractionEnabled = false
        label.textColor = .clear
        label.isAccessibilityElement = false
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) { label.text = text }
}

private struct Reader: View {
    let name: String

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            Report(text: "\(name) \(frame.minY) \(frame.height) \(insets.top) \(insets.bottom)")
        }
    }
}

private struct Root: View {
    @State private var text = ""
    @FocusState private var focused: Bool

    private func fixed(_ id: Int) -> some View {
        Marker(id: id).frame(width: 39 + CGFloat(id), height: 10)
    }

    private func column(_ id: Int) -> some View {
        Marker(id: id).frame(width: 8)
    }

    private func place<Content: View>(_ x: CGFloat, @ViewBuilder _ content: () -> Content) -> some View {
        content().offset(x: x).allowsHitTesting(false)
    }

    var body: some View {
        VStack(spacing: 10) {
            TextField("Name", text: $text).focused($focused).frame(height: 40)
            Button("Done") { focused = false }
            Spacer()
        }
        // Fixed views at the bottom.
        .overlay(alignment: .bottom) { fixed(1).allowsHitTesting(false) }
        .overlay(alignment: .bottom) { place(-150) { fixed(2).ignoresSafeArea(.keyboard) } }
        .overlay(alignment: .bottom) { place(-100) { fixed(3).ignoresSafeArea(.container) } }
        .overlay(alignment: .bottom) { place(-50) { fixed(4).ignoresSafeArea() } }
        .overlay(alignment: .bottom) { place(50) { VStack { Spacer(); fixed(5) }.ignoresSafeArea(.keyboard) } }
        .overlay { place(100) { fixed(6) } }
        .overlay { place(150) { VStack { Spacer(); fixed(7).ignoresSafeArea(.keyboard); Color.clear.frame(height: 100) } } }
        // Flexible views.
        .overlay(alignment: .leading) { place(0) { column(20) } }
        .overlay(alignment: .leading) { place(10) { column(21).ignoresSafeArea(.keyboard) } }
        .overlay(alignment: .leading) { place(20) { column(22).ignoresSafeArea(.container) } }
        .overlay(alignment: .leading) { place(30) { column(23).ignoresSafeArea() } }
        .overlay(alignment: .leading) { place(40) { column(24).ignoresSafeArea(.keyboard, edges: .top) } }
        .overlay(alignment: .leading) { place(50) { column(25).ignoresSafeArea(.container).ignoresSafeArea(.keyboard) } }
        .overlay(alignment: .leading) { place(60) { column(26).ignoresSafeArea(.keyboard).ignoresSafeArea(.container) } }
        // Geometry readers and their insets.
        .overlay { place(0) { Reader(name: "plain") } }
        .overlay { place(0) { Reader(name: "keyboard").ignoresSafeArea(.keyboard) } }
        .overlay { place(0) { Reader(name: "container").ignoresSafeArea(.container) } }
        .overlay { place(0) { Reader(name: "all").ignoresSafeArea() } }
    }
}

@MainActor
final class KeyboardAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(KeyboardAppDelegate.self))
