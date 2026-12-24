// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public class ModelContext: Equatable {
    private var registered: [any PersistentModel] = []
    private var registeredByToken: [UUID: any PersistentModel] = [:]
    private var visited = Set<UUID>()
    private var failedInsertions: [any PersistentModel] = []
    private var rolledBackInsertions: [any PersistentModel] = []
    var outlivingRows: [any PersistentModel] = [] // Changed models a batch delete left without a row.
    private var failedRequiredReferences: [UUID: Set<AnyKeyPath>] = [:]

    private func register(_ model: any PersistentModel) {
        registered.append(model)
        registeredByToken[model.persistentModelID.token] = model
    }

    private func heldModel(for identifier: PersistentIdentifier) -> (any PersistentModel)? {
        guard let model = registeredByToken[identifier.token],
              model.persistentModelID == identifier else { return nil }
        return model
    }

    internal func insertModel(_ model: any PersistentModel) {
        let state = model.memory
        guard container.schema.entitiesByName[state.identifier.entityName] != nil else { return }
        if state.context === self {
            if state.deleted {
                state.inserted = true
            }
            return
        }
        precondition(state.context == nil)
        state.context = self
        state.inserted = true
        state.dirty = true
        register(model)
        state.finishInitialRelationships(owner: model)
        for value in state.values.values {
            for related in referencedModels(value) { insertModel(related) }
        }
    }

    private func detach(_ model: any PersistentModel) {
        registered.removeAll { $0 === model }
        registeredByToken.removeValue(forKey: model.persistentModelID.token)
        model.memory.context = nil
        model.memory.dirty = false
        model.memory.inserted = false
        model.memory.changedKeys.removeAll()
        model.memory.originalMemberships.removeAll()
        model.memory.implicitMemberships.removeAll()
        model.memory.unresolvedRequiredInverses.removeAll()
        model.memory.deferredInverseRepairs.removeAll()
        model.memory.deleted = false
    }

    private func materialize(_ record: MemoryRecord, refreshingImplicitChanges: Bool = false) -> any PersistentModel {
        let model: any PersistentModel
        if let existing = heldModel(for: record.identifier) {
            let state = existing.memory
            if state.dirty || state.deleted ||
                (!state.changedKeys.isEmpty && !(refreshingImplicitChanges && state.changedKeys.isSubset(of: state.implicitMemberships))) {
                return existing
            }
            model = existing
        } else {
            model = record.instantiate()
            model.memory.context = self
            register(model)
        }
        guard visited.insert(record.identifier.token).inserted else { return model }
        model.memory.values = resolvedValues(record)
        return model
    }

    private func resolvedValues(_ record: MemoryRecord, excluding excluded: Set<AnyKeyPath> = []) -> [AnyKeyPath: Any] {
        record.resolvedValues(excluding: excluded) { key, token in
            if let related = container.record(token: token) { return materialize(related) }
            return invalidatedReference(from: record, key: key, token: token)
        }
    }

    private func invalidatedReference(from source: MemoryRecord, key: AnyKeyPath, token: UUID) -> (any PersistentModel)? {
        guard let deleted = container.deletedRecords[token],
              keepsReference(key, from: source.type, to: deleted.type) else { return nil }
        if let held = heldModel(for: deleted.identifier) { return held }
        let model = deleted.instantiate()
        model.memory.invalidated = true
        model.memory.context = self
        register(model)
        return model
    }

    private func comparisonModel(
        _ record: MemoryRecord,
        saved: [UUID: MemoryRecord],
        pending: [UUID: MemoryRecord],
        cache: inout [UUID: any PersistentModel]
    ) -> any PersistentModel {
        let token = record.identifier.token
        if let existing = cache[token] { return existing }
        let model = record.instantiate()
        cache[token] = model
        model.memory.values = record.resolvedValues { key, relatedToken in
            guard let related = saved[relatedToken] ?? pending[relatedToken] else {
                return invalidatedReference(from: record, key: key, token: relatedToken)
            }
            return comparisonModel(related, saved: saved, pending: pending, cache: &cache)
        }
        return model
    }

    private func pendingComparisonRecords(saved: [UUID: MemoryRecord]) -> [UUID: MemoryRecord] {
        var records: [UUID: MemoryRecord] = [:]
        var visited = Set<UUID>()
        func collect(_ model: any PersistentModel) {
            let token = model.persistentModelID.token
            guard visited.insert(token).inserted else { return }
            if saved[token] == nil && container.deletedRecords[token] == nil {
                records[token] = MemoryRecord(model)
            }
            for value in model.memory.values.values {
                for related in referencedModels(value) { collect(related) }
            }
        }
        for model in registered { collect(model) }
        return records
    }

    private func fetchModels<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        try container.lock.withLock {
            try container.refreshDisk()
            visited.removeAll()
            defer { visited.removeAll() }
            let offset = descriptor.fetchOffset ?? 0
            let limit = descriptor.fetchLimit ?? 0
            guard offset >= 0 else {
                // Store memo U7: a negative offset fails with a SQLite-domain error.
                throw NSError(domain: "NSSQLiteErrorDomain", code: 20)
            }
            var models: [T] = []
            for record in container.records where record.type == T.self {
                guard let model = materialize(record, refreshingImplicitChanges: true) as? T else { continue }
                if descriptor.includePendingChanges && model.isDeleted { continue }
                models.append(model)
            }
            if descriptor.includePendingChanges {
                let present = Set(models.map(ObjectIdentifier.init))
                let local = insertedModelsArray + rolledBackInsertions.filter { !$0.memory.inserted }
                    + outlivingRows.filter { $0.memory.dirty }
                let additional: [T] = local.compactMap { model in
                    guard let typed = model as? T, !typed.isDeleted,
                          !present.contains(ObjectIdentifier(typed)) else { return nil }
                    return typed
                }
                models.append(contentsOf: additional)
            }
            let saved = Dictionary(uniqueKeysWithValues: container.records.map { ($0.identifier.token, $0) })
            let needsComparison = descriptor.predicate != nil || (!descriptor.includePendingChanges && !descriptor.sortBy.isEmpty)
            let pending = descriptor.includePendingChanges && needsComparison ? pendingComparisonRecords(saved: saved) : [:]
            var cache: [UUID: any PersistentModel] = [:]
            var roots: [any PersistentModel] = []
            defer {
                // Detached comparison graphs may contain cycles. Their values
                // belong to this fetch and must not keep the graph alive.
                for snapshot in roots { snapshot.memory.values.removeAll() }
                for snapshot in cache.values { snapshot.memory.values.removeAll() }
            }
            var matches: [(model: T, comparison: T)] = models.compactMap { model in
                guard needsComparison else { return (model, model) }
                if descriptor.includePendingChanges {
                    let record = MemoryRecord(model)
                    guard record.hasRelationships else { return (model, model) }
                    // Overlay the live root on the committed graph. In particular,
                    // following an inverse back to the root reads its saved values.
                    let comparison = record.instantiate()
                    comparison.memory.values = record.resolvedValues { key, token in
                        guard let related = saved[token] ?? pending[token] else {
                            return invalidatedReference(from: record, key: key, token: token)
                        }
                        return comparisonModel(related, saved: saved, pending: pending, cache: &cache)
                    }
                    roots.append(comparison)
                    return (model, comparison as! T)
                }
                guard let record = saved[model.persistentModelID.token] else { return nil }
                if !record.hasRelationships && !model.memory.dirty && !model.memory.deleted {
                    return (model, model)
                }
                return (model, comparisonModel(record, saved: saved, pending: pending, cache: &cache) as! T)
            }
            if let predicate = descriptor.predicate {
                matches = try matches.filter { try predicate.evaluate($0.comparison) }
            }
            matches.sort { lhs, rhs in
                // Relationship sorting uses live related values when pending
                // changes are included, unlike relationship predicate matching.
                let left = descriptor.includePendingChanges ? lhs.model : lhs.comparison
                let right = descriptor.includePendingChanges ? rhs.model : rhs.comparison
                for descriptor in descriptor.sortBy {
                    let result = descriptor.compare(left, right)
                    if result != .orderedSame { return result == .orderedAscending }
                }
                return false
            }
            let window = matches.dropFirst(offset)
            let selected = limit <= 0 ? window : window.prefix(limit)
            // Restore the returned dirty roots without changing related pending objects.
            if !descriptor.includePendingChanges {
                for (model, _) in selected where model.memory.dirty || model.memory.deleted || !model.memory.changedKeys.isEmpty {
                    if let record = saved[model.persistentModelID.token] {
                        model.memory.values = resolvedValues(record)
                    }
                }
            }
            let result = selected.map(\.model)
            let returned = Set(result.map(ObjectIdentifier.init))
            rolledBackInsertions.removeAll { returned.contains(ObjectIdentifier($0)) }
            return result
        }
    }

    func validateConfiguration(for model: any PersistentModel) throws {
        let name = model.persistentModelID.entityName
        if container.diskStores.contains(where: { $0.contains(name) && !$0.configuration.allowsSave }) {
            throw NSError(domain: NSCocoaErrorDomain, code: 513)
        }
        guard container.schema.entitiesByName[name] != nil,
              container.configurations.contains(where: {
                  $0.allowsSave && ($0.schema == nil || $0.schema?.entitiesByName[name] != nil)
              }) else {
            nashiUnimplemented("ModelContext.save()")
        }
    }

    private func clearRelationships(of model: any PersistentModel) {
        let state = model.memory
        for (key, value) in state.values {
            if let type = Swift.type(of: key).valueType as? any ModelReference.Type,
               type.target != nil, !referencedModels(value).isEmpty {
                state.write(key, type.make([]), owner: model)
            } else if Swift.type(of: key).valueType is any PersistentModel.Type {
                // A required property cannot be cleared, but its inverse can.
                state.removeInverse(forKey: key, owner: model)
            }
        }
    }

    private struct InverseRepair {
        let owner: any PersistentModel
        let key: AnyKeyPath
        let partner: any PersistentModel
    }

    private func pendingInverseRepairs() -> [InverseRepair] {
        registered.flatMap { owner -> [InverseRepair] in
            guard !owner.memory.deleted else { return [] }
            return owner.memory.deferredInverseRepairs.compactMap { key, partner in
                guard !partner.memory.deleted, partner.memory.context === self,
                      let inverse = inverseProperty(for: key, owner: Swift.type(of: owner), target: Swift.type(of: partner)),
                      let value = partner.memory.values[inverse.keypath],
                      referencedModels(value).contains(where: { $0 === owner }) else { return nil }
                return InverseRepair(owner: owner, key: key, partner: partner)
            }
        }
    }

    private func restorePendingRequiredMemberships() {
        // Fetch can refresh an inverse-only array from the store, but the
        // newly inserted child's required reference still belongs to this save.
        for child in insertedModelsArray where !child.memory.deleted {
            for (key, value) in child.memory.values {
                guard Swift.type(of: key).valueType is any PersistentModel.Type,
                      !child.memory.unresolvedRequiredInverses.contains(key),
                      let parent = value as? any PersistentModel,
                      parent.memory.context === self, !parent.memory.deleted,
                      let inverse = inverseProperty(for: key, owner: Swift.type(of: child), target: Swift.type(of: parent)),
                      let reference = Swift.type(of: inverse.keypath).valueType as? any ModelReference.Type,
                      reference.multiple,
                      let membership = parent.memory.values[inverse.keypath] else { continue }
                let members = referencedModels(membership)
                if !members.contains(where: { $0 === child }) {
                    parent.memory.values[inverse.keypath] = reference.make(members + [child])
                    parent.memory.changedKeys.insert(inverse.keypath)
                }
            }
        }
    }

    private struct MembershipChanges {
        var relationships: [UUID: [AnyKeyPath: [UUID]]] = [:]
        var refreshMemberships: [UUID: Set<AnyKeyPath>] = [:]

        mutating func replace(_ token: UUID, _ key: AnyKeyPath, _ members: [UUID],
                              in projected: inout [UUID: MemoryRecord]) {
            guard let record = projected[token] else { return }
            relationships[token, default: [:]][key] = members
            projected[token] = record.replacingRelationship(key, with: members)
        }
    }

    private func reconcileConcurrentMemberships(
        in projected: inout [UUID: MemoryRecord]
    ) throws -> MembershipChanges {
        var changes = MembershipChanges()
        for model in modelsToUpdate {
            let token = model.persistentModelID.token
            guard let saved = container.record(for: model.persistentModelID),
                  let current = projected[token] else { continue }
            for (key, original) in model.memory.originalMemberships {
                let committed = saved.relationshipTokens[key] ?? []
                guard Set(committed) != Set(original),
                      let targetType = destination(Swift.type(of: key).valueType),
                      let pending = current.relationshipTokens[key] else { continue }
                let members: [UUID]
                if model.memory.implicitMemberships.contains(key) {
                    // Deferred inverses from required child initialization do
                    // not mark the parent changed. Preserve concurrent members
                    // and apply the inserted child's membership.
                    let originalMembers = Set(original)
                    let committedMembers = Set(committed)
                    members = committed + pending.filter {
                        !originalMembers.contains($0) && !committedMembers.contains($0)
                    }
                    changes.refreshMemberships[token, default: []].insert(key)
                } else {
                    members = pending.filter { projected[$0] != nil || container.deletedRecords[$0] == nil }
                }
                if members != pending {
                    changes.replace(token, key, members, in: &projected)
                }
                guard let inverse = inverseProperty(for: key, owner: saved.type, target: targetType) else { continue }
                let present = Set(members)
                for removed in committed where !present.contains(removed) {
                    guard let child = projected[removed],
                          let links = child.relationshipTokens[inverse.keypath],
                          links.contains(token) else { continue }
                    // A concurrent saved child omitted by the held snapshot is
                    // nullified in the store. Required links fail Cocoa validation.
                    guard Swift.type(of: inverse.keypath).valueType is any ModelReference.Type else {
                        if !original.contains(removed) {
                            throw NSError(domain: "NSCocoaErrorDomain", code: 1570)
                        }
                        // A locally removed required inverse is caught by the
                        // ordinary required-relationship validation below.
                        continue
                    }
                    changes.replace(removed, inverse.keypath, links.filter { $0 != token }, in: &projected)
                }
                let previouslyCommitted = Set(committed)
                for added in members where !previouslyCommitted.contains(added) {
                    guard let child = projected[added] else { continue }
                    let links = child.relationshipTokens[inverse.keypath] ?? []
                    if links.contains(token) { continue }
                    if (Swift.type(of: inverse.keypath).valueType as? any ModelReference.Type)?.multiple == true {
                        changes.replace(added, inverse.keypath, links + [token], in: &projected)
                    } else {
                        // Reinstating a stale member moves its saved inverse, too.
                        for previous in links {
                            if let parent = projected[previous], let siblings = parent.relationshipTokens[key] {
                                changes.replace(previous, key, siblings.filter { $0 != added }, in: &projected)
                            }
                        }
                        changes.replace(added, inverse.keypath, [token], in: &projected)
                    }
                }
            }
        }
        reconcileConcurrentToOnes(in: &projected, changes: &changes)
        return changes
    }

    // A changed to-one reference decides which of its inverse collections list
    // the model, including one another context added it to since it was read.
    private func reconcileConcurrentToOnes(
        in projected: inout [UUID: MemoryRecord], changes: inout MembershipChanges
    ) {
        for model in modelsToUpdate {
            let token = model.persistentModelID.token
            guard let saved = container.record(for: model.persistentModelID),
                  let current = projected[token] else { continue }
            for key in model.memory.changedKeys {
                guard (Swift.type(of: key).valueType as? any ModelReference.Type)?.multiple != true,
                      let targetType = destination(Swift.type(of: key).valueType),
                      let inverse = inverseProperty(for: key, owner: saved.type, target: targetType),
                      (Swift.type(of: inverse.keypath).valueType as? any ModelReference.Type)?.multiple == true
                else { continue }
                let pending = current.relationshipTokens[key] ?? []
                for previous in saved.relationshipTokens[key] ?? [] where !pending.contains(previous) {
                    guard let links = projected[previous]?.relationshipTokens[inverse.keypath],
                          links.contains(token) else { continue }
                    changes.replace(previous, inverse.keypath, links.filter { $0 != token }, in: &projected)
                }
                for partner in pending {
                    guard let record = projected[partner] else { continue }
                    let links = record.relationshipTokens[inverse.keypath] ?? []
                    if !links.contains(token) {
                        changes.replace(partner, inverse.keypath, links + [token], in: &projected)
                    }
                }
            }
        }
    }

    private func validateRequiredRelationships(_ deleted: [any PersistentModel], repairs: [InverseRepair]) throws -> MembershipChanges {
        // Local required-inverse removals fail before checking conflicting
        // committed snapshots, even if the remote context deleted the child.
        for model in registered where !model.memory.deleted {
            for key in model.memory.unresolvedRequiredInverses {
                let repaired = repairs.contains { repair in
                    repair.partner === model &&
                        inverseProperty(for: repair.key, owner: Swift.type(of: repair.owner),
                                        target: Swift.type(of: model))?.keypath == key
                }
                guard repaired else { throw SwiftDataError.modelValidationFailure }
            }
        }
        let removed = Set(deleted.filter {
            !$0.memory.inserted || $0.persistentModelID.storeIdentifier == nil
        }.map { $0.persistentModelID.token })
        // Use the final pending relationship values and the latest saved values
        // for untouched properties, just as stage does.
        var projected = Dictionary(uniqueKeysWithValues: container.records.map {
            ($0.identifier.token, $0)
        })
        for model in modelsToUpdate + insertedModelsArray where !model.memory.deleted {
            let record = MemoryRecord(model)
            if let saved = projected[record.identifier.token] {
                projected[record.identifier.token] = record.retainingRelationships(from: saved, except: model.memory.changedKeys)
            } else if model.memory.inserted && record.identifier.storeIdentifier == nil {
                projected[record.identifier.token] = record
            }
        }
        for token in removed { projected.removeValue(forKey: token) }
        for repair in repairs {
            let token = repair.owner.persistentModelID.token
            if let record = projected[token] {
                projected[token] = record.replacingRelationship(repair.key, with: [repair.partner.persistentModelID.token])
            }
        }
        let changes = try reconcileConcurrentMemberships(in: &projected)
        for record in projected.values {
            for (key, tokens) in record.relationshipTokens where Swift.type(of: key).valueType is any PersistentModel.Type {
                guard let targetType = destination(Swift.type(of: key).valueType),
                      let inverse = inverseProperty(for: key, owner: record.type, target: targetType)
                else { continue }
                for token in tokens where projected[token] != nil || !isLeftByNoAction(key, from: record.type, to: token) {
                    guard let target = projected[token],
                          target.relationshipTokens[inverse.keypath]?.contains(record.identifier.token) == true else {
                        throw SwiftDataError.modelValidationFailure
                    }
                }
            }
        }
        return changes
    }

    private func applyDeletions(_ deletions: [any PersistentModel]) {
        // Resolve all committed relationships before removing any record, including
        // required references between two models deleted in the same save.
        var committed: [ObjectIdentifier: [AnyKeyPath: Any]] = [:]
        var removed = Set<PersistentIdentifier>()
        for model in deletions where !model.memory.inserted {
            if let record = container.record(for: model.persistentModelID) {
                committed[ObjectIdentifier(model)] = resolvedValues(record)
                removed.insert(record.identifier)
                container.deletedRecords[record.identifier.token] = record
            }
        }

        var unsaved: [ObjectIdentifier: [AnyKeyPath: Any]] = [:]
        for model in deletions {
            if model.memory.inserted {
                if model.persistentModelID.storeIdentifier == nil {
                    unsaved[ObjectIdentifier(model)] = model.memory.values
                    clearRelationships(of: model)
                }
                // A reinserted permanent deletion retains the stored record.
            } else if let values = committed[ObjectIdentifier(model)] {
                // Unlink pending relationships as well as committed relationships.
                clearRelationships(of: model)
                model.memory.values = values
                clearRelationships(of: model)
            }
        }
        container.removeRecords(removed)
        for model in deletions {
            if let held = unsaved[ObjectIdentifier(model)] {
                // An unsaved deleted instance retains its held relationships.
                model.memory.values = held
            }
            detach(model)
        }
    }

    private var modelsToUpdate: [any PersistentModel] {
        registered.filter {
            !$0.memory.inserted && !$0.memory.deleted &&
                ($0.memory.dirty || !$0.memory.changedKeys.isEmpty)
        }
    }

    private func discardMissingMergeReferences(of model: any PersistentModel) throws {
        let state = model.memory
        for (key, value) in state.values where destination(Swift.type(of: key).valueType) != nil {
            let references = referencedModels(value)
            let retained = references.filter { target in
                let identifier = target.persistentModelID
                return container.record(for: identifier) != nil ||
                    container.deletedRecords[identifier.token] != nil ||
                    (target.memory.inserted && !target.memory.deleted && identifier.storeIdentifier == nil)
            }
            guard retained.count != references.count else { continue }
            guard let reference = Swift.type(of: key).valueType as? any ModelReference.Type else {
                if state.inserted && state.identifier.storeIdentifier == nil {
                    let snapshot = MemoryRecord(model).instantiate()
                    snapshot.memory.identifier = PersistentIdentifier(entityName: state.identifier.entityName)
                    snapshot.memory.values = state.values
                    snapshot.memory.unresolvedRollbackReferences.insert(key)
                    failedInsertions.append(snapshot)
                } else {
                    failedRequiredReferences[state.identifier.token, default: []].insert(key)
                }
                throw NSError(domain: "NSCocoaErrorDomain", code: 1570)
            }
            // The held inverse on a merged instance can outlive its stored row.
            state.values[key] = reference.make(retained)
        }
    }

    private func stage(_ model: any PersistentModel) throws {
        let state = model.memory
        let onDisk = container.diskStores.contains { $0.contains(state.identifier.entityName) }
        if let previous = container.record(for: state.identifier) {
            // A changed model saves its held attributes. An inverse-only update
            // refreshes them from the store along with untouched relationships.
            for (key, value) in resolvedValues(previous, excluding: state.changedKeys) where
                !state.changedKeys.contains(key) && (!state.dirty || destination(Swift.type(of: key).valueType) != nil) {
                state.values[key] = value
            }
            try discardMissingMergeReferences(of: model)
            container.storeRecord(MemoryRecord(model, preserveSignedZero: onDisk))
        } else if state.inserted && state.identifier.storeIdentifier == nil {
            try discardMissingMergeReferences(of: model)
            container.storeRecord(MemoryRecord(model, preserveSignedZero: onDisk))
        } else {
            // A stale registration or an explicitly reinserted permanent identifier
            // whose record was deleted has no stored row to update.
            state.inserted = false
            state.dirty = false
            state.changedKeys.removeAll()
            state.originalMemberships.removeAll()
            state.implicitMemberships.removeAll()
            state.unresolvedRequiredInverses.removeAll()
            state.deferredInverseRepairs.removeAll()
        }
    }

    private func conflicts(with source: MemoryRecord, among eligible: Set<PersistentIdentifier>) -> [MemoryRecord] {
        let unique = source.type.schemaMetadata.filter {
            ($0.metadata as? Schema.Attribute)?.isUnique == true
        }.sorted { $0.name < $1.name }
        var result: [MemoryRecord] = []
        for field in unique {
            guard let raw = source.values[field.keypath],
                  (raw as? any OptionalValue)?.isNil != true,
                  let value = raw as? AnyHashable else { continue }
            for record in container.records where record.type == source.type &&
                record.identifier != source.identifier && eligible.contains(record.identifier) {
                if record.values[field.keypath] as? AnyHashable == value {
                    result.removeAll { $0.identifier == record.identifier }
                    result.append(record)
                }
            }
        }
        return result
    }

    private func currentLinks(in record: MemoryRecord, key: AnyKeyPath) -> [UUID] {
        if let held = heldModel(for: record.identifier), held.memory.changedKeys.contains(key),
           let value = held.memory.values[key] {
            return referencedModels(value).map { $0.persistentModelID.token }
        }
        return record.relationshipTokens[key] ?? []
    }

    private func validateMergeRemoval(_ losers: [MemoryRecord]) throws {
        var hasUnpairedReference = false
        for loser in losers {
            let token = loser.identifier.token
            for key in loser.relationshipTokens.keys {
                if let reference = Swift.type(of: key).valueType as? any ModelReference.Type,
                   reference.multiple, let target = reference.target,
                   let inverse = inverseProperty(for: key, owner: loser.type, target: target),
                   Swift.type(of: inverse.keypath).valueType is any PersistentModel.Type {
                    throw NSError(domain: "NSCocoaErrorDomain", code: 134111)
                }
            }
            for record in container.records where record.identifier.token != token {
                for key in record.relationshipTokens.keys where currentLinks(in: record, key: key).contains(token) {
                    if inverseProperty(for: key, owner: record.type, target: loser.type) == nil {
                        hasUnpairedReference = true
                    } else if Swift.type(of: key).valueType is any PersistentModel.Type {
                        throw NSError(domain: "NSCocoaErrorDomain", code: 134111)
                    }
                }
            }
        }
        if hasUnpairedReference { throw NSError(domain: "NSCocoaErrorDomain", code: 1560) }
    }

    private func removeMergedModel(_ model: any PersistentModel, heldValues: [AnyKeyPath: Any]) throws {
        let token = model.persistentModelID.token
        if let record = container.record(for: model.persistentModelID) {
            try validateMergeRemoval([record])
        }
        clearRelationships(of: model)
        for record in container.records where record.identifier.token != token {
            let held = heldModel(for: record.identifier)
            var revised = record
            for (key, links) in record.relationshipTokens {
                let current = currentLinks(in: record, key: key)
                guard links.contains(token) || current.contains(token) else { continue }
                if current.contains(token) {
                    guard inverseProperty(for: key, owner: record.type, target: Swift.type(of: model)) != nil else {
                        throw NSError(domain: "NSCocoaErrorDomain", code: 1560)
                    }
                    guard let reference = Swift.type(of: key).valueType as? any ModelReference.Type else {
                        throw NSError(domain: "NSCocoaErrorDomain", code: 134111)
                    }
                    let owner = held ?? materialize(record)
                    if let value = owner.memory.values[key] {
                        owner.memory.write(key, reference.make(referencedModels(value).filter {
                            $0.persistentModelID.token != token
                        }), owner: owner)
                    }
                }
                revised = revised.replacingRelationship(key, with: current.filter { $0 != token })
            }
            if record.relationshipTokens != revised.relationshipTokens { container.storeRecord(revised) }
        }
        container.removeRecords([model.persistentModelID])
        // The incoming instance remains registered without a stored row.
        model.memory.values = heldValues
        model.memory.inserted = false
        model.memory.dirty = false
        model.memory.changedKeys.removeAll()
        model.memory.originalMemberships.removeAll()
        model.memory.implicitMemberships.removeAll()
        model.memory.unresolvedRequiredInverses.removeAll()
        model.memory.deferredInverseRepairs.removeAll()
    }

    private func mergeConflicts(for model: any PersistentModel, among eligible: Set<PersistentIdentifier>) throws {
        let state = model.memory
        guard let source = container.record(for: state.identifier) else { return }
        let collisions = conflicts(with: source, among: eligible)
        guard let destination = collisions.last else { return }
        try validateMergeRemoval([source] + collisions.filter { $0.identifier != destination.identifier })
        let target = materialize(destination)
        let heldValues = state.values
        let incoming = resolvedValues(source)
        let uniqueKeys = Set(source.type.schemaMetadata.filter {
            ($0.metadata as? Schema.Attribute)?.isUnique == true
        }.map(\.keypath))
        let keys = state.inserted ? Set(incoming.keys) : state.changedKeys
        target.memory.values = resolvedValues(destination)
        for key in keys {
            // A collision with multiple existing rows keeps the surviving row's unique keys.
            if collisions.count > 1 && uniqueKeys.contains(key) { continue }
            guard let value = incoming[key] else { continue }
            if let type = Swift.type(of: key).valueType as? any ModelReference.Type, type.multiple {
                let previous = target.memory.values[key].map(referencedModels) ?? []
                target.memory.write(key, type.make(previous + referencedModels(value)), owner: target)
            } else {
                target.memory.write(key, value, owner: target)
            }
        }
        try removeMergedModel(model, heldValues: heldValues)
        try stage(target)
        for duplicate in collisions where duplicate.identifier != destination.identifier {
            guard let current = container.record(for: duplicate.identifier) else { continue }
            let loser = materialize(current)
            try removeMergedModel(loser, heldValues: loser.memory.values)
        }
        // Further collisions can arise from a partial update to a surviving row.
        if let merged = container.record(for: target.persistentModelID) {
            for duplicate in conflicts(with: merged, among: eligible) {
                let loser = materialize(duplicate)
                try removeMergedModel(loser, heldValues: loser.memory.values)
            }
        }
        try stage(target)
    }

    private func commit() throws {
        try container.lock.withLock {
            try container.refreshDisk()
            failedInsertions.removeAll()
            failedRequiredReferences.removeAll()
            visited.removeAll()
            defer { visited.removeAll() }
            for model in insertedModelsArray + modelsToUpdate + deletedModelsArray {
                try validateConfiguration(for: model)
            }
            let restoreStore = container.savepoint()
            let originalRegistrations = registered
            let originalIndex = registeredByToken
            let restoreModels = registered.map { $0.memory.savepoint() }
            var committed = false
            defer {
                if !committed {
                    for model in registered where originalIndex[model.persistentModelID.token] == nil {
                        model.memory.context = nil
                    }
                    restoreStore()
                    restoreModels.forEach { $0() }
                    registered = originalRegistrations
                    registeredByToken = originalIndex
                }
            }
            restorePendingRequiredMemberships()
            let deletions = deletedModelsArray
            let repairs = pendingInverseRepairs()
            let membershipChanges = try validateRequiredRelationships(deletions, repairs: repairs)
            for repair in repairs {
                if let reference = Swift.type(of: repair.key).valueType as? any ModelReference.Type {
                    repair.owner.memory.write(repair.key, reference.make([repair.partner]), owner: repair.owner)
                }
            }
            applyDeletions(deletions)

            let changes = modelsToUpdate
            let inserts = insertedModelsArray
            // Stage all final changed values before checking uniqueness, so an old
            // unique value of another model changed in this save cannot collide.
            for model in changes + inserts {
                try stage(model)
            }
            // Bring inverse-only additions up to date before unique merging,
            // so the merge operates on the complete parent's membership.
            for (token, keys) in membershipChanges.refreshMemberships {
                guard var record = container.record(token: token) else { continue }
                for key in keys {
                    guard let members = membershipChanges.relationships[token]?[key] else { continue }
                    record = record.replacingRelationship(key, with: members)
                    if let held = heldModel(for: record.identifier),
                       let reference = Swift.type(of: key).valueType as? any ModelReference.Type {
                        held.memory.values[key] = reference.make(members.compactMap { token in
                            container.record(token: token).map { materialize($0) }
                        })
                    }
                }
                container.storeRecord(record)
            }
            var eligible = Set(container.records.filter { $0.identifier.storeIdentifier != nil }.map(\.identifier))
            for model in changes {
                try mergeConflicts(for: model, among: eligible)
            }
            for model in inserts {
                try mergeConflicts(for: model, among: eligible)
                eligible.insert(model.persistentModelID)
            }

            // Inverse maintenance may have changed other registered models.
            for model in modelsToUpdate + insertedModelsArray {
                try stage(model)
            }
            for (token, relationships) in membershipChanges.relationships {
                guard var record = container.record(token: token) else { continue }
                for (key, members) in relationships {
                    if membershipChanges.refreshMemberships[token]?.contains(key) == true { continue }
                    record = record.replacingRelationship(key, with: members)
                    // A deleted member cannot survive in the saving context's
                    // held array; other concurrent changes stay in the store.
                    if let held = heldModel(for: record.identifier),
                       let value = held.memory.values[key],
                       let reference = Swift.type(of: key).valueType as? any ModelReference.Type,
                       reference.multiple {
                        let old = referencedModels(value)
                        let retained = old.filter { container.deletedRecords[$0.persistentModelID.token] == nil }
                        if retained.count != old.count { held.memory.values[key] = reference.make(retained) }
                    }
                }
                container.storeRecord(record)
            }
            for model in registered where model.memory.dirty || !model.memory.changedKeys.isEmpty || model.memory.inserted {
                let state = model.memory
                if state.identifier.storeIdentifier == nil,
                   let record = container.record(for: state.identifier) {
                    container.nextIdentifier += 1
                    state.identifier = PersistentIdentifier(token: state.identifier.token, storeIdentifier: container.identifier(for: state.identifier.entityName),
                                                            entityName: state.identifier.entityName, savedOrder: container.nextIdentifier)
                    container.storeRecord(record.replacingIdentifier(state.identifier))
                }
                state.inserted = false
                state.dirty = false
                state.changedKeys.removeAll()
                state.originalMemberships.removeAll()
                state.implicitMemberships.removeAll()
                state.unresolvedRequiredInverses.removeAll()
                state.deferredInverseRepairs.removeAll()
            }
            try container.persistDisk()
            committed = true
            for snapshot in rolledBackInsertions where container.record(for: snapshot.persistentModelID) == nil {
                detach(snapshot)
            }
            rolledBackInsertions.removeAll()
            outlivingRows.removeAll()
        }
    }

    public func fetch<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] where T: PersistentModel {
        try fetchModels(descriptor)
    }

    public func insert<T>(_ model: T) where T: PersistentModel {
        insertModel(model)
        QueryChange.post(self)
    }

    public func transaction(block: () throws -> Void) throws {
        try block()
        try save()
    }

    public static func == (lhs: ModelContext, rhs: ModelContext) -> Bool {
        lhs === rhs
    }

    public init(_ container: ModelContainer) {
        self.container = container
    }

    public func fetch<T>(
        _ descriptor: FetchDescriptor<T>,
        batchSize: Int
    ) throws -> FetchResultsCollection<T> where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetch(_:batchSize:)")
    }

    public func fetchCount<T>(_ descriptor: FetchDescriptor<T>) throws -> Int where T: PersistentModel {
        precondition((descriptor.fetchOffset ?? 0) <= 0 || (descriptor.fetchLimit ?? 0) > 0)
        return try fetchModels(descriptor).count
    }

    public func fetchIdentifiers<T>(_ descriptor: FetchDescriptor<T>) throws -> [PersistentIdentifier] where T: PersistentModel {
        try fetchModels(descriptor).map(\.persistentModelID)
    }

    public func fetchIdentifiers<T>(
        _ descriptor: FetchDescriptor<T>,
        batchSize: Int
    ) throws -> FetchResultsCollection<PersistentIdentifier> where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetchIdentifiers(_:batchSize:)")
    }

    public func enumerate<T>(
        _ fetch: FetchDescriptor<T>,
        batchSize: Int = 5000,
        allowEscapingMutations: Bool = false,
        block: (T) throws -> Void
    ) throws where T: PersistentModel {
        nashiUnimplemented("ModelContext.enumerate(_:batchSize:allowEscapingMutations:block:)")
    }

    public func model(for persistentModelID: PersistentIdentifier) -> any PersistentModel {
        guard let model = lookup(persistentModelID) else {
            nashiUnimplemented("ModelContext.model(for:)")
        }
        return model
    }

    internal func lookup(_ id: PersistentIdentifier) -> (any PersistentModel)? {
        return container.lock.withLock {
            visited.removeAll()
            defer { visited.removeAll() }
            if let record = container.record(for: id) { return materialize(record) }
            if let record = container.deletedRecords[id.token], record.identifier == id {
                if let held = heldModel(for: id) {
                    held.memory.invalidated = true
                    return held
                }
                let model = record.instantiate()
                model.memory.invalidated = true
                model.memory.context = self
                register(model)
                return model
            }
            return heldModel(for: id)
        }
    }

    public func registeredModel<T>(for persistentModelID: PersistentIdentifier) -> T? where T: PersistentModel {
        heldModel(for: persistentModelID) as? T
    }

    public func delete<T>(_ model: T) where T: PersistentModel {
        if model.memory.context !== self { return }
        model.memory.deleted = true
        cascadeDeletion(from: model)
        QueryChange.post(self)
    }

    public func save() throws {
        let changed = hasChanges
        let deleted = Set(deletedModelsArray.map(\.persistentModelID.token))
        let updatesOnly = insertedModelsArray.isEmpty && deletedModelsArray.isEmpty
        try commit()
        if changed { QueryChange.post(self, repeats: 2, deleted: deleted, committed: true, updatesOnly: updatesOnly) }
    }

    public func rollback() {
        container.lock.withLock {
            visited.removeAll()
            defer { visited.removeAll() }
            for model in registered {
                if let record = container.record(for: model.persistentModelID) {
                    model.memory.values = resolvedValues(record)
                    model.memory.dirty = false
                    model.memory.inserted = false
                    model.memory.changedKeys.removeAll()
                    model.memory.originalMemberships.removeAll()
                    model.memory.implicitMemberships.removeAll()
                    model.memory.unresolvedRequiredInverses.removeAll()
                    model.memory.unresolvedRollbackReferences = failedRequiredReferences[model.persistentModelID.token] ?? []
                    model.memory.deferredInverseRepairs.removeAll()
                    model.memory.deleted = false
                } else if !keptByRollback(model) { detach(model) }
            }
            // A failed insertion can leave a fetchable snapshot in the saving
            // context after rollback detaches the original pending instance.
            rolledBackInsertions = failedInsertions
            failedInsertions.removeAll()
            failedRequiredReferences.removeAll()
            for snapshot in rolledBackInsertions {
                snapshot.memory.context = self
                register(snapshot)
            }
        }
        QueryChange.post(self)
    }

    public func processPendingChanges() {
        nashiUnimplemented("ModelContext.processPendingChanges()")
    }

    public func deleteHistory<T>(_ descriptor: HistoryDescriptor<T>) throws where T: HistoryTransaction {
        nashiUnimplemented("ModelContext.deleteHistory(_:)")
    }

    public func fetchHistory<T>(_ descriptor: HistoryDescriptor<T>) throws -> [T] where T: HistoryTransaction {
        nashiUnimplemented("ModelContext.fetchHistory(_:)")
    }

    public var insertedModelsArray: [any PersistentModel] {
        registered.filter { $0.memory.inserted }
    }

    public var changedModelsArray: [any PersistentModel] {
        registered.filter {
            $0.memory.dirty && (!$0.memory.inserted && !$0.memory.deleted || !$0.memory.changedKeys.isEmpty)
        }
    }

    public var deletedModelsArray: [any PersistentModel] {
        registered.filter { $0.memory.deleted }
    }

    public var hasChanges: Bool {
        !insertedModelsArray.isEmpty || !changedModelsArray.isEmpty || !deletedModelsArray.isEmpty
    }

    public var autosaveEnabled: Bool = false

    public let container: ModelContainer

    public var undoManager: UndoManager? {
        get { nashiUnimplemented("ModelContext.undoManager") }
        set { nashiUnimplemented("ModelContext.undoManager") }
    }

    public static var willSave: Notification.Name {
        nashiUnimplemented("ModelContext.willSave")
    }

    public static var didSave: Notification.Name {
        nashiUnimplemented("ModelContext.didSave")
    }


    public var author: String? {
        get { nashiUnimplemented("ModelContext.author") }
        set { nashiUnimplemented("ModelContext.author") }
    }

    public var editingState: EditingState {
        get { nashiUnimplemented("ModelContext.editingState") }
        set { nashiUnimplemented("ModelContext.editingState") }
    }
}

