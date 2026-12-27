// SPDX-License-Identifier: Apache-2.0
import Foundation
#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif

public struct StoreProperty: Codable, Equatable {
    public let name: String
    public let type: String
    public let optional: Bool
    public let unique: Bool
    public let destination: String?
    public let inverse: String?
    public let deleteRule: String?
    var relationship: Bool { destination != nil }

    public init(name: String, type: String, optional: Bool, unique: Bool,
                destination: String? = nil, inverse: String? = nil, deleteRule: String? = nil) {
        self.name = name
        self.type = type
        self.optional = optional
        self.unique = unique
        self.destination = destination
        self.inverse = inverse
        self.deleteRule = deleteRule
    }
}

public struct StoreRow: Equatable {
    public let entity: String
    public let token: UUID
    public let order: UInt64
    public let deleted: Bool
    public var attributes: [String: Data]
    public var relationships: [String: [UUID]]

    public init(entity: String, token: UUID, order: UInt64, deleted: Bool,
                attributes: [String: Data], relationships: [String: [UUID]]) {
        self.entity = entity
        self.token = token
        self.order = order
        self.deleted = deleted
        self.attributes = attributes
        self.relationships = relationships
    }
}

public final class RowStore {
    private enum Invalid: Error { case file, schema, row, concurrentWrite }

    private let database: StoreDatabase
    private let entities: [String: [StoreProperty]]
    public let identifier: UUID
    private var version: String?
    private var rows: [UUID: StoreRow] = [:]
    private var order: UInt64 = 0
    private var pending: (rows: [UUID: StoreRow], order: UInt64)?

