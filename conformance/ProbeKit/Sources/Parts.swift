// SPDX-License-Identifier: Apache-2.0

// ProbeKit's sources are sets (README.md, "Source sets"), and a build may leave out a set whose
// classes its Foundation does not have. The core names nothing of such a set: each one adds a
// conformance to a type declared here, and the core asks at run time whether it is there.

/// What a set adds to the conversion of a recorded value (`JSONValue.converting`).
protocol ValueConversion {
    /// The JSON of a value of a type the set takes, or nil for any other value. `depth`
    /// containers lie around the value, which is at `path` of what was recorded.
    static func converting(_ value: Any, path: String, depth: Int) throws -> JSONValue?
}

/// The set of Foundation objects (`JSONObjects.swift`): `NSNull`, `NSNumber`, `NSString`,
/// `NSArray`, `NSDictionary`.
enum FoundationObjects {
    /// The conversion, in a build that holds the set.
    static var conversion: (any ValueConversion.Type)? {
        (FoundationObjects.self as Any) as? any ValueConversion.Type
    }
}

/// The set of geometry values (`JSONGeometry.swift`): `CGFloat`, `CGPoint`, `CGSize`, `CGRect`.
enum GeometryValues {
    /// The conversion, in a build that holds the set.
    static var conversion: (any ValueConversion.Type)? {
        (GeometryValues.self as Any) as? any ValueConversion.Type
    }
}

/// What the run-loop set (`ProbeRunLoop.swift`, `VirtualClock.swift`) adds to the start of a probe.
protocol MainRunLoopStart {
    /// Puts `body` on the main run loop and turns the loop, without waiting, until it has run.
    /// False when it has not after `passLimit` passes.
    @MainActor static func start(passLimit: Int, _ body: @escaping @MainActor () -> Void) -> Bool
}

enum RunLoopSet {
    static var start: (any MainRunLoopStart.Type)? {
        (RunLoopSet.self as Any) as? any MainRunLoopStart.Type
    }
}

/// How a host starts each probe.
public enum ProbeStart {
    /// Whether this build holds the run-loop set, so that `run` starts from the main run loop.
    public static var isFromMainRunLoop: Bool { RunLoopSet.start != nil }

    /// Calls `body` on the main thread. In a build with the run-loop set it is started from the
    /// main run loop, not from a block of the main queue, so that a probe that drives the run
    /// loop also gets what it put on the main queue, as in the oracle's host; the loop is turned
    /// without waiting until `body` has run, and the result is false when it has not after
    /// `passLimit` passes. A build without the set has no run loop to start from and calls
    /// `body` directly.
    @MainActor
    public static func run(passLimit: Int, _ body: @escaping @MainActor () -> Void) -> Bool {
        guard let set = RunLoopSet.start else {
            body()
            return true
        }
        return set.start(passLimit: passLimit, body)
    }
}
