// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/EnvironmentActions.md.

import Foundation
import UIKit
internal import NashiRuntime

public enum ScenePhase: Comparable, Hashable, Sendable {
    case background
    case inactive
    case active
}

// What one presentation or screen does when its action is called. The environment holds
// the object, so a reader sees no new value while the presentation stays the same one.
@MainActor internal final class DismissTarget: Equatable {
    var perform: @MainActor () -> Void = {}
    // The same presentation, closed as a whole: what the root screen of a stack in it calls.
    var whole: DismissTarget?
    nonisolated static func == (lhs: DismissTarget, rhs: DismissTarget) -> Bool { lhs === rhs }
}

private enum DismissKey: EnvironmentKey {
    static let defaultValue: DismissTarget? = nil
}

private enum ScenePhaseKey: EnvironmentKey {
    static let defaultValue = ScenePhase.background
}

// The setting is off: the target has no way to switch Reduce Motion on.
private enum ReduceMotionKey: EnvironmentKey {
    static let defaultValue = false
}

private enum OpenURLKey: EnvironmentKey {
    static let defaultValue: OpenURLAction? = nil
}

@MainActor @preconcurrency public struct DismissAction: Sendable {
    fileprivate let target: DismissTarget?

    @MainActor @preconcurrency public func callAsFunction() { target?.perform() }
}

@MainActor @preconcurrency public struct OpenURLAction: Sendable {
    public struct Result: Sendable {
        fileprivate enum Kind: Sendable { case handled, discarded, system(URL?) }
        fileprivate let kind: Kind
        public static let handled = Result(kind: .handled)
        public static let discarded = Result(kind: .discarded)
        public static let systemAction = Result(kind: .system(nil))
        public static func systemAction(_ url: URL) -> OpenURLAction.Result { Result(kind: .system(url)) }
    }

    private let handler: (@MainActor (URL) -> OpenURLAction.Result)?
    // Only an action that came through the environment reaches the system.
    fileprivate var reachesSystem: Bool

    @MainActor @preconcurrency public init(handler: @escaping (URL) -> OpenURLAction.Result) {
        // The action is a main actor's value, and only its calls run the closure.
        nonisolated(unsafe) let handler = handler
        self.handler = { handler($0) }
        reachesSystem = false
    }

    fileprivate nonisolated init() {
        handler = nil
        reachesSystem = true
    }

    @MainActor @preconcurrency public func callAsFunction(_ url: URL) { open(url, completion: nil) }

    @MainActor @preconcurrency public func callAsFunction(_ url: URL, completion: @escaping (Bool) -> Void) {
        open(url, completion: completion)
    }

    private func open(_ url: URL, completion: ((Bool) -> Void)?) {
        var destination = url
        if let handler {
            switch handler(url).kind {
            case .handled: completion?(true); return
            case .discarded: completion?(false); return
            case .system(let other): destination = other ?? url
            }
        }
        guard reachesSystem else { return }
        nonisolated(unsafe) let completion = completion
        UIApplication.shared.open(destination, options: [:]) { accepted in completion?(accepted) }
    }
}

extension EnvironmentValues {
    public var scenePhase: ScenePhase {
        get { self[ScenePhaseKey.self] }
        set { self[ScenePhaseKey.self] = newValue }
    }
    @MainActor @preconcurrency public var openURL: OpenURLAction {
        get { self[OpenURLKey.self] ?? OpenURLAction() }
        set {
            var action = newValue
            action.reachesSystem = true
            self[OpenURLKey.self] = action
        }
    }
    public var dismiss: DismissAction { DismissAction(target: self[DismissKey.self]) }
    public var accessibilityReduceMotion: Bool { self[ReduceMotionKey.self] }
}

private enum PreferredColorSchemeKey: PreferenceKey {
    static var defaultValue: ColorScheme? { nil }
    static func reduce(value: inout ColorScheme?, nextValue: () -> ColorScheme?) { value = value ?? nextValue() }
}

public extension View {
    nonisolated func preferredColorScheme(_ colorScheme: ColorScheme?) -> some View {
        PreferenceView<Self, PreferredColorSchemeKey>(content: self, value: colorScheme)
    }
    nonisolated func fullScreenCover<Content>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View where Content : View {
        SheetView(presenter: self, binding: isPresented, onDismiss: onDismiss, content: content, isCover: true)
    }
}

// The part of one view engine that serves these environment values.
@MainActor internal final class EnvironmentActionState {
    private lazy var hostDismissal = DismissTarget()
    private var preferredScheme: ColorScheme?
    // Set for the window of a SwiftUI app only: SwiftUI reports no phase for a scene it did not make.
    private var phase: ScenePhase?
    private var observers: [any NSObjectProtocol] = []

    func supply(_ environment: inout EnvironmentValues, engine: ViewEngine) {
        if let phase { environment.scenePhase = phase }
        if let preferredScheme { environment.colorScheme = preferredScheme }
        guard engine.inheritedEnvironment == nil else { return }
        hostDismissal.perform = { [weak engine] in engine?.controller?.leave() }
        environment[DismissKey.self] = hostDismissal
    }

    func apply(_ preferences: Preferences, to engine: ViewEngine) {
        let scheme = preferences[ObjectIdentifier(PreferredColorSchemeKey.self)].flatMap { $0.value as! ColorScheme? }
        guard scheme != preferredScheme, let controller = engine.controller else { return }
        preferredScheme = scheme
        controller.overrideUserInterfaceStyle = scheme.map { $0 == .dark ? .dark : .light } ?? .unspecified
        engine.changePending = true
        engine.invalidate()
    }

