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
        var deferred: Set<String> = []
        var pending: [String: [Int]] = [:]
        for statement in node {
            if let cleanup = statement.item.as(DeferStmtSyntax.self) {
                for item in cleanup.body.statements {
                    if let receiver = removal(item) {
                        deferred.insert(receiver)
                        pending.removeValue(forKey: receiver)
                    }
                }
            } else if let receiver = removal(statement) {
                pending.removeValue(forKey: receiver)
            } else if let (call, receiver) = argumentDomainCall(statement, method: "setVolatileDomain"),
                      call.arguments.count == 2,
                      let dictionary = call.arguments.first?.expression.as(DictionaryExprSyntax.self),
                      case .elements(let entries) = dictionary.content,
                      entries.contains(where: { $0.key.as(StringLiteralExprSyntax.self)?.representedLiteralValue == "AppleLanguages" }),
                      !deferred.contains(receiver) {
                let line = converter.location(for: call.positionAfterSkippingLeadingTrivia).line
                pending[receiver, default: []].append(line)
            }
        }
        lines.append(contentsOf: pending.values.flatMap { $0 })
        return .visitChildren
    }

    private func removal(_ item: CodeBlockItemSyntax) -> String? {
        guard let (call, receiver) = argumentDomainCall(item, method: "removeVolatileDomain"),
              call.arguments.count == 1 else { return nil }
        return receiver
    }

    private func argumentDomainCall(_ item: CodeBlockItemSyntax, method: String) -> (FunctionCallExprSyntax, String)? {
        guard let call = item.item.as(FunctionCallExprSyntax.self),
              let member = call.calledExpression.as(MemberAccessExprSyntax.self),
              member.declName.baseName.text == method,
              let receiver = member.base,
              let domain = call.arguments.last, domain.label?.text == "forName" else { return nil }
        let spelling = domain.expression.tokens(viewMode: .sourceAccurate).map(\.text).joined()
        guard ["UserDefaults.argumentDomain", "Foundation.UserDefaults.argumentDomain"].contains(spelling)
              || domain.expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue == "NSArgumentDomain" else { return nil }
        return (call, receiver.tokens(viewMode: .sourceAccurate).map(\.text).joined())
    }
}
