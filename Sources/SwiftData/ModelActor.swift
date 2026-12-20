// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public protocol ModelActor: Actor {
    nonisolated var modelContainer: ModelContainer { get }
    nonisolated var modelExecutor: any ModelExecutor { get }
}

extension ModelActor {
    public var modelContext: ModelContext {
        nashiUnimplemented("ModelActor.modelContext")
    }

    public nonisolated var unownedExecutor: UnownedSerialExecutor {
        nashiUnimplemented("ModelActor.unownedExecutor")
    }

    public subscript<T>(id: PersistentIdentifier, as `as`: T.Type) -> T? where T: PersistentModel {
        nashiUnimplemented("ModelActor.subscript(_:as:)")
    }
}

public protocol ModelExecutor: Executor {
    var modelContext: ModelContext { get }
}

public protocol SerialModelExecutor: ModelExecutor, SerialExecutor {}

public class DefaultSerialModelExecutor: SerialModelExecutor, @unchecked Sendable {
    public init(modelContext: ModelContext) {
        nashiUnimplemented("DefaultSerialModelExecutor.init(modelContext:)")
    }

    public var modelContext: ModelContext {
        nashiUnimplemented("DefaultSerialModelExecutor.modelContext")
    }

    public func enqueue(_ job: consuming ExecutorJob) {
        nashiUnimplemented("DefaultSerialModelExecutor.enqueue(_:)")
    }

    public func asUnownedSerialExecutor() -> UnownedSerialExecutor {
        nashiUnimplemented("DefaultSerialModelExecutor.asUnownedSerialExecutor()")
    }
}
