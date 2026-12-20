// SPDX-License-Identifier: Apache-2.0
import Foundation

internal final class DiskStore {
    let configuration: ModelConfiguration
    private let schema: Schema
    private let signature: [EntitySignature]

    private struct EntitySignature: Codable, Equatable {
        let name: String
        let properties: [PropertySignature]
    }

    private struct PropertySignature: Codable, Equatable {
        let name: String
        let type: String
        let unique: Bool
        let destination: String?
        let inverse: String?
        let deleteRule: String?
    }
    var identifier = UUID().uuidString

    private struct Row: Codable {
        let identifier: PersistentIdentifier
        let attributes: [String: Data]
        let relationships: [String: [UUID]]
    }

    private struct Snapshot: Codable {
        let format: String
        let version: Int
        let schema: [EntitySignature]
        let identifier: String
        let order: UInt64
        let rows: [Row]
        let deleted: [Row]
    }

    private struct Envelope: Codable {
        let payload: Data
        let checksum: UInt64
    }

    init(_ configuration: ModelConfiguration, schema: Schema) throws {
        self.configuration = configuration
        self.schema = configuration.schema ?? schema
        signature = self.schema.entities.sorted { $0.name < $1.name }.map { entity in
            let attributes = entity.attributes.map {
                PropertySignature(name: $0.name, type: Self.attributeTypeName($0.valueType), unique: $0.isUnique,
                                  destination: nil, inverse: nil, deleteRule: nil)
            }
            let relationships = entity.relationships.map {
                PropertySignature(name: $0.name, type: String(describing: $0.valueType), unique: $0.isUnique,
                                  destination: $0.destination, inverse: $0.inverseName, deleteRule: String(describing: $0.deleteRule))
            }
            return EntitySignature(name: entity.name, properties: (attributes + relationships).sorted { $0.name < $1.name })
        }
        if configuration.explicitURL == nil {
            guard !configuration.name.contains("/"), !configuration.name.contains("\0") else {
                throw SwiftDataError.configurationFileNameContainsInvalidCharacters
            }
            guard configuration.url.lastPathComponent.utf8.count <= 255 else {
                throw SwiftDataError.configurationFileNameTooLong
            }
        }
        do {
            if FileManager.default.fileExists(atPath: configuration.url.path) {
                identifier = try read().identifier
            } else {
                guard configuration.allowsSave else { throw SwiftDataError.loadIssueModelContainer }
                try FileManager.default.createDirectory(at: configuration.url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try encode([], order: 0).write(to: configuration.url, options: .atomic)
            }
        } catch { throw SwiftDataError.loadIssueModelContainer }
    }

    private static func attributeTypeName(_ type: Any.Type) -> String {
        // Private Swift declarations can have a process-local context address
        // in their qualified reflection name.
        var name = String(reflecting: type)
        while let start = name.range(of: "(unknown context at "),
              let end = name[start.upperBound...].firstIndex(of: ")") {
            let after = name.index(after: end)
            if after < name.endIndex && name[after] == "." {
                name.removeSubrange(start.lowerBound...after)
            } else {
                name.removeSubrange(start.lowerBound...end)
            }
        }
        return name
    }

    func contains(_ entity: String) -> Bool { schema.modelTypes[entity] != nil }

    private func checksum(_ data: Data) -> UInt64 {
        data.reduce(14695981039346656037) { ($0 ^ UInt64($1)) &* 1099511628211 }
    }

    private func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
        return encoder
    }

    private func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.nonConformingFloatDecodingStrategy = .convertFromString(positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
        return decoder
    }

    private func encodeRow(_ record: MemoryRecord) throws -> Row {
        var attributes: [String: Data] = [:]
        var relationships: [String: [UUID]] = [:]
        for property in record.type.schemaMetadata {
            if let tokens = record.relationshipTokens[property.keypath] {
                relationships[property.name] = tokens
            } else {
                guard let value = record.values[property.keypath] as? any Encodable else {
                    throw SwiftDataError.modelValidationFailure
                }
                let valueType = Swift.type(of: property.keypath).valueType
                if valueType == Double.self, let number = value as? Double {
                    attributes[property.name] = try encoder().encode(number.bitPattern)
                } else if valueType == Float.self, let number = value as? Float {
                    attributes[property.name] = try encoder().encode(number.bitPattern)
                } else {
                    attributes[property.name] = try encoder().encode(value)
                }
            }
        }
        return Row(identifier: record.identifier, attributes: attributes, relationships: relationships)
    }

