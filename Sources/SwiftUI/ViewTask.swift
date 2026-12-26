// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public extension View {
    nonisolated func task(name: String? = nil, priority: TaskPriority = .userInitiated, file: String = #fileID, line: Int = #line, @_inheritActorContext _ action: sending @escaping @isolated(any) () async -> Void) -> some View {
        nashiUnimplemented("View.task(name:priority:file:line:_:)", returning: EmptyView.self)
    }

    nonisolated func task<T>(id: T, name: String? = nil, priority: TaskPriority = .userInitiated, file: String = #fileID, line: Int = #line, @_inheritActorContext _ action: sending @escaping @isolated(any) () async -> Void) -> some View where T : Equatable {
        nashiUnimplemented("View.task(id:name:priority:file:line:_:)", returning: EmptyView.self)
    }
}