public struct FetchDescriptor<T>: Equatable, Sendable where T: PersistentModel {
    public init(predicate: Predicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) {
        self.predicate = predicate
        self.sortBy = sortBy
    }

    public static func == (lhs: FetchDescriptor<T>, rhs: FetchDescriptor<T>) -> Bool {
        lhs.predicate == nil && rhs.predicate == nil && lhs.sortBy == rhs.sortBy && lhs.fetchLimit == rhs.fetchLimit && lhs.fetchOffset == rhs.fetchOffset && lhs.includePendingChanges == rhs.includePendingChanges
    }

    public var predicate: Predicate<T>? = nil

    public var sortBy: [SortDescriptor<T>] = []

    public var fetchLimit: Int? = nil

    public var fetchOffset: Int? = 0

    public var includePendingChanges: Bool = true

    public var relationshipKeyPathsForPrefetching: [PartialKeyPath<T>] {
        get { nashiUnimplemented("FetchDescriptor.relationshipKeyPathsForPrefetching") }
        set { nashiUnimplemented("FetchDescriptor.relationshipKeyPathsForPrefetching") }
    }

    public var propertiesToFetch: [PartialKeyPath<T>] {
        get { nashiUnimplemented("FetchDescriptor.propertiesToFetch") }
        set { nashiUnimplemented("FetchDescriptor.propertiesToFetch") }
    }
}

