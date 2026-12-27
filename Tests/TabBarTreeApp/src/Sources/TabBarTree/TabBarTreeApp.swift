// SPDX-License-Identifier: Apache-2.0
// The app of the item SwiftUI/TabBarTree: a bar with a symbol, a drawn image, a title alone and an image
// alone, over a List, a ScrollView and plain content, turned to landscape and back.
import SwiftUI
import UIKit

@main
@MainActor
struct TabBarTreeApp {
    static func main() {
        UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil,
                          NSStringFromClass(TabBarTreeDelegate.self))
    }
}

@MainActor
final class TabBarTreeDelegate: UIResponder, UIApplicationDelegate {
    static var allowedOrientations: UIInterfaceOrientationMask = .portrait

    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Tab bar tree", sessionRole: session.role)
        configuration.delegateClass = TabBarTreeSceneDelegate.self
        return configuration
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        Self.allowedOrientations
    }
}

@objc(TabBarTreeSceneDelegate)
@MainActor
final class TabBarTreeSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = TabBarTreeHostingController(rootView: RootView(turn: { [weak self] mask in
            self?.turn(mask)
        }))
        self.window = window
        window.makeKeyAndVisible()
    }

    private func turn(_ mask: UIInterfaceOrientationMask) {
        guard let scene = window?.windowScene,
              let root = window?.rootViewController else { return }
        TabBarTreeDelegate.allowedOrientations = mask
        var controller: UIViewController? = root
        while let current = controller {
            current.setNeedsUpdateOfSupportedInterfaceOrientations()
            controller = current.presentedViewController
        }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask)) { error in
            print("TabBarTree: orientation request failed: \(error)")
        }
    }
}

@MainActor
final class TabBarTreeHostingController: UIHostingController<RootView> {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        TabBarTreeDelegate.allowedOrientations
    }
}

struct RootView: View {
    let turn: @MainActor (UIInterfaceOrientationMask) -> Void
    @State private var selection = 0

    private let square = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 20)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 2, y: 2, width: 20, height: 16))
    }.withRenderingMode(.alwaysTemplate)

    var body: some View {
        TabView(selection: $selection) {
            Tab("Rows", systemImage: "star", value: 0) {
                List(0..<40, id: \.self) { Text("Row \($0)") }
            }
            Tab(value: 1) {
                ScrollView {
                    VStack { ForEach(0..<40, id: \.self) { Text("Line \($0)") } }.frame(maxWidth: .infinity)
                }
            } label: {
                Label { Text("Lines") } icon: { Image(uiImage: square) }
            }
            .badge(3)
            Tab(value: 2) {
                Text("Plain")
            } label: {
                Text("A considerably longer title")
            }
            .badge("New")
            Tab(value: 3) {
                Color.clear
            } label: {
                Image(uiImage: square)
            }
        }
        .tint(.orange)
        .overlay(alignment: .topTrailing) {
            HStack {
                Button("Turn Landscape") { turn(.landscapeRight) }
                Button("Turn Portrait") { turn(.portrait) }
            }
            .buttonStyle(.borderedProminent)
            .padding(.trailing)
        }
    }
}
