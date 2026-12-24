// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/EnvironmentActions.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public enum ScenePhase: Comparable, Hashable, Sendable {
    case background
    case inactive
    case active

    public static func < (lhs: ScenePhase, rhs: ScenePhase) -> Bool { nashiUnimplemented("ScenePhase.<") }
}

@MainActor @preconcurrency public struct DismissAction: Sendable {
    @MainActor @preconcurrency public func callAsFunction() { nashiUnimplemented("DismissAction.callAsFunction()") }
}

@MainActor @preconcurrency public struct OpenURLAction: Sendable {
    public struct Result: Sendable {
        public static let handled: OpenURLAction.Result = { () -> OpenURLAction.Result in nashiUnimplemented("OpenURLAction.Result.handled") }()
        public static let discarded: OpenURLAction.Result = { () -> OpenURLAction.Result in nashiUnimplemented("OpenURLAction.Result.discarded") }()
        public static let systemAction: OpenURLAction.Result = { () -> OpenURLAction.Result in nashiUnimplemented("OpenURLAction.Result.systemAction") }()
        public static func systemAction(_ url: URL) -> OpenURLAction.Result { nashiUnimplemented("OpenURLAction.Result.systemAction(_:)") }
    }

    @MainActor @preconcurrency public init(handler: @escaping (URL) -> OpenURLAction.Result) { nashiUnimplemented("OpenURLAction.init(handler:)") }
    @MainActor @preconcurrency public func callAsFunction(_ url: URL) { nashiUnimplemented("OpenURLAction.callAsFunction(_:)") }
    @MainActor @preconcurrency public func callAsFunction(_ url: URL, completion: @escaping (Bool) -> Void) { nashiUnimplemented("OpenURLAction.callAsFunction(_:completion:)") }
}

extension EnvironmentValues {
    public var scenePhase: ScenePhase {
        get { nashiUnimplemented("EnvironmentValues.scenePhase") }
        set { nashiUnimplemented("EnvironmentValues.scenePhase") }
    }
    @MainActor @preconcurrency public var openURL: OpenURLAction {
        get { nashiUnimplemented("EnvironmentValues.openURL") }
        set { nashiUnimplemented("EnvironmentValues.openURL") }
    }
    public var dismiss: DismissAction { nashiUnimplemented("EnvironmentValues.dismiss") }
    public var accessibilityReduceMotion: Bool { nashiUnimplemented("EnvironmentValues.accessibilityReduceMotion") }
}

public extension View {
    nonisolated func preferredColorScheme(_ colorScheme: ColorScheme?) -> some View {
        nashiUnimplemented("View.preferredColorScheme(_:)", returning: EmptyView.self)
    }
    nonisolated func fullScreenCover<Content>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View where Content : View {
        nashiUnimplemented("View.fullScreenCover(isPresented:onDismiss:content:)", returning: EmptyView.self)
    }
}
