// SPDX-License-Identifier: Apache-2.0
// docs/spec/SwiftUI/ViewTask.md.

import Foundation
import Synchronization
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

// Carried by the tasks of one appearance, so that a change of state made by them is told from any other.
internal final class TaskWriter: Sendable {
    @TaskLocal static var current: TaskWriter?
    private let mark = Mutex((wrote: false, count: 0))
    func noteWrite() -> Int {
        mark.withLock {
            $0 = (true, $0.count &+ 1)
            return $0.count
        }
    }
    // Called once the write has invalidated its readers: the mark lasts no longer than their pass.
    func expire(_ write: Int) {
        RunLoop.main.perform(inModes: [.common]) {
            RunLoop.main.perform(inModes: [.common]) {
                self.mark.withLock { if $0.count == write { $0.wrote = false } }
            }
        }
    }
    func takeWrite() -> Bool {
        mark.withLock {
            defer { $0.wrote = false }
            return $0.wrote
        }
    }
}

@MainActor private protocol AppearanceTask { func end() }

extension ViewNode {
    // Cancels the tasks of this view, of what is in it and of what it presents.
    func endTasks() {
        (updateValue as? any AppearanceTask)?.end()
        for child in children.values { child.endTasks() }
        sheet?.engine.root.endTasks()
    }
}

// The tasks of one appearance. Releasing the view's node without a removal cancels them too.
@MainActor private final class TaskRun<ID>: AppearanceTask {
    var id: ID
    private var latest: (action: TaskAction, priority: TaskPriority)
    private var task: Task<Void, Never>?
    private var restarting = false
    private var restarts = 0
    private var fallback: Timer?
    private var burst = 0
    private var frame: Timer?
    let writer = TaskWriter()
    private var ended = false
    init(id: ID, action: TaskAction, priority: TaskPriority) {
        self.id = id
        latest = (action, priority)
    }
    func start() {
        guard !ended else { return }
        nonisolated(unsafe) let operation = latest.action.run
        task = TaskWriter.$current.withValue(writer) { Task(priority: latest.priority, operation: operation) }
    }
    // Of changes of `id` that the action writes within a frame of one another, two start an action.
    func changed(_ action: TaskAction, priority: TaskPriority, byAction: Bool) {
        guard byAction else { return restart(action, priority: priority) }
        burst += 1
        frame?.invalidate()
        frame = afterFrame { $0.burst = 0 }
        if burst <= 2 { restart(action, priority: priority) }
    }
    // The new task starts once the cancelled one has ended, or a frame later if that one goes on.
    private func restart(_ action: TaskAction, priority: TaskPriority) {
        latest = (action, priority)
        guard !restarting, let old = task else { return }
        old.cancel()
        restarting = true
        restarts += 1
        let restart = restarts
        fallback = afterFrame { $0.resume(restart) }
        Task(priority: priority) { [weak self] in
            await old.value
            self?.resume(restart)
        }
    }
    private func resume(_ restart: Int) {
        guard restarting, restart == restarts else { return }
        restarting = false
        fallback?.invalidate()
        start()
    }
    private func afterFrame(_ action: @escaping @MainActor (TaskRun) -> Void) -> Timer {
        let timer = Timer(timeInterval: 1.0 / 60, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                if let self { action(self) }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        return timer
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
            let byAction = run.writer.takeWrite()
            let changed = run.id != id
            run.id = id
            if changed { engine.enqueueUpdate { MainActor.assumeIsolated { run.changed(action, priority: priority, byAction: byAction) } } }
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