    // Content whose view left its window and is still out of one a turn later disappears, and
    // appears again with its next layout. A sheet's content is told by the sheet, after `onDismiss`.
    func moved(_ engine: ViewEngine) {
        guard engine.inheritedEnvironment == nil, engine.host?.window == nil else { return }
        RunLoop.main.perform { [weak engine] in
            MainActor.assumeIsolated {
                guard let engine, engine.host?.window == nil else { return }
                for action in engine.root.transferNavigationAppearance() { action() }
            }
        }
    }

    // `scenes` holds the app and its scenes, whose own readers of the phase are evaluated again.
    func followScene(engine: ViewEngine, scenes: ViewNode) {
        let changes: [(Notification.Name, ScenePhase)] = [
            (UIScene.willEnterForegroundNotification, .inactive),
            (UIScene.didActivateNotification, .active),
            (UIScene.willDeactivateNotification, .inactive),
            (UIScene.didEnterBackgroundNotification, .background),
        ]
        observers = changes.map { name, next in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { [weak self, weak engine, weak scenes] _ in
                MainActor.assumeIsolated {
                    guard let self, self.phase != next else { return }
                    self.phase = next
                    // With nothing that reads the phase, a change of it asks for no update.
                    let inApp = scenes?.invalidateScenePhaseReaders() == true
                    let inViews = engine?.root.invalidateScenePhaseReaders() == true
                    // The app reads the phase inside the transition, its views in the next update.
                    if inApp { engine?.refreshRoot?() }
                    if inApp || inViews { engine?.invalidate() }
                }
            }
        }
    }
}

private extension ViewNode {
    // Marks the readers of the phase, in this tree and in the sheets it presents.
    func invalidateScenePhaseReaders() -> Bool {
        var found = environments.values.contains { $0 is EnvironmentStorage<ScenePhase> }
        if found { dirty = true }
        for child in children.values where child.invalidateScenePhaseReaders() { found = true }
        if sheet?.engine.root.invalidateScenePhaseReaders() == true {
            sheet?.engine.invalidate()
            found = true
        }
        return found
    }
}

private extension UIViewController {
    // A view that SwiftUI did not present leaves as UIKit presented it, or not at all.
    func leave() {
        if let navigationController, let index = navigationController.viewControllers.firstIndex(of: self), index > 0 {
            navigationController.popToViewController(navigationController.viewControllers[index - 1], animated: true)
        } else if presentingViewController != nil {
            dismiss(animated: true)
        }
    }
}

extension ViewNode {
    // The dismissal of the presentation this node makes, one for all the times it presents.
    func presentationDismissal(write: @escaping @MainActor () -> Void, close: @escaping @MainActor () -> Void) -> DismissTarget {
        let target = updateValue as? DismissTarget ?? DismissTarget()
        updateValue = target
        let whole = target.whole ?? DismissTarget()
        target.whole = whole
        target.perform = write
        whole.perform = close
        return target
    }
}

extension EnvironmentValues {
    mutating func supplyDismissal(_ target: DismissTarget) { self[DismissKey.self] = target }
}

extension NavigationMount {
    // The root screen closes what the stack is in; a pushed screen leaves the stack.
    func supplyDismissal(_ environment: inout EnvironmentValues, screen index: Int) {
        guard index > 0 else {
            if let whole = environment[DismissKey.self]?.whole { environment[DismissKey.self] = whole }
            return
        }
        let target = dismissals[index] ?? DismissTarget()
        dismissals[index] = target
        target.perform = { [weak self] in
            // The path is as it was when the call returns.
            RunLoop.main.perform { MainActor.assumeIsolated { self?.pop(screen: index) } }
        }
        environment[DismissKey.self] = target
    }

    // Removes the screen at `index`, counted from the root, and those above it.
    private func pop(screen index: Int) {
        guard index <= path.count + pushed.count else { return }
        if index > path.count {
            pushed.removeLast(path.count + pushed.count - index + 1)
        } else {
            pushed.removeAll()
            path.removeLast(path.count - index + 1)
            presentedPathCount = path.count
            binding?.wrappedValue = path
        }
        node?.invalidate()
    }
}

extension SheetView {
    // The target lives on the node, so what it holds must not own the node or the engine.
    @MainActor func dismissal(engine: ViewEngine, node: ViewNode) -> DismissTarget {
        let binding = binding, onDismiss = onDismiss
        return node.presentationDismissal(write: { binding.wrappedValue = false }, close: { [weak engine, weak node] in
            guard let engine, let node, let mount = node.sheet, !mount.dismissing else { return }
            mount.close(engine: engine, node: node, binding: binding, onDismiss: onDismiss)
        })
    }
}

extension SheetMount {
    func missedPhase(_ environment: EnvironmentValues) -> Bool {
        engine.inheritedEnvironment?.scenePhase != environment.scenePhase
    }

    // Also run for a dismissal that starts from the presented controller, while the binding is still true.
    func close(engine presenter: ViewEngine, node: ViewNode, binding: Binding<Bool>, onDismiss: (() -> Void)?) {
        dismissing = true
        presenter.enqueueUpdate { [self] in
            let insets = controller.view.safeAreaInsets
            controller.dismiss(animated: false) { [self] in
                node.sheet = nil
                node.removal = nil
                binding.wrappedValue = false
                onDismiss?()
                if let host = engine.host {
                    engine.detachedSheetInsets = insets
                    let rect = CGRect(x: insets.left, y: insets.top,
                                      width: max(0, host.bounds.width - insets.left - insets.right),
                                      height: max(0, host.bounds.height - insets.top - insets.bottom))
                    engine.render(host.root, in: rect)
                }
                for action in engine.root.transferNavigationAppearance() { action() }
                if !fromPushedScreen { presenter.holdAccessibilityWrites() }
                presenter.invalidate()
            }
        }
        // The update runs in the next render, which a call from outside one has to ask for.
        presenter.invalidate()
    }
}