public struct FetchResultsCollection<Element> {}

public struct EditingState: Sendable {}

public protocol HistoryTransaction: Hashable, Identifiable, Sendable {}

public struct HistoryDescriptor<TransactionType> where TransactionType: HistoryTransaction {}


internal struct MemoryRecord {
    let identifier: PersistentIdentifier
    let type: any PersistentModel.Type
    let values: [AnyKeyPath: Any]
    let relationshipTokens: [AnyKeyPath: [UUID]]
    var hasRelationships: Bool { !relationshipTokens.isEmpty }

    init(_ model: any PersistentModel, preserveSignedZero: Bool = false) {
        identifier = model.persistentModelID
        type = Swift.type(of: model)
        var captured = model.memory.values
        var tokens: [AnyKeyPath: [UUID]] = [:]
        for (key, value) in captured {
            guard destination(Swift.type(of: key).valueType) != nil else { continue }
            tokens[key] = referencedModels(value).map { $0.persistentModelID.token }
            if let reference = Swift.type(of: key).valueType as? any ModelReference.Type {
                captured[key] = reference.make([])
            }
        }
        relationshipTokens = tokens
        values = preserveSignedZero ? captured : captured.mapValues { value in
            if let number = value as? Double, number == 0 { return Double.zero }
            if let number = value as? Float, number == 0 { return Float.zero }
            return value
        }
    }

