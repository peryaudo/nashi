// SPDX-License-Identifier: Apache-2.0

/// Receives the report of an unimplemented API just before the process traps.
///
/// The host installs a handler to forward the API name and call site to the
/// controlling `nashi` command. Without a handler the report is still
/// printed by the crash itself.
public enum NashiUnimplementedTrap {
    public typealias Handler = @Sendable (_ api: String, _ file: String, _ line: UInt) -> Void

    nonisolated(unsafe) private static var handler: Handler?

    /// Replaces the report handler. Call once during process start-up, before any other thread runs.
    public static func setHandler(_ newHandler: @escaping Handler) {
        handler = newHandler
    }

    /// The one-line report format shared by the default handler and the host.
    public static func message(api: String, file: String, line: UInt) -> String {
        "nashi: unimplemented API reached: \(api) (called from \(file):\(line))"
    }

    static func report(api: String, file: String, line: UInt) {
        handler?(api, file, line)
    }
}

/// Marks the body of a declared but unimplemented API.
///
/// Reports the name of the enclosing API and the caller's source location,
/// then crashes immediately. It never returns, so it fits any return type.
public func nashiUnimplemented(
    _ api: String = #function,
    file: String = #fileID,
    line: UInt = #line
) -> Never {
    NashiUnimplementedTrap.report(api: api, file: file, line: line)
    fatalError(NashiUnimplementedTrap.message(api: api, file: file, line: line))
}
