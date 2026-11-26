// SPDX-License-Identifier: Apache-2.0

import Synchronization

/// An identifier of a publisher stream.
public struct CombineIdentifier: Hashable, CustomStringConvertible {
    private static let counter = Atomic<UInt64>(0)

    private let rawValue: UInt64

    /// The value of an identifier `init()` would make next, unique for the life of the process.
    static func nextRawValue() -> UInt64 {
        counter.wrappingAdd(1, ordering: .relaxed).newValue
    }

    init(rawValue: UInt64) {
        self.rawValue = rawValue
    }

    public init() {
        rawValue = CombineIdentifier.nextRawValue()
    }

    public init(_ obj: AnyObject) {
        rawValue = UInt64(UInt(bitPattern: ObjectIdentifier(obj)))
    }

    public var description: String {
        "0x" + String(rawValue, radix: 16)
    }

    public static func == (lhs: CombineIdentifier, rhs: CombineIdentifier) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}
