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
final class TabBarTreeDelegate: UIResponder, UIApplicationDelegate {}

@objc(TabBarTreeSceneDelegate)
@MainActor
final class TabBarTreeSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = TabBarTreeHostingController(rootView: RootView())
        self.window = window
        window.makeKeyAndVisible()

        NotificationCenter.default.addObserver(self, selector: #selector(deviceTurned),
                                               name: UIDevice.orientationDidChangeNotification, object: nil)
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        NotificationCenter.default.removeObserver(self)
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
    }

    @objc private func deviceTurned() {
        guard let scene = window?.windowScene else { return }
        let orientation: UIInterfaceOrientationMask
        switch UIDevice.current.orientation {
        case .portrait: orientation = .portrait
        case .landscapeLeft: orientation = .landscapeRight
        case .landscapeRight: orientation = .landscapeLeft
        default: return
        }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: orientation)) { error in
            print("TabBarTree: orientation request failed: \(error)")
        }
    }
}

@MainActor
final class TabBarTreeHostingController: UIHostingController<RootView> {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .allButUpsideDown }
}

struct RootView: View {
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
    }
}
