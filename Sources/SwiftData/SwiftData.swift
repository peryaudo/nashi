// SPDX-License-Identifier: Apache-2.0
// Macro declarations: docs/spec/SwiftData/FirstAppInventory.md and api-docs/SwiftData.json.
import Foundation
import SwiftUI
@_exported import Observation
@_exported import NashiSwiftDataSupport

@attached(member, conformances: Observable, PersistentModel, Sendable,
          names: named(_$backingData), named(persistentBackingData), named(schemaMetadata),
          named(init), named(_$observationRegistrar), named(_SwiftDataNoType), named(access), named(withMutation), named(shouldNotifyObservers))
@attached(memberAttribute)
@attached(extension, conformances: Observable, PersistentModel, Sendable)
public macro Model() = #externalMacro(module: "NashiSwiftDataMacros", type: "ModelMacro")

@attached(peer)
public macro Attribute(_ options: Schema.Attribute.Option..., originalName: String? = nil,
                       hashModifier: String? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "AttributeMacro")

@attached(peer)
public macro Relationship(_ options: Schema.Relationship.Option...,
                          deleteRule: Schema.Relationship.DeleteRule = .nullify,
                          minimumModelCount: Int? = 0, maximumModelCount: Int? = 0,
                          originalName: String? = nil, inverse: AnyKeyPath? = nil,
                          hashModifier: String? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "RelationshipMacro")

@attached(peer)
public macro Transient() = #externalMacro(module: "NashiSwiftDataMacros", type: "TransientMacro")

@attached(member, names: named(modelExecutor), named(modelContainer), named(init))
@attached(extension, conformances: ModelActor)
public macro ModelActor() = #externalMacro(module: "NashiSwiftDataMacros", type: "ModelActorMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Element: PersistentModel>(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [], transaction: Transaction? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Value: Comparable, Element: PersistentModel>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>, order: SortOrder = .forward, transaction: Transaction? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Value: Comparable, Element: PersistentModel>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>, order: SortOrder = .forward, transaction: Transaction? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Element: PersistentModel>(_ descriptor: FetchDescriptor<Element>, transaction: Transaction? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query(transaction: Transaction) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Element: PersistentModel>(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [], animation: Animation) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Value: Comparable, Element: PersistentModel>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>, order: SortOrder = .forward, animation: Animation) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Value: Comparable, Element: PersistentModel>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>, order: SortOrder = .forward, animation: Animation) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query<Element: PersistentModel>(_ descriptor: FetchDescriptor<Element>, animation: Animation) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query(animation: Animation) = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")
