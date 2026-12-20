// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class LaunchSceneDelegate: NSObject, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
}

private final class LaunchDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool { true }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool { true }
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = LaunchSceneDelegate.self
        return configuration
    }
}

private struct LaunchApp: App {
    @UIApplicationDelegateAdaptor(LaunchDelegate.self) var delegate
    var body: some Scene { WindowGroup { EmptyView() } }
}

@MainActor
func probe_SwiftUI_AppScene_compile_launch(_ r: Recorder) {
    func entry<A: App>(_ type: A.Type) { A.main() }
    _ = entry as (LaunchApp.Type) -> Void
    r.record("compiles", true)
}
