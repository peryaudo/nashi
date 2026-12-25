// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/SwiftData/ContainersAndQueries.md.
import Foundation
import SwiftUI
internal import NashiRuntime

extension View {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some View {
        environment(\.modelContext, container.mainContext)
    }

    @MainActor @preconcurrency public func modelContext(_ modelContext: ModelContext) -> some View {
        environment(\.modelContext, modelContext)
    }

    @MainActor @preconcurrency public func modelContainer(
        for modelType: any PersistentModel.Type, inMemory: Bool = false, isAutosaveEnabled: Bool = true,
        isUndoEnabled: Bool = false, onSetup: @escaping (Result<ModelContainer, any Error>) -> Void = { _ in }
    ) -> some View {
        modelContainer(for: [modelType], inMemory: inMemory, isAutosaveEnabled: isAutosaveEnabled,
                       isUndoEnabled: isUndoEnabled, onSetup: onSetup)
    }

    @MainActor @preconcurrency public func modelContainer(
        for modelTypes: [any PersistentModel.Type], inMemory: Bool = false, isAutosaveEnabled: Bool = true,
        isUndoEnabled: Bool = false, onSetup: @escaping (Result<ModelContainer, any Error>) -> Void = { _ in }
    ) -> some View {
        if isUndoEnabled { nashiUnimplemented("View.modelContainer(for:inMemory:isAutosaveEnabled:isUndoEnabled:onSetup:)") }
        return ContainerView(content: self, request: ContainerRequest(
            types: modelTypes, inMemory: inMemory, autosave: isAutosaveEnabled, onSetup: onSetup))
    }
}

extension Scene {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some Scene {
        RootViewScene(self) { modelView($0, context: container.mainContext) }
    }

    @MainActor @preconcurrency public func modelContext(_ modelContext: ModelContext) -> some Scene {
        RootViewScene(self) { modelView($0, context: modelContext) }
    }

    @MainActor @preconcurrency public func modelContainer(
        for modelType: any PersistentModel.Type, inMemory: Bool = false, isAutosaveEnabled: Bool = true,
        isUndoEnabled: Bool = false, onSetup: @escaping (Result<ModelContainer, any Error>) -> Void = { _ in }
    ) -> some Scene {
        modelContainer(for: [modelType], inMemory: inMemory, isAutosaveEnabled: isAutosaveEnabled,
                       isUndoEnabled: isUndoEnabled, onSetup: onSetup)
    }

    @MainActor @preconcurrency public func modelContainer(
        for modelTypes: [any PersistentModel.Type], inMemory: Bool = false, isAutosaveEnabled: Bool = true,
        isUndoEnabled: Bool = false, onSetup: @escaping (Result<ModelContainer, any Error>) -> Void = { _ in }
    ) -> some Scene {
        if isUndoEnabled { nashiUnimplemented("Scene.modelContainer(for:inMemory:isAutosaveEnabled:isUndoEnabled:onSetup:)") }
        return ContainerScene(content: self, request: ContainerRequest(
            types: modelTypes, inMemory: inMemory, autosave: isAutosaveEnabled, onSetup: onSetup))
    }
}

private struct ContainerRequest {
    let types: [any PersistentModel.Type]
    let inMemory: Bool
    let autosave: Bool
    let onSetup: (Result<ModelContainer, any Error>) -> Void
}

/// Makes the container of one view or scene once; later values of the request are ignored.
@MainActor private final class ContainerSource {
    private var made = false
    private var context: ModelContext?

    func context(for request: ContainerRequest) -> ModelContext? {
        if made { return context }
        made = true
        let result = Result<ModelContainer, any Error> {
            try ModelContainer(for: Schema(request.types),
                               configurations: [ModelConfiguration(isStoredInMemoryOnly: request.inMemory)])
        }
        if case .success(let container) = result {
            container.mainContext.autosaveEnabled = request.autosave
            context = container.mainContext
        }
        // The report follows the content's appearance (ContainersAndQueries/container_types_setup_order).
        Task { request.onSetup(result) }
        return context
    }
}

/// Gives the windows of its content scene another environment.
private struct RootViewScene<Content: Scene>: Scene, ViewTransformingScene {
    let content: Content
    let change: @MainActor (any View) -> any View

    init(_ content: Content, change: @escaping @MainActor (any View) -> any View) {
        self.content = content
        self.change = change
    }

    var body: Never { nashiUnimplemented("RootViewScene.body") }
    var transformedScene: Any { content }
    func transform(view: Any) -> Any { change(view as! any View) }
}

@MainActor private func modelView(_ view: any View, context: ModelContext) -> any View {
    func apply(_ view: some View) -> any View { view.environment(\.modelContext, context) }
    return apply(view)
}

private struct ContainerView<Content: View>: View {
    let content: Content
    let request: ContainerRequest
    @State private var source = ContainerSource()

    var body: some View {
        let context = source.context(for: request)
        return content.transformEnvironment(\.modelContext) { if let context { $0 = context } }
    }
}

private struct ContainerScene<Content: Scene>: Scene {
    let content: Content
    let request: ContainerRequest
    @State private var source = ContainerSource()

    var body: some Scene {
        let context = source.context(for: request)
        return RootViewScene(content) { view in
            context.map { modelView(view, context: $0) } ?? view
        }
    }
}
