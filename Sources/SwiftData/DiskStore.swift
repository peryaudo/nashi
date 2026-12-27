// SPDX-License-Identifier: Apache-2.0
import Foundation
internal import NashiStore

internal final class DiskStore {
    let configuration: ModelConfiguration
    private let schema: Schema
    private let store: RowStore
    var identifier: String { store.identifier.uuidString }

    init(_ configuration: ModelConfiguration, schema: Schema) throws {
        self.configuration = configuration
        self.schema = configuration.schema ?? schema
        if configuration.explicitURL == nil {
            guard !configuration.name.contains("/"), !configuration.name.contains("\0") else {
                throw SwiftDataError.configurationFileNameContainsInvalidCharacters
            }
            guard configuration.url.lastPathComponent.utf8.count <= 255 else {
                throw SwiftDataError.configurationFileNameTooLong
            }
        }
        var entities: [String: [StoreProperty]] = [:]
        var defaults: [String: [String: Data]] = [:]
        do {
            for entity in self.schema.entities {
                let attributes = entity.attributes.map {
                    StoreProperty(name: $0.name, type: Self.attributeTypeName($0.valueType),
                                  optional: $0.isOptional, unique: $0.isUnique)
                }
                let relationships = entity.relationships.map {
                    StoreProperty(name: $0.name, type: String(describing: $0.valueType),
                                  optional: $0.isOptional, unique: $0.isUnique, destination: $0.destination,
                                  inverse: $0.inverseName, deleteRule: String(describing: $0.deleteRule))
                }
                entities[entity.name] = attributes + relationships
                for attribute in entity.attributes {
                    if let value = attribute.defaultValue as? any Encodable {
                        defaults[entity.name, default: [:]][attribute.name] = try Self.encodeAttribute(value, as: attribute.valueType)
                    } else if attribute.isOptional {
                        defaults[entity.name, default: [:]][attribute.name] = Data("null".utf8)
                    }
                }
            }
            store = try RowStore(url: configuration.url, writable: configuration.allowsSave,
                                 entities: entities, defaults: defaults)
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

    private static func encodeAttribute(_ value: any Encodable, as type: Any.Type) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
        if let number = value as? Double, type == Double.self || type == Optional<Double>.self {
            return try encoder.encode(number.isNaN || number == 0 ? 0.0 : number)
        }
        if let number = value as? Float, type == Float.self || type == Optional<Float>.self {
            return try encoder.encode(number.isNaN || number == 0 ? Float.zero : number)
        }
        return try encoder.encode(value)
    }

    private func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.nonConformingFloatDecodingStrategy = .convertFromString(positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
        return decoder
    }

    private func encodeRow(_ record: MemoryRecord, deleted: Bool) throws -> StoreRow {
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
                attributes[property.name] = try Self.encodeAttribute(value, as: valueType)
            }
        }
        guard let order = record.identifier.savedOrder else { throw SwiftDataError.modelValidationFailure }
        return StoreRow(entity: record.identifier.entityName, token: record.identifier.token, order: order,
                        deleted: deleted, attributes: attributes, relationships: relationships)
    }

    func prepare(_ records: [MemoryRecord], deleted: [MemoryRecord]) throws -> [StoreRow] {
        let rows = try records.map { try encodeRow($0, deleted: false) }
        let deletedByToken = Dictionary(uniqueKeysWithValues: deleted.map { ($0.identifier.token, $0) })
        var reachable: [UUID: MemoryRecord] = [:]
        var pending = records.flatMap { $0.relationshipTokens.values.flatMap { $0 } }
        while let token = pending.popLast() {
            guard reachable[token] == nil, let tombstone = deletedByToken[token] else { continue }
            reachable[token] = tombstone
            pending += tombstone.relationshipTokens.values.flatMap { $0 }
        }
        let tombstones = try reachable.values.map { try encodeRow($0, deleted: true) }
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
        return rows + tombstones
    }

    func stage(_ rows: [StoreRow], order: UInt64) throws { try store.stage(rows, order: order) }
    func commit() throws { try store.commit() }
    func cancel() throws { try store.cancel() }
    func invalidate() { store.invalidate() }

    func read() throws -> (order: UInt64, records: [MemoryRecord], deleted: [MemoryRecord])? {
        do {
            guard let snapshot = try store.readChanges() else { return nil }
            let rawRecords = try snapshot.rows.map { row in
                guard let type = schema.modelTypes[row.entity] else { throw SwiftDataError.loadIssueModelContainer }
                let identifier = PersistentIdentifier(token: row.token, storeIdentifier: identifier,
                                                      entityName: row.entity, savedOrder: row.order)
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
                        values[property.keypath] = try decoder().decode(codable, from: data)
                    }
                }
                return MemoryRecord(identifier: identifier, type: type, values: values, relationshipTokens: relationships)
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
            let records = try snapshot.rows.filter { !$0.deleted }.map { try restore($0.token) }
            let deleted = try snapshot.rows.filter(\.deleted).map { try restore($0.token) }
            return (snapshot.order, records, deleted)
        } catch {
            store.invalidate()
            throw SwiftDataError.loadIssueModelContainer
        }
    }
}
