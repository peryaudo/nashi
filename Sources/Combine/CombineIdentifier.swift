// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// An identifier of a publisher stream.
public struct CombineIdentifier: Hashable, CustomStringConvertible {
    public init() {
        nashiUnimplemented("CombineIdentifier.init()")
    }

    public init(_ obj: AnyObject) {
        nashiUnimplemented("CombineIdentifier.init(_:)")
    }

    public var description: String {
        nashiUnimplemented("CombineIdentifier.description")
    }

    public static func == (lhs: CombineIdentifier, rhs: CombineIdentifier) -> Bool {
        nashiUnimplemented("CombineIdentifier.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CombineIdentifier.hash(into:)")
    }
}
