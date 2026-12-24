// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
internal import NashiRuntime

@_silgen_name("_NashiLaunchSceneApplication")
@MainActor
private func nashiLaunchSceneApplication(delegate: any UIApplicationDelegate, window: @escaping @MainActor (UIWindowScene) -> UIWindow) -> Never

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
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)?
}

@MainActor internal struct SceneEvaluation {
    let engine: ViewEngine
    let environment: EnvironmentValues

    func content<S: Scene>(of scene: S, parent: ViewNode) -> (any View)? {
        let node = parent.child(ObjectIdentifier(S.self))
        node.resetVisits()
        defer {
            node.finishVisits()
            node.finishEvaluation()
        }
        let initial = node.inputRevision < 0
        node.inputRevision = engine.nextRevision()
        if let primitive = scene as? any LaunchScene {
            node.dirty = false
            return EvaluationContext.evaluate(on: node) {
                primitive.firstContent(in: self, node: node)
            }
        }
        guard S.Body.self != Never.self else { return nil }
        let mounted = engine.prepare(scene, node: node, environment: environment, inputChanged: !initial)
        node.dirty = false
        return EvaluationContext.evaluate(on: node) {
            content(of: engine.updated(mounted, initial: initial).body, parent: node)
        }
    }
}

@MainActor private extension ViewNode {
    var sceneTreeDirty: Bool { dirty || children.values.contains { $0.sceneTreeDirty } }
}

internal nonisolated struct SceneList<each Content: Scene>: Scene, LaunchScene {
    let content: [any Scene]

    init(_ scenes: repeat each Content) {
        var values: [any Scene] = []
        repeat values.append(each scenes)
        content = values
    }

    var body: Never { nashiUnimplemented("SceneList.body") }
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        guard let first = content.first else { return nil }
        return evaluation.content(of: first, parent: node)
    }
}

extension WindowGroup: LaunchScene {
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        makeContent()
    }
}

extension Group: LaunchScene where Content: Scene {
    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        evaluation.content(of: content, parent: node)
    }
}

/// A scene modifier of another module that changes the environment of the scene's windows.
@_spi(NashiImplementation) public struct RootViewScene<Content: Scene>: Scene, LaunchScene {
    private let content: Content
    private let transform: @MainActor (any View) -> any View

    public init(_ content: Content, transform: @escaping @MainActor (any View) -> any View) {
        self.content = content
        self.transform = transform
    }

    public var body: Never { nashiUnimplemented("RootViewScene.body") }

    @MainActor func firstContent(in evaluation: SceneEvaluation, node: ViewNode) -> (any View)? {
        evaluation.content(of: content, parent: node).map(transform)
    }
}

@MainActor private final class AppLaunch<Application: App> {
    let app: Application
    private let engine: ViewEngine
    private let node: ViewNode
    private var installed = false

    init() {
        let engine = ViewEngine()
        self.engine = engine
        node = ViewNode(engine: engine)
        // Ahead of the app's own observers, which hear of a phase the app has already read.
        engine.environmentActions.followScene(engine: engine, scenes: node)
        app = Application()
    }

    private func evaluateContent() -> any View {
        let initial = !installed
        let environment = engine.rootEnvironment(mounted: true)
        let evaluation = SceneEvaluation(engine: engine, environment: environment)
        node.resetVisits()
        let mounted = engine.prepare(app, node: node, environment: environment, inputChanged: false)
        installed = true
        node.dirty = false
        let content = EvaluationContext.atRoot {
            EvaluationContext.evaluate(on: node) {
                evaluation.content(of: engine.updated(mounted, initial: initial).body, parent: node)
            }
        }
        node.finishVisits()
        node.finishEvaluation()
        guard let content else { preconditionFailure("App has no supported window scene") }
        return content
    }

    private func makeController<Content: View>(_ content: Content) -> UIViewController {
        let controller = UIHostingController(rootView: content, engine: engine)
        engine.refreshRoot = { [weak self, weak controller] in
            guard let self, let controller, self.node.sceneTreeDirty else { return }
            guard let content = self.evaluateContent() as? Content else {
                preconditionFailure("App changed the window content type")
            }
            controller.rootView = content
        }
        return controller
    }

    func makeWindow(in scene: UIWindowScene) -> UIWindow {
        let controller = makeController(evaluateContent())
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
        nashiLaunchSceneApplication(delegate: delegate) { scene in
            launch.makeWindow(in: scene)
        }
    }
}
