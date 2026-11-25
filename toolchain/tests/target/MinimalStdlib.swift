// SPDX-License-Identifier: Apache-2.0
// A module named Swift with just what the type checker asks of the standard library for a string
// literal, so that toolchain/tests/test_target.py can give the frontend acceptance test 4's
// `os(iOS)` part before a standard library exists for Nashi's target. It is compiled with
// -parse-stdlib and never linked or run.
precedencegroup AssignmentPrecedence {
  assignment: true
  associativity: right
}

public protocol _ExpressibleByBuiltinStringLiteral {
  init(_builtinStringLiteral start: Builtin.RawPointer, utf8CodeUnitCount: Builtin.Word, isASCII: Builtin.Int1)
}

public protocol ExpressibleByStringLiteral {
  associatedtype StringLiteralType: _ExpressibleByBuiltinStringLiteral
  init(stringLiteral value: StringLiteralType)
}

public struct String: _ExpressibleByBuiltinStringLiteral, ExpressibleByStringLiteral {
  var start: Builtin.RawPointer

  public init(_builtinStringLiteral start: Builtin.RawPointer, utf8CodeUnitCount: Builtin.Word, isASCII: Builtin.Int1) {
    self.start = start
  }

  public init(stringLiteral value: String) {
    self = value
  }
}

public typealias StringLiteralType = String
