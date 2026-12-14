// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftParser
import SwiftSyntax

// The JSON exchange is defined in tools/api-usage/README.md.
enum AliasTargets {
    static func names(in type: TypeSyntax) -> [String] {
        if let identifier = type.as(IdentifierTypeSyntax.self) {
            return [identifier.name.text]
        }
        if let member = type.as(MemberTypeSyntax.self) {
            let base = names(in: member.baseType)
            return base.isEmpty ? [] : base + [member.name.text]
        }
        return []
    }

    static func read() throws -> String {
        let declarations = try JSONDecoder().decode(
            [String].self, from: FileHandle.standardInput.readDataToEndOfFile())
        let targets = try declarations.map { declaration in
            let file = Parser.parse(source: declaration)
            guard !file.hasError, file.statements.count == 1,
                  let alias = file.statements.first?.item.as(TypeAliasDeclSyntax.self) else {
                throw Failure("invalid API-docs type alias declaration: \(declaration)")
            }
            return names(in: alias.initializer.value)
        }
        return String(decoding: try JSONEncoder().encode(targets), as: UTF8.self)
    }
}
