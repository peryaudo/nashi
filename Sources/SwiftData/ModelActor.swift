// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
import Dispatch
internal import NashiRuntime

public protocol ModelActor: Actor {
    nonisolated var modelContainer: ModelContainer { get }
    nonisolated var modelExecutor: any ModelExecutor { get }
}

extension ModelActor {
    public var modelContext: ModelContext {
        modelExecutor.modelContext
    }

    public nonisolated var unownedExecutor: UnownedSerialExecutor {
        (modelExecutor as! any SerialModelExecutor).asUnownedSerialExecutor()
    }

    public subscript<T>(id: PersistentIdentifier, as `as`: T.Type) -> T? where T: PersistentModel {
        modelContext.lookup(id) as? T
    }
}

public protocol ModelExecutor: Executor {
    var modelContext: ModelContext { get }
}

public protocol SerialModelExecutor: ModelExecutor, SerialExecutor {}

public class DefaultSerialModelExecutor: SerialModelExecutor, @unchecked Sendable {
    private let queue = DispatchQueue(label: "SwiftData.ModelExecutor")
    public init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    public let modelContext: ModelContext

    public func enqueue(_ job: consuming ExecutorJob) {
        let job = UnownedJob(job)
        queue.async { job.runSynchronously(on: self.asUnownedSerialExecutor()) }
    }

    public func asUnownedSerialExecutor() -> UnownedSerialExecutor {
        UnownedSerialExecutor(ordinary: self)
    }
}
