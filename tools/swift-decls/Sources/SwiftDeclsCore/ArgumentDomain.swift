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
        var deferred: Set<String> = []
        var pending: [String: [Int]] = [:]
        for statement in node {
            if let declaration = statement.item.as(VariableDeclSyntax.self) {
                for binding in declaration.bindings {
                    guard let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text else { continue }
                    domains.remove(name)
                    languageDictionaries.remove(name)
                    guard let value = binding.initializer?.value else { continue }
                    if declaration.bindingSpecifier.tokenKind == .keyword(.let), isArgumentDomain(value, domains: domains) {
                        domains.insert(name)
                    }
                    if hasLanguageKey(value, dictionaries: languageDictionaries) {
                        languageDictionaries.insert(name)
                    }
                }
            }
            trackAssignment(statement, dictionaries: &languageDictionaries)
            if let cleanup = statement.item.as(DeferStmtSyntax.self) {
                for item in cleanup.body.statements {
                    if let receiver = removal(item, domains: domains) {
                        deferred.insert(receiver)
                        pending.removeValue(forKey: receiver)
                    }
                }
            } else if let receiver = removal(statement, domains: domains) {
                pending.removeValue(forKey: receiver)
            } else if let (call, receiver) = argumentDomainCall(statement, method: "setVolatileDomain", domains: domains),
                      call.arguments.count == 2,
                      let value = call.arguments.first?.expression,
                      hasLanguageKey(value, dictionaries: languageDictionaries),
                      !deferred.contains(receiver) {
                let line = converter.location(for: call.positionAfterSkippingLeadingTrivia).line
                pending[receiver, default: []].append(line)
            }
        }
        lines.append(contentsOf: pending.values.flatMap { $0 })
        return .visitChildren
    }

    private func removal(_ item: CodeBlockItemSyntax, domains: Set<String>) -> String? {
        guard let (call, receiver) = argumentDomainCall(item, method: "removeVolatileDomain", domains: domains),
              call.arguments.count == 1 else { return nil }
        return receiver
    }

    private func argumentDomainCall(_ item: CodeBlockItemSyntax, method: String, domains: Set<String>) -> (FunctionCallExprSyntax, String)? {
        guard let call = item.item.as(FunctionCallExprSyntax.self),
              let member = call.calledExpression.as(MemberAccessExprSyntax.self),
              member.declName.baseName.text == method,
              let receiver = member.base,
              let domain = call.arguments.last, domain.label?.text == "forName",
              isArgumentDomain(domain.expression, domains: domains) else { return nil }
        return (call, receiver.tokens(viewMode: .sourceAccurate).map(\.text).joined())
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
