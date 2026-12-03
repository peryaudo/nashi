// SPDX-License-Identifier: Apache-2.0
// The character set as far as the members of the string class name it, declared from
// https://developer.apple.com/documentation/foundation/characterset and the pages of the six
// members below (docs/spec/Foundation/NSString.md, "What Nashi declares"). The other members
// and the conformances of the type are not declared.

internal import NashiRuntime

public struct CharacterSet: Sendable {
    public init() {
        nashiUnimplemented("CharacterSet.init()")
    }

    public init(charactersIn string: String) {
        nashiUnimplemented("CharacterSet.init(charactersIn:)")
    }

    public static var whitespaces: CharacterSet { nashiUnimplemented("CharacterSet.whitespaces") }

    public static var whitespacesAndNewlines: CharacterSet { nashiUnimplemented("CharacterSet.whitespacesAndNewlines") }

    public static var decimalDigits: CharacterSet { nashiUnimplemented("CharacterSet.decimalDigits") }

    public static var letters: CharacterSet { nashiUnimplemented("CharacterSet.letters") }
}
