// SPDX-License-Identifier: Apache-2.0
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

// Model and ModelActor conformances follow docs/spec/SwiftData/FirstAppInventory.md.
public struct ModelMacro: MemberMacro, MemberAttributeMacro, ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax], in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let model = declaration.as(ClassDeclSyntax.self) else {
            throw MacroExpansionErrorMessage("@Model requires a class")
        }
        return [
            "private let _$observationRegistrar = Observation.ObservationRegistrar()",
            // Swift ObservationTracked asks its owning type whether to notify on assignment.
            // Persistent equality is owned by the store, so every assignment is observable here.
            "private nonisolated func shouldNotifyObservers<Member>(_ oldValue: Member, _ newValue: Member) -> Bool { true }",
            """
            nonisolated func access<Member>(keyPath: KeyPath<\(model.name), Member>) {
                _$observationRegistrar.access(self, keyPath: keyPath)
            }
            """,
            """
            nonisolated func withMutation<Member, Result>(keyPath: KeyPath<\(model.name), Member>, _ mutation: () throws -> Result) rethrows -> Result {
                try _$observationRegistrar.withMutation(of: self, keyPath: keyPath, mutation)
            }
            """
        ]
    }

    public static func expansion(
        of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax,
        providingAttributesFor member: some DeclSyntaxProtocol, in context: some MacroExpansionContext
    ) throws -> [AttributeSyntax] {
        guard let variable = member.as(VariableDeclSyntax.self),
              variable.bindingSpecifier.tokenKind == .keyword(.var),
              !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) || $0.name.tokenKind == .keyword(.class) }),
              variable.bindings.allSatisfy({ binding in
                  guard let block = binding.accessorBlock else { return true }
                  guard case .accessors(let accessors) = block.accessors else { return false }
                  return accessors.allSatisfy { accessor in
                      accessor.accessorSpecifier.tokenKind == .keyword(.willSet) ||
                      accessor.accessorSpecifier.tokenKind == .keyword(.didSet)
                  }
              }),
              !variable.attributes.contains(where: { attribute in
                  guard case .attribute(let syntax) = attribute else { return false }
                  return ["Transient", "ObservationIgnored", "ObservationTracked"].contains(syntax.attributeName.trimmedDescription.split(separator: ".").last.map(String.init) ?? "")
              }) else { return [] }
        if variable.bindings.contains(where: { $0.accessorBlock != nil }) {
            return ["@NashiSwiftDataSupport.NashiTrackedStoredProperty"]
        }
        return ["@Observation.ObservationTracked"]
    }

    public static func expansion(
        of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol, conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        [try ExtensionDeclSyntax("extension \(type): Observation.Observable, SwiftData.PersistentModel {}")]
    }
}

// SwiftData's observed stored properties ignore user property observers.
// See model_observation_property_observers in the public spec memo.
public struct TrackedStoredPropertyMacro: AccessorMacro, PeerMacro {
    private static func binding(in declaration: some DeclSyntaxProtocol) throws -> (PatternBindingSyntax, TokenSyntax) {
        guard let variable = declaration.as(VariableDeclSyntax.self),
              variable.bindings.count == 1,
              let binding = variable.bindings.first,
              let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else {
            throw MacroExpansionErrorMessage("A tracked stored property requires one named binding")
        }
        return (binding, pattern.identifier)
    }

    public static func expansion(
        of node: AttributeSyntax, providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        let (_, name) = try binding(in: declaration)
        let storage = TokenSyntax.identifier("_" + name.text)
        return [
            """
            @storageRestrictions(initializes: \(storage))
            init(initialValue) {
                \(storage) = initialValue
            }
            """,
            """
            get {
                access(keyPath: \\.\(name))
                return \(storage)
            }
            """,
            """
            set {
                withMutation(keyPath: \\.\(name)) {
                    \(storage) = newValue
                }
            }
            """,
            """
            _modify {
                access(keyPath: \\.\(name))
                _$observationRegistrar.willSet(self, keyPath: \\.\(name))
                defer { _$observationRegistrar.didSet(self, keyPath: \\.\(name)) }
                yield &\(storage)
            }
            """
        ]
    }

    public static func expansion(
        of node: AttributeSyntax, providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let (binding, name) = try binding(in: declaration)
        let storage = IdentifierPatternSyntax(identifier: .identifier("_" + name.text))
        let stored = binding.with(\.pattern, PatternSyntax(storage)).with(\.accessorBlock, nil)
        return ["@Observation.ObservationIgnored private var \(stored)"]
    }
}

// The peer roles add no declarations. Persistent metadata belongs to the store layer.
public struct AttributeMacro: PeerMacro {
    public static func expansion(of node: AttributeSyntax, providingPeersOf declaration: some DeclSyntaxProtocol,
                                 in context: some MacroExpansionContext) throws -> [DeclSyntax] { [] }
}

public struct RelationshipMacro: PeerMacro {
    public static func expansion(of node: AttributeSyntax, providingPeersOf declaration: some DeclSyntaxProtocol,
                                 in context: some MacroExpansionContext) throws -> [DeclSyntax] { [] }
}

public struct TransientMacro: PeerMacro {
    public static func expansion(of node: AttributeSyntax, providingPeersOf declaration: some DeclSyntaxProtocol,
                                 in context: some MacroExpansionContext) throws -> [DeclSyntax] { [] }
}

public struct ModelActorMacro: MemberMacro, ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax], in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        [
            "public nonisolated let modelContainer: SwiftData.ModelContainer",
            """
            public init(modelContainer: SwiftData.ModelContainer) {
                self.modelContainer = modelContainer
            }
            """
        ]
    }

    public static func expansion(
        of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol, conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        [try ExtensionDeclSyntax("extension \(type): SwiftData.ModelActor {}")]
    }
}

// The accessor and backing peer follow the Query() declaration and its public
// compile witness in docs/spec/SwiftData/FirstAppInventory.md.
public struct QueryMacro: AccessorMacro, PeerMacro {
    private static func binding(in declaration: some DeclSyntaxProtocol) throws -> (TokenSyntax, ArrayTypeSyntax) {
        guard let variable = declaration.as(VariableDeclSyntax.self),
              variable.bindings.count == 1,
              let binding = variable.bindings.first,
              let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
              let array = binding.typeAnnotation?.type.as(ArrayTypeSyntax.self) else {
            throw MacroExpansionErrorMessage("@Query requires a named array property")
        }
        return (name, array)
    }

    public static func expansion(
        of node: AttributeSyntax, providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        let (name, _) = try binding(in: declaration)
        let storage = TokenSyntax.identifier("_" + name.text)
        return ["get { \(storage).wrappedValue }"]
    }

    public static func expansion(
        of node: AttributeSyntax, providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let (name, array) = try binding(in: declaration)
        let storage = TokenSyntax.identifier("_" + name.text)
        return ["private var \(storage): SwiftData.Query<\(array.element), \(array)> = .init()"]
    }
}
