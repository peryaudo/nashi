// SPDX-License-Identifier: Apache-2.0
// The store layer under SwiftData and Core Data (ADR-0350).

@_implementationOnly import SQLite3

/// A failure of SQLite: its result code and its error text.
public struct StoreError: Error, CustomStringConvertible, Sendable {
    public let code: Int32
    public let message: String

    public var description: String { "SQLite error \(code): \(message)" }
}

/// One connection to a database file.
public final class StoreDatabase {
    private var handle: OpaquePointer?

    /// Opens the database at `path`, making an empty file when there is none. SQLite reads the
    /// file later, so a file that is no database is not refused here.
    public init(path: String) throws {
        // SQLite would end the name at a NUL, and takes an empty name for a temporary database.
        guard !path.isEmpty, !path.utf8.contains(0) else {
            throw StoreError(code: SQLITE_CANTOPEN, message: "a database path is not empty and holds no NUL")
        }
        let code = sqlite3_open_v2(path, &handle, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
        if code != SQLITE_OK {
            // `deinit` closes the handle SQLite gives even when it fails to open.
            throw failure(code)
        }
    }

    /// Closes the connection. A closed connection is closed again without effect.
    public func close() throws {
        let code = sqlite3_close(handle)
        guard code == SQLITE_OK else { throw failure(code) }
        handle = nil
    }

    deinit {
        sqlite3_close_v2(handle)
    }

    private func failure(_ code: Int32) -> StoreError {
        StoreError(code: code, message: String(cString: sqlite3_errmsg(handle)))
    }
}