    public init(url: URL, writable: Bool, entities: [String: [StoreProperty]],
                defaults: [String: [String: Data]] = [:]) throws {
        guard url.isFileURL else { throw Invalid.file }
        guard entities.values.allSatisfy({ Set($0.map(\.name)).count == $0.count }) else {
            throw Invalid.schema
        }
        let manager = FileManager.default
        let file: [FileAttributeKey: Any]?
        do {
            file = try manager.attributesOfItem(atPath: url.path)
        } catch let error as NSError where error.domain == NSCocoaErrorDomain &&
            [CocoaError.fileNoSuchFile.rawValue, CocoaError.fileReadNoSuchFile.rawValue].contains(error.code) {
            file = nil
        }
        if let file {
            guard file[.type] as? FileAttributeType == .typeRegular ||
                  file[.type] as? String == FileAttributeType.typeRegular.rawValue else { throw Invalid.file }
        }
        let empty = file == nil || (file?[.size] as? NSNumber)?.uint64Value == 0
        if empty {
            guard writable else { throw Invalid.file }
            try manager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        } else {
            let input = open(url.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
            guard input >= 0 else { throw Invalid.file }
            defer { _ = close(input) }
            var buffer = [UInt8](repeating: 0, count: 100)
            let count = read(input, &buffer, buffer.count)
            guard count >= 0 else { throw Invalid.file }
            let header = Data(buffer.prefix(count))
            guard header.starts(with: Data("SQLite format 3\0".utf8)), header.count == 100 else {
                if header.starts(with: Data("{\"checksum\":".utf8)) {
                    let message = Data("Earlier Nashi store at \(url.path). Removing it starts a new store.\n".utf8)
                    _ = message.withUnsafeBytes { writeDiagnostic($0) }
                }
                throw Invalid.file
            }
        }
        let sorted = entities.mapValues { $0.sorted { $0.name < $1.name } }
        self.entities = sorted
        let db = try StoreDatabase(path: url.path, writable: writable)
        database = db
        identifier = try db.transaction(write: writable) {
            let format = try db.scalar("PRAGMA application_id")
            let id: UUID
            if empty && format == "0" {
                id = UUID()
                try db.execute("PRAGMA application_id = 1314080841")
                try db.execute("PRAGMA user_version = 1")
                try db.execute("CREATE TABLE store_metadata (id BLOB NOT NULL, save_order BLOB NOT NULL)")
                try db.execute("INSERT INTO store_metadata VALUES (?, ?)", [Self.bytes(id.uuidString), Self.bytes("0")])
                try db.execute("CREATE TABLE store_schema (entity BLOB PRIMARY KEY NOT NULL, properties BLOB NOT NULL)")
                try db.execute("""
                    CREATE TABLE store_links (
                        owner BLOB NOT NULL, property BLOB NOT NULL, position INTEGER NOT NULL, target BLOB NOT NULL,
                        PRIMARY KEY (owner, property, position)
                    ) WITHOUT ROWID
                    """)
            } else {
                guard format == "1314080841", try db.scalar("PRAGMA user_version") == "1",
                      try db.scalar("PRAGMA quick_check") == "ok",
                      let existing = UUID(uuidString: try db.scalar("SELECT id FROM store_metadata")) else {
                    throw Invalid.file
                }
                id = existing
            }
            try Self.migrate(db, entities: sorted, defaults: defaults)
            return id
        }
    }

    private static func migrate(_ db: StoreDatabase, entities: [String: [StoreProperty]],
                                defaults: [String: [String: Data]]) throws {
        var stored: [String: [StoreProperty]] = [:]
        try db.query("SELECT entity, properties FROM store_schema") { row in
            guard let data = row[1] else { throw Invalid.schema }
            stored[try string(row[0])] = try PropertyListDecoder().decode([StoreProperty].self, from: data)
        }
        for (entity, next) in entities {
            let table = tableName(entity)
            if let old = stored[entity] {
                let byName = Dictionary(grouping: next, by: \.name)
                guard old.allSatisfy({ byName[$0.name] == [$0] }) else { throw Invalid.schema }
                let oldNames = Set(old.map(\.name))
                for property in next where !oldNames.contains(property.name) {
                    guard !property.relationship, let value = defaults[entity]?[property.name] else {
                        throw Invalid.schema
                    }
                    let column = columnName(property.name)
                    try db.execute("ALTER TABLE \(table) ADD COLUMN \(column) BLOB NOT NULL DEFAULT X'\(hex(value))'")
                }
                if old == next { continue }
            } else {
                let columns = next.filter { !$0.relationship }.map { ", \(columnName($0.name)) BLOB NOT NULL" }.joined()
                try db.execute("CREATE TABLE \(table) (token BLOB PRIMARY KEY NOT NULL, saved_order BLOB NOT NULL, deleted BLOB NOT NULL\(columns))")
            }
            try db.execute("INSERT OR REPLACE INTO store_schema VALUES (?, ?)",
                           [bytes(entity), try PropertyListEncoder().encode(next)])
        }
    }

    // A nil result means the caller already has the current rows.
    public func readChanges() throws -> (order: UInt64, rows: [StoreRow])? {
        let result: (String, UInt64, [StoreRow])? = try database.transaction(write: false) {
            let current = try database.scalar("PRAGMA data_version")
            guard current != version else { return nil }
            guard let order = UInt64(try database.scalar("SELECT save_order FROM store_metadata")) else {
                throw Invalid.file
            }
            var loaded: [StoreRow] = []
            for (entity, fields) in entities {
                let attributes = fields.filter { !$0.relationship }.map(\.name)
                let relationships = fields.filter(\.relationship).map(\.name)
                let columns = attributes.map { ", " + Self.columnName($0) }.joined()
                try database.query("SELECT token, saved_order, deleted\(columns) FROM \(Self.tableName(entity))") { cells in
                    let token = try Self.uuid(cells[0])
                    let deleted = try Self.string(cells[2])
                    guard let saved = UInt64(try Self.string(cells[1])), saved <= order,
                          deleted == "0" || deleted == "1" else { throw Invalid.row }
                    var row = StoreRow(entity: entity, token: token, order: saved, deleted: deleted == "1",
                                       attributes: [:], relationships: [:])
                    for (index, attribute) in attributes.enumerated() {
                        guard let value = cells[index + 3] else { throw Invalid.row }
                        row.attributes[attribute] = value
                    }
                    for property in relationships { row.relationships[property] = [] }
                    loaded.append(row)
                }
            }
            var indices: [UUID: Int] = [:]
            for (index, row) in loaded.enumerated() {
                guard indices.updateValue(index, forKey: row.token) == nil else { throw Invalid.row }
            }
            try database.query("SELECT owner, property, target FROM store_links ORDER BY owner, property, position") { cells in
                guard let index = indices[try Self.uuid(cells[0])] else { return }
                let property = try Self.string(cells[1])
                guard loaded[index].relationships[property] != nil else { throw Invalid.row }
                loaded[index].relationships[property, default: []].append(try Self.uuid(cells[2]))
            }
            return (current, order, loaded.sorted { ($0.order, $0.token.uuidString) < ($1.order, $1.token.uuidString) })
        }
        guard let (current, order, loaded) = result else { return nil }
        rows = Dictionary(uniqueKeysWithValues: loaded.map { ($0.token, $0) })
        self.order = order
        version = current
        return (order, loaded)
    }

    public func invalidate() { version = nil }

    public func stage(_ incoming: [StoreRow], order: UInt64) throws {
        guard pending == nil else { throw Invalid.concurrentWrite }
        var next: [UUID: StoreRow] = [:]
        for row in incoming {
            guard next.updateValue(row, forKey: row.token) == nil else { throw Invalid.row }
        }
        try database.execute("BEGIN IMMEDIATE")
        do {
            guard try database.scalar("PRAGMA data_version") == version else { throw Invalid.concurrentWrite }
            for (token, old) in rows where next[token] == nil {
                let key = Self.bytes(token.uuidString)
                try database.execute("DELETE FROM store_links WHERE owner = ?", [key])
                try database.execute("DELETE FROM \(Self.tableName(old.entity)) WHERE token = ?", [key])
            }
            for row in incoming where rows[row.token] != row {
                try write(row, previous: rows[row.token])
            }
            if order != self.order {
                try database.execute("UPDATE store_metadata SET save_order = ?", [Self.bytes(String(order))])
            }
            pending = (next, order)
        } catch {
            try database.rollback()
            throw error
        }
    }

    public func commit() throws {
        guard let pending else { throw Invalid.concurrentWrite }
        try database.execute("COMMIT")
        rows = pending.rows
        order = pending.order
        self.pending = nil
    }

    public func cancel() throws {
        guard pending != nil else { return }
        defer { pending = nil }
        try database.rollback()
    }

    private func write(_ row: StoreRow, previous: StoreRow?) throws {
        guard let fields = entities[row.entity], previous == nil || previous?.entity == row.entity else {
            throw Invalid.row
        }
        let token = Self.bytes(row.token.uuidString)
        let attributes = fields.filter { !$0.relationship }.map(\.name)
        let columns = ["token", "saved_order", "deleted"] + attributes.map(Self.columnName)
        let parameters = Array(repeating: "?", count: columns.count).joined(separator: ", ")
        let values = try attributes.map { name -> Data in
            guard let value = row.attributes[name] else { throw Invalid.row }
            return value
        }
        let assignments = columns.dropFirst().map { "\($0) = excluded.\($0)" }.joined(separator: ", ")
        try database.execute("""
            INSERT INTO \(Self.tableName(row.entity)) (\(columns.joined(separator: ", ")))
            VALUES (\(parameters)) ON CONFLICT(token) DO UPDATE SET \(assignments)
            """, [token, Self.bytes(String(row.order)), Self.bytes(row.deleted ? "1" : "0")] + values)
        for property in fields where property.relationship {
            guard let targets = row.relationships[property.name] else { throw Invalid.row }
            guard previous?.relationships[property.name] != targets else { continue }
            let key = Self.bytes(property.name)
            try database.execute("DELETE FROM store_links WHERE owner = ? AND property = ?", [token, key])
            for (position, target) in targets.enumerated() {
                try database.execute("INSERT INTO store_links VALUES (?, ?, CAST(? AS INTEGER), ?)",
                                     [token, key, Self.bytes(String(position)), Self.bytes(target.uuidString)])
            }
        }
    }

    private static func bytes(_ string: String) -> Data { Data(string.utf8) }
    private static func string(_ data: Data?) throws -> String {
        guard let data, let string = String(data: data, encoding: .utf8) else { throw Invalid.row }
        return string
    }
    private static func uuid(_ data: Data?) throws -> UUID {
        guard let uuid = UUID(uuidString: try string(data)) else { throw Invalid.row }
        return uuid
    }

    // Hex encoding keeps case-distinct names distinct in SQLite.
    private static func sqlName(_ prefix: String, _ name: String) -> String {
        prefix + hex(name.utf8)
    }
    private static func hex(_ bytes: some Sequence<UInt8>) -> String {
        bytes.map { String(format: "%02x", $0) }.joined()
    }
    private static func tableName(_ entity: String) -> String { sqlName("entity_", entity) }
    private static func columnName(_ property: String) -> String { sqlName("attribute_", property) }
}

private func writeDiagnostic(_ message: UnsafeRawBufferPointer) -> Int {
    write(STDERR_FILENO, message.baseAddress, message.count)
}
