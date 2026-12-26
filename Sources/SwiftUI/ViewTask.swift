// SPDX-License-Identifier: Apache-2.0
// docs/spec/SwiftUI/ViewTask.md.

import Foundation
internal import NashiRuntime

public extension View {
    nonisolated func task(priority: TaskPriority = .userInitiated, @_inheritActorContext _ action: sending @escaping @isolated(any) () async -> Void) -> some View {
        TaskView(content: self, id: 0, priority: priority, action: TaskAction(run: action))
    }

    nonisolated func task<T>(id: T, priority: TaskPriority = .userInitiated, @_inheritActorContext _ action: sending @escaping @isolated(any) () async -> Void) -> some View where T : Equatable {
        TaskView(content: self, id: id, priority: priority, action: TaskAction(run: action))
    }
}

// The action is handed over once and then started for each appearance and each new `id`.
internal nonisolated struct TaskAction: @unchecked Sendable {
    let run: @isolated(any) () async -> Void
}

// The tasks of one appearance. Releasing the view's node without a removal cancels them too.
@MainActor private final class TaskRun<ID> {
    var id: ID
    private var latest: (action: TaskAction, priority: TaskPriority)
    private var task: Task<Void, Never>?
    private var restarting = false
    private var ended = false
    init(id: ID, action: TaskAction, priority: TaskPriority) {
        self.id = id
        latest = (action, priority)
    }
    func start() {
        guard !ended else { return }
        nonisolated(unsafe) let operation = latest.action.run
        task = Task(priority: latest.priority, operation: operation)
    }
    // The new task begins on the next pass of the run loop, after the cancelled one has resumed.
    func restart(_ action: TaskAction, priority: TaskPriority) {
        latest = (action, priority)
        task?.cancel()
        guard !restarting else { return }
        restarting = true
        RunLoop.main.perform(inModes: [.common]) { [weak self] in
            MainActor.assumeIsolated {
                self?.restarting = false
                self?.start()
            }
        }
    }
    func end() {
        ended = true
        task?.cancel()
    }
    isolated deinit { task?.cancel() }
}

internal nonisolated struct TaskView<Content: View, ID: Equatable>: View, LayoutView {
    let content: Content
    let id: ID
    let priority: TaskPriority
    let action: TaskAction
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        guard engine.isRendering else { return result }
        node.isAppearanceNode = true
        let visible = result.count > 0 && (engine.navigationScreen?.isVisible ?? true)
        if !visible {
            if node.updateValue != nil, let removal = node.removal { engine.enqueueRemoval(removal) }
            node.updateValue = nil
            node.removal = nil
        } else if let run = node.updateValue as? TaskRun<ID> {
            let changed = run.id != id
            run.id = id
            if changed { engine.enqueueUpdate { MainActor.assumeIsolated { run.restart(action, priority: priority) } } }
        } else {
            let run = TaskRun(id: id, action: action, priority: priority)
            node.updateValue = run
            node.removal = { MainActor.assumeIsolated { run.end() } }
            engine.enqueueUpdate { MainActor.assumeIsolated { run.start() } }
        }
        return result
    }
}

extension TaskView: RowModifier {
    static var rowsType: any View.Type { Content.self }
    var rows: any View { content }
    func modifying(_ row: any View) -> any View {
        func apply<Row: View>(_ row: Row) -> any View { TaskView<Row, ID>(content: row, id: id, priority: priority, action: action) }
        return apply(row)
    }
}
