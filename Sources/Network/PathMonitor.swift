// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/Network/PathMonitor.md

public import Dispatch
internal import NashiRuntime

public final class NWPathMonitor: Sendable {
    public init() {
        nashiUnimplemented("NWPathMonitor.init")
    }

    public final var currentPath: NWPath {
        get { nashiUnimplemented("NWPathMonitor.currentPath") }
        set { nashiUnimplemented("NWPathMonitor.currentPath") }
    }

    @preconcurrency
    public final var pathUpdateHandler: (@Sendable (NWPath) -> Void)? {
        get { nashiUnimplemented("NWPathMonitor.pathUpdateHandler") }
        set { nashiUnimplemented("NWPathMonitor.pathUpdateHandler") }
    }

    public final func start(queue: DispatchQueue) {
        nashiUnimplemented("NWPathMonitor.start(queue:)")
    }

    public final func cancel() {
        nashiUnimplemented("NWPathMonitor.cancel")
    }
}

public struct NWPath: Sendable {
    public enum Status: Equatable, Hashable, Sendable {
        case satisfied
        case unsatisfied
        case requiresConnection
    }

    public var status: Status {
        nashiUnimplemented("NWPath.status")
    }
}

extension NWPath: Equatable {
    public static func == (lhs: NWPath, rhs: NWPath) -> Bool {
        nashiUnimplemented("NWPath.==")
    }
}

extension NWPath: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("NWPath.debugDescription")
    }
}

extension NWPathMonitor: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("NWPathMonitor.debugDescription")
    }
}
