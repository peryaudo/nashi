// SPDX-License-Identifier: Apache-2.0
// Behavior: docs/spec/SwiftData/Store.md, "Batch delete" and "Delete rules".
import Foundation

extension ModelContext {
    public func delete<T>(
        model: T.Type,
        where predicate: Predicate<T>? = nil,
        includeSubclasses: Bool = true
    ) throws where T: PersistentModel {
        // The target has no model inheritance, so `includeSubclasses` selects nothing.
        try refuseDenyRules(from: T.self)
        try container.lock.withLock {
            // A new context matches the stored values, without this context's pending changes.
            let matches = try ModelContext(container).fetchIdentifiers(FetchDescriptor(predicate: predicate))
            let removed = cascadedRecords(from: matches.map(\.token))
            guard !removed.isEmpty else { return }
            for record in removed.values { try validateConfiguration(for: record.instantiate()) }
            let revised = try recordsNullifying(removed)
            let changed = changedModelsArray.filter { removed[$0.persistentModelID.token] != nil }
            let restore = container.savepoint()
            do {
                for (token, record) in removed { container.deletedRecords[token] = record }
                container.removeRecords(Set(removed.values.map(\.identifier)))
                for record in revised { container.storeRecord(record) }
                try container.persistDisk()
            } catch {
                restore()
                throw error
            }
            outlivingRows += changed
            QueryChange.post(self, committed: true)
        }
    }

    /// A saved model with nothing to undo stays registered when its row is gone.
    func keptByRollback(_ model: any PersistentModel) -> Bool {
        let state = model.memory
        return !state.dirty && !state.inserted && !state.deleted && state.identifier.storeIdentifier != nil
    }

    // Deny is judged on the types a batch delete can reach, before it looks at any row.
    private func refuseDenyRules(from type: any PersistentModel.Type) throws {
        var pending = [type]
        var reached = Set<ObjectIdentifier>()
        while let next = pending.popLast() {
            guard reached.insert(ObjectIdentifier(next)).inserted else { continue }
            for property in next.schemaMetadata {
                guard let target = destination(Swift.type(of: property.keypath).valueType) else { continue }
                switch deleteRule(property.keypath, of: next) {
                case .deny: throw NSError(domain: NSCocoaErrorDomain, code: 134060)
                case .cascade: pending.append(target)
                case .nullify, .noAction: break
                }
            }
        }
    }

    private func cascadedRecords(from tokens: [UUID]) -> [UUID: MemoryRecord] {
        var pending = tokens
        var result: [UUID: MemoryRecord] = [:]
        while let token = pending.popLast() {
            guard result[token] == nil, let record = container.record(token: token) else { continue }
            result[token] = record
            for (key, links) in record.relationshipTokens where deleteRule(key, of: record.type) == .cascade {
                pending += links
            }
        }
        return result
    }

    private func recordsNullifying(_ removed: [UUID: MemoryRecord]) throws -> [MemoryRecord] {
        try container.records.compactMap { record in
            guard removed[record.identifier.token] == nil else { return nil }
            var revised = record
            var changed = false
            for (key, links) in record.relationshipTokens {
                let kept = links.filter { link in
                    guard let target = removed[link] else { return true }
                    return keepsReference(key, from: record.type, to: target.type)
                }
                guard kept.count != links.count else { continue }
                if !(Swift.type(of: key).valueType is any OptionalValue.Type),
                   !isManyToMany(key, of: record.type) {
                    throw NSError(domain: NSCocoaErrorDomain, code: 134050)
                }
                revised = revised.replacingRelationship(key, with: kept)
                changed = true
            }
            return changed ? revised : nil
        }
    }

    private func isManyToMany(_ key: AnyKeyPath, of owner: any PersistentModel.Type) -> Bool {
        func isToMany(_ key: AnyKeyPath) -> Bool {
            (Swift.type(of: key).valueType as? any ModelReference.Type)?.multiple == true
        }
        guard isToMany(key), let target = destination(Swift.type(of: key).valueType),
              let inverse = inverseProperty(for: key, owner: owner, target: target) else { return false }
        return isToMany(inverse.keypath)
    }

    /// Whether a stored reference stays when the model it names is deleted.
    func keepsReference(_ key: AnyKeyPath, from owner: any PersistentModel.Type,
                        to target: any PersistentModel.Type) -> Bool {
        guard let inverse = inverseProperty(for: key, owner: owner, target: target) else { return true }
        return deleteRule(inverse.keypath, of: target) == .noAction
    }

    /// Whether a link to a model without a row is one `noAction` left in place.
    func isLeftByNoAction(_ key: AnyKeyPath, from owner: any PersistentModel.Type, to token: UUID) -> Bool {
        guard let removed = container.deletedRecords[token] else { return false }
        return keepsReference(key, from: owner, to: removed.type)
    }

    /// Marks the models a deletion takes with it under the cascade rule.
    func cascadeDeletion(from model: any PersistentModel) {
        for (key, value) in model.memory.values where deleteRule(key, of: Swift.type(of: model)) == .cascade {
            for related in referencedModels(value) where related.memory.context === self && !related.memory.deleted {
                related.memory.deleted = true
                cascadeDeletion(from: related)
            }
        }
    }

    private func deleteRule(_ key: AnyKeyPath, of type: any PersistentModel.Type) -> Schema.Relationship.DeleteRule {
        let property = type.schemaMetadata.first { $0.keypath == key }
        return (property?.metadata as? Schema.Relationship)?.deleteRule ?? .nullify
    }
}