    func encode(_ records: [MemoryRecord], deleted: [MemoryRecord] = [], order: UInt64) throws -> Data {
        let rows = try records.map(encodeRow)
        let deletedByToken = Dictionary(uniqueKeysWithValues: deleted.map { ($0.identifier.token, $0) })
        var reachable: [UUID: MemoryRecord] = [:]
        var pending = records.flatMap { $0.relationshipTokens.values.flatMap { $0 } }
        while let token = pending.popLast() {
            guard reachable[token] == nil, let tombstone = deletedByToken[token] else { continue }
            reachable[token] = tombstone
            pending += tombstone.relationshipTokens.values.flatMap { $0 }
        }
        let tombstones = try reachable.values.map(encodeRow)
        let byToken = Dictionary(uniqueKeysWithValues: (records + Array(reachable.values)).map { ($0.identifier.token, $0) })
        var visiting = Set<UUID>()
        var visited = Set<UUID>()
        func validate(_ token: UUID) throws {
            if visited.contains(token) { return }
            guard let record = byToken[token], visiting.insert(token).inserted else {
                throw SwiftDataError.modelValidationFailure
            }
            for (key, links) in record.relationshipTokens where Swift.type(of: key).valueType is any PersistentModel.Type {
                guard links.count == 1, let target = links.first else { throw SwiftDataError.modelValidationFailure }
                try validate(target)
            }
            visiting.remove(token)
            visited.insert(token)
        }
        for token in byToken.keys { try validate(token) }
        let payload = try encoder().encode(Snapshot(format: "NashiSwiftData", version: 1, schema: signature,
                                                    identifier: identifier, order: order, rows: rows, deleted: tombstones))
        return try encoder().encode(Envelope(payload: payload, checksum: checksum(payload)))
    }

    func read() throws -> (identifier: String, order: UInt64, records: [MemoryRecord], deleted: [MemoryRecord]) {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: configuration.url.path)
            let kind = attributes[.type]
            guard kind as? FileAttributeType == .typeRegular || kind as? String == FileAttributeType.typeRegular.rawValue else {
                throw SwiftDataError.loadIssueModelContainer
            }
            let data = try Data(contentsOf: configuration.url)
            let envelope = try decoder().decode(Envelope.self, from: data)
            guard try encoder().encode(envelope) == data else { throw SwiftDataError.loadIssueModelContainer }
            guard envelope.checksum == checksum(envelope.payload) else { throw SwiftDataError.loadIssueModelContainer }
            let snapshot = try decoder().decode(Snapshot.self, from: envelope.payload)
            guard snapshot.format == "NashiSwiftData", snapshot.version == 1, snapshot.schema == signature,
                  UUID(uuidString: snapshot.identifier) != nil else { throw SwiftDataError.loadIssueModelContainer }
            var seen = Set<UUID>()
            let rawRecords = try (snapshot.rows + snapshot.deleted).map { row in
                guard let type = schema.modelTypes[row.identifier.entityName],
                      row.identifier.storeIdentifier == snapshot.identifier,
                      let order = row.identifier.savedOrder, order <= snapshot.order,
                      seen.insert(row.identifier.token).inserted else { throw SwiftDataError.loadIssueModelContainer }
                var values: [AnyKeyPath: Any] = [:]
                var relationships: [AnyKeyPath: [UUID]] = [:]
                for property in type.schemaMetadata {
                    let valueType = Swift.type(of: property.keypath).valueType
                    if destination(valueType) != nil {
                        guard let tokens = row.relationships[property.name] else { throw SwiftDataError.loadIssueModelContainer }
                        relationships[property.keypath] = tokens
                        if let reference = valueType as? any ModelReference.Type { values[property.keypath] = reference.make([]) }
                    } else {
                        guard let data = row.attributes[property.name], let codable = valueType as? any Decodable.Type else {
                            throw SwiftDataError.loadIssueModelContainer
                        }
                        if valueType == Double.self {
                            values[property.keypath] = Double(bitPattern: try decoder().decode(UInt64.self, from: data))
                        } else if valueType == Float.self {
                            values[property.keypath] = Float(bitPattern: try decoder().decode(UInt32.self, from: data))
                        } else {
                            values[property.keypath] = try decoder().decode(codable, from: data)
                        }
                    }
                }
                return MemoryRecord(identifier: row.identifier, type: type, values: values, relationshipTokens: relationships)
            }
            let byToken = Dictionary(uniqueKeysWithValues: rawRecords.map { ($0.identifier.token, $0) })
            var restored: [UUID: MemoryRecord] = [:]
            var seeds: [UUID: any PersistentModel] = [:]
            var restoring = Set<UUID>()
            func restore(_ token: UUID) throws -> MemoryRecord {
                if let record = restored[token] { return record }
                guard let record = byToken[token], restoring.insert(token).inserted else {
                    throw SwiftDataError.loadIssueModelContainer
                }
                defer { restoring.remove(token) }
                var values = record.values
                for (key, links) in record.relationshipTokens where Swift.type(of: key).valueType is any PersistentModel.Type {
                    guard links.count == 1, let target = links.first else { throw SwiftDataError.loadIssueModelContainer }
                    let related = try restore(target)
                    let seed = seeds[target] ?? related.instantiate()
                    seeds[target] = seed
                    values[key] = seed
                }
                let complete = MemoryRecord(identifier: record.identifier, type: record.type, values: values,
                                            relationshipTokens: record.relationshipTokens)
                restored[token] = complete
                return complete
            }
            let records = try snapshot.rows.map { try restore($0.identifier.token) }
            let deleted = try snapshot.deleted.map { try restore($0.identifier.token) }
            return (snapshot.identifier, snapshot.order, records, deleted)
        } catch { throw SwiftDataError.loadIssueModelContainer }
    }
}
