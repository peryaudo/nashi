// SPDX-License-Identifier: Apache-2.0
// Module NMStatic: three classes, a protocol and an extension, compiled for both architectures
// of the Nashi target by toolchain/tests/test_objc_metadata.py, which reads the object file.
import Swift

@objc(NMFirst) public class First: NMBase, NMMarking {
  @objc public func mark() -> CInt { return self.value() }
  @objc public func made() -> NMBase { return NMMakeBase() }
}

// Keeps the name the compiler gives it: _TtC8NMStatic8NMSecond.
public class NMSecond: NMBase {
}

// Without an Objective-C ancestor: its root is the root class of the Swift runtime.
public class NMPure {
  @objc public func pure() {}
}

@objc(NMStaticProtocol) public protocol StaticProtocol {
  func staticValue() -> CInt
}

extension NMBase: StaticProtocol {
  @objc public func staticValue() -> CInt { return self.value() }
}
