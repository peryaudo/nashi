// SPDX-License-Identifier: Apache-2.0
// A module named Swift with just what the sources of this directory and the importer of their
// header ask of the standard library: the Nashi target has none yet (toolchain/README.md). It
// is compiled with -parse-stdlib as a module only; nothing of it is linked or run.
precedencegroup AssignmentPrecedence {
  assignment: true
  associativity: right
}

public typealias Void = ()
public typealias AnyObject = Builtin.AnyObject
public typealias AnyClass = AnyObject.Type

@frozen public struct Int32 {
  public var _value: Builtin.Int32
}
public typealias CInt = Int32

@frozen public struct Bool {
  public var _value: Builtin.Int1
}

public protocol ExpressibleByNilLiteral {
  init(nilLiteral: ())
}

@frozen public enum Optional<Wrapped>: ExpressibleByNilLiteral {
  case none
  case some(Wrapped)

  @_transparent public init(nilLiteral: ()) {
    self = .none
  }
}
