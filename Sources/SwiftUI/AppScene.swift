// SPDX-License-Identifier: Apache-2.0

import Foundation
@_spi(NashiImplementation) import UIKit
internal import NashiRuntime

// AppScene Q3–Q5: registration is lazy, and the registered class has one delegate.
@MainActor internal enum AppDelegateStorage {
    private static var type: NSObject.Type?
    private static var object: (any UIApplicationDelegate)?
    private static var launching = false
    private static var registrations = 0

    static func register<D: NSObject & UIApplicationDelegate>(_ delegateType: D.Type) {
        if launching { registrations += 1 }
        if type != delegateType {
            type = delegateType
            object = nil
        }
    }

    static func delegate() -> any UIApplicationDelegate {
        if let object { return object }
        guard let type else { preconditionFailure("No application delegate registered") }
        let created = type.init() as! any UIApplicationDelegate
        object = created
        return created
    }

    static func beginLaunch() {
        precondition(!launching, "App has already launched")
        launching = true
        registrations = 0
        type = nil
        object = nil
    }

    static func finishLaunch() -> any UIApplicationDelegate {
        precondition(registrations <= 1, "App may have only one UIApplicationDelegateAdaptor")
        return registrations == 0 ? DefaultAppDelegate() : delegate()
    }
}

private final class DefaultAppDelegate: NSObject, UIApplicationDelegate {}

@MainActor internal protocol LaunchScene {
    @MainActor func firstController() -> UIViewController?
}

@MainActor internal func sceneController<S: Scene>(_ scene: S) -> UIViewController? {
    if let primitive = scene as? any LaunchScene { return primitive.firstController() }
    guard S.Body.self != Never.self else { return nil }
    return sceneController(scene.body)
}

internal nonisolated struct SceneList<each Content: Scene>: Scene, LaunchScene {
    let content: [any Scene]

    init(_ scenes: repeat each Content) {
        var values: [any Scene] = []
        repeat values.append(each scenes)
        content = values
    }

    var body: Never { nashiUnimplemented("SceneList.body") }
    @MainActor func firstController() -> UIViewController? {
        guard let first = content.first else { return nil }
        return sceneController(first)
    }
}

extension WindowGroup: LaunchScene {
    @MainActor func firstController() -> UIViewController? {
        UIHostingController(rootView: makeContent())
    }
}

extension Group: LaunchScene where Content: Scene {
    @MainActor func firstController() -> UIViewController? { sceneController(content) }
}

@MainActor private final class AppLaunch<Application: App> {
    let app: Application

    init() { app = Application() }

    func makeWindow(in scene: UIWindowScene) -> UIWindow {
        guard let controller = sceneController(app.body) else {
            preconditionFailure("App has no supported window scene")
        }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = controller
        return window
    }
}

public extension App {
    @MainActor @preconcurrency static func main() {
        AppDelegateStorage.beginLaunch()
        let launch = AppLaunch<Self>()
        let delegate = AppDelegateStorage.finishLaunch()
        UIApplication.launchSceneApplication(delegate: delegate) { scene in
            launch.makeWindow(in: scene)
        }
    }
}
