// SPDX-License-Identifier: Apache-2.0
// The store layer under SwiftData and Core Data (ADR-0350).

import Foundation
#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif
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
    public init(path: String, writable: Bool = true) throws {
        // SQLite would end the name at a NUL, and takes an empty name for a temporary database.
        guard !path.isEmpty, !path.utf8.contains(0) else {
            throw StoreError(code: SQLITE_CANTOPEN, message: "a database path is not empty and holds no NUL")
        }
        let flags = writable ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE : SQLITE_OPEN_READONLY
        let code = sqlite3_open_v2(Self.resolveParent(of: path), &handle, flags | SQLITE_OPEN_NOFOLLOW, nil)
        if code != SQLITE_OK {
            let error = failure(code)
            sqlite3_close_v2(handle)
            handle = nil
            throw error
        }
    }

    // SQLite checks every path component for symlinks. Resolve the directory before
    // opening so the no-follow check still applies to the store file itself.
    private static func resolveParent(of path: String) -> String {
        guard let slash = path.lastIndex(of: "/"),
              let parent = realpath(String(path[...slash]), nil) else { return path }
        defer { free(parent) }
        let directory = String(cString: parent)
        let name = path[path.index(after: slash)...]
        return directory == "/" ? directory + name : directory + "/" + name
    }

    /// Closes the connection. A closed connection is closed again without effect.
    public func close() throws {
        guard handle != nil else { return }
        let code = sqlite3_close(handle)
        guard code == SQLITE_OK else { throw failure(code) }
        handle = nil
    }

    deinit {
        sqlite3_close_v2(handle)
    }

    func execute(_ sql: String, _ values: [Data?] = []) throws {
        try query(sql, values) { _ in }
    }

    func query(_ sql: String, _ values: [Data?] = [], row: ([Data?]) throws -> Void) throws {
        var statement: OpaquePointer?
        let prepared = sqlite3_prepare_v2(handle, sql, -1, &statement, nil)
        guard prepared == SQLITE_OK, let statement else { throw failure(prepared) }
        defer { sqlite3_finalize(statement) }
        guard sqlite3_bind_parameter_count(statement) == values.count else { throw failure(SQLITE_RANGE) }
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        for (offset, value) in values.enumerated() {
            let index = Int32(offset + 1)
            let code: Int32
            if let value {
                code = value.isEmpty ? sqlite3_bind_zeroblob(statement, index, 0) : value.withUnsafeBytes {
                    sqlite3_bind_blob64(statement, index, $0.baseAddress, UInt64($0.count), transient)
                }
            } else {
                code = sqlite3_bind_null(statement, index)
            }
            guard code == SQLITE_OK else { throw failure(code) }
        }
        while true {
            let result = sqlite3_step(statement)
            if result == SQLITE_DONE { return }
            guard result == SQLITE_ROW else { throw failure(result) }
            try row((0..<sqlite3_column_count(statement)).map { index in
                if sqlite3_column_type(statement, index) == SQLITE_NULL { return nil }
                guard let bytes = sqlite3_column_blob(statement, index) else { return Data() }
                return Data(bytes: bytes, count: Int(sqlite3_column_bytes(statement, index)))
            })
        }
    }

    func scalar(_ sql: String) throws -> String {
        var result: String?
        try query(sql) { columns in
            guard result == nil, columns.count == 1, let data = columns[0],
                  let value = String(data: data, encoding: .utf8) else { throw failure(SQLITE_CORRUPT) }
            result = value
        }
        guard let result else { throw failure(SQLITE_CORRUPT) }
        return result
    }

    func transaction<T>(write: Bool, _ body: () throws -> T) throws -> T {
        try execute(write ? "BEGIN IMMEDIATE" : "BEGIN")
        do {
            let result = try body()
            try execute("COMMIT")
            return result
        } catch {
            try rollback()
            throw error
        }
    }

    func rollback() throws {
        if sqlite3_get_autocommit(handle) == 0 { try execute("ROLLBACK") }
    }

    private func failure(_ code: Int32) -> StoreError {
        StoreError(code: code, message: String(cString: sqlite3_errmsg(handle)))
    }
}
