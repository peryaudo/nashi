// SPDX-License-Identifier: Apache-2.0
import SwiftSyntax

final class ArgumentDomainVisitor: SyntaxVisitor {
    let converter: SourceLocationConverter
    private(set) var lines: [Int] = []

    init(converter: SourceLocationConverter) {
        self.converter = converter
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: CodeBlockItemListSyntax) -> SyntaxVisitorContinueKind {
        var domains: Set<String> = []
        var languageDictionaries: Set<String> = []
        var snapshots: [String: String] = [:]
        var changed: Set<String> = []
        var deferred: Set<String> = []
        var pending: [String: [Int]] = [:]
        for statement in node {
            if let declaration = statement.item.as(VariableDeclSyntax.self) {
                for binding in declaration.bindings {
                    guard let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text else { continue }
                    domains.remove(name)
                    snapshots.removeValue(forKey: name)
                    languageDictionaries.remove(name)
                    guard let value = binding.initializer?.value else { continue }
                    if declaration.bindingSpecifier.tokenKind == .keyword(.let), isArgumentDomain(value, domains: domains) {
                        domains.insert(name)
                    }
                    if declaration.bindingSpecifier.tokenKind == .keyword(.let),
                       let call = value.as(FunctionCallExprSyntax.self),
                       call.arguments.count == 1,
                       let receiver = argumentDomainReceiver(call, method: "volatileDomain", domains: domains),
                       !changed.contains(receiver) {
                        snapshots[name] = receiver
                    }
                    if hasLanguageKey(value, dictionaries: languageDictionaries) {
                        languageDictionaries.insert(name)
                    }
                }
            }
            trackAssignment(statement, dictionaries: &languageDictionaries)
            if let cleanup = statement.item.as(DeferStmtSyntax.self) {
                for item in cleanup.body.statements {
                    if let call = item.item.as(FunctionCallExprSyntax.self),
                       let receiver = restoration(call, domains: domains, snapshots: snapshots) {
                        deferred.insert(receiver)
                    }
                }
            } else if let call = statement.item.as(FunctionCallExprSyntax.self) {
                if let receiver = restoration(call, domains: domains, snapshots: snapshots) {
                    pending.removeValue(forKey: receiver)
                    changed.remove(receiver)
                } else if call.arguments.count == 2,
                          let receiver = argumentDomainReceiver(call, method: "setVolatileDomain", domains: domains),
                          let value = call.arguments.first?.expression {
                    changed.insert(receiver)
                    if hasLanguageKey(value, dictionaries: languageDictionaries) {
                        let line = converter.location(for: call.positionAfterSkippingLeadingTrivia).line
                        pending[receiver, default: []].append(line)
                    }
                } else if call.arguments.count == 1,
                          let receiver = argumentDomainReceiver(call, method: "removeVolatileDomain", domains: domains) {
                    changed.insert(receiver)
                }
            }
        }
        for (receiver, overrides) in pending where !deferred.contains(receiver) {
            lines.append(contentsOf: overrides)
        }
        return .visitChildren
    }

    private func restoration(_ call: FunctionCallExprSyntax, domains: Set<String>, snapshots: [String: String]) -> String? {
        guard call.arguments.count == 2,
              let receiver = argumentDomainReceiver(call, method: "setVolatileDomain", domains: domains),
              let value = call.arguments.first?.expression,
              let name = localName(value), snapshots[name] == receiver else { return nil }
        return receiver
    }

    private func argumentDomainReceiver(_ call: FunctionCallExprSyntax, method: String, domains: Set<String>) -> String? {
        guard let member = call.calledExpression.as(MemberAccessExprSyntax.self),
              member.declName.baseName.text == method,
              let receiver = member.base,
              let domain = call.arguments.last, domain.label?.text == "forName",
              isArgumentDomain(domain.expression, domains: domains) else { return nil }
        return receiver.tokens(viewMode: .sourceAccurate).map(\.text).joined()
    }

    private func isArgumentDomain(_ expression: ExprSyntax, domains: Set<String>) -> Bool {
        if let name = localName(expression) {
            return domains.contains(name)
        }
        let spelling = expression.tokens(viewMode: .sourceAccurate).map(\.text).joined()
        return ["UserDefaults.argumentDomain", "Foundation.UserDefaults.argumentDomain"].contains(spelling)
            || expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue == "NSArgumentDomain"
    }

    private func localName(_ expression: ExprSyntax) -> String? {
        expression.as(DeclReferenceExprSyntax.self)?.baseName.text
    }

    private func isLanguageKey(_ expression: ExprSyntax) -> Bool {
        expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue == "AppleLanguages"
    }

    private func hasLanguageKey(_ expression: ExprSyntax, dictionaries: Set<String>) -> Bool {
        if let name = localName(expression) {
            return dictionaries.contains(name)
        }
        guard let dictionary = expression.as(DictionaryExprSyntax.self),
              case .elements(let entries) = dictionary.content else { return false }
        return entries.contains { isLanguageKey($0.key) }
    }

    private func trackAssignment(_ item: CodeBlockItemSyntax, dictionaries: inout Set<String>) {
        guard let sequence = item.item.as(SequenceExprSyntax.self) else { return }
        let elements = Array(sequence.elements)
        guard elements.count == 3, elements[1].is(AssignmentExprSyntax.self) else { return }
        let target = elements[0]
        let value = elements[2]
        if let name = localName(target) {
            if hasLanguageKey(value, dictionaries: dictionaries) {
                dictionaries.insert(name)
            } else {
                dictionaries.remove(name)
            }
        } else if let subscriptCall = target.as(SubscriptCallExprSyntax.self),
                  let name = localName(subscriptCall.calledExpression),
                  subscriptCall.arguments.count == 1,
                  let key = subscriptCall.arguments.first?.expression, isLanguageKey(key) {
            if value.is(NilLiteralExprSyntax.self) {
                dictionaries.remove(name)
            } else {
                dictionaries.insert(name)
            }
        }
    }
}