    internal init(identifier: PersistentIdentifier, type: any PersistentModel.Type,
                 values: [AnyKeyPath: Any], relationshipTokens: [AnyKeyPath: [UUID]]) {
        self.identifier = identifier
        self.type = type
        self.values = values
        self.relationshipTokens = relationshipTokens
    }

    func replacingIdentifier(_ identifier: PersistentIdentifier) -> MemoryRecord {
        MemoryRecord(identifier: identifier, type: type, values: values, relationshipTokens: relationshipTokens)
    }

    func replacingRelationship(_ key: AnyKeyPath, with tokens: [UUID]) -> MemoryRecord {
        var relationships = relationshipTokens
        relationships[key] = tokens
        return MemoryRecord(identifier: identifier, type: type, values: values, relationshipTokens: relationships)
    }

    func retainingRelationships(from saved: MemoryRecord, except changedKeys: Set<AnyKeyPath>) -> MemoryRecord {
        var tokens = relationshipTokens
        for (key, savedTokens) in saved.relationshipTokens where !changedKeys.contains(key) {
            tokens[key] = savedTokens
        }
        return MemoryRecord(identifier: identifier, type: type, values: values, relationshipTokens: tokens)
    }

    func resolvedValues(excluding excluded: Set<AnyKeyPath> = [],
                        _ resolve: (AnyKeyPath, UUID) -> (any PersistentModel)?) -> [AnyKeyPath: Any] {
        var result = values
        for (key, tokens) in relationshipTokens where !excluded.contains(key) {
            let related = tokens.compactMap { resolve(key, $0) }
            if let reference = Swift.type(of: key).valueType as? any ModelReference.Type {
                result[key] = reference.make(related)
            } else if let first = related.first {
                result[key] = first
            } else {
                nashiUnimplemented("ModelContext.fetch(_:)")
            }
        }
        return result
    }

    func instantiate() -> any PersistentModel {
        type.instantiateRecord(self)
    }
}
