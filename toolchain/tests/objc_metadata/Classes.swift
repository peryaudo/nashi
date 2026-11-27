// SPDX-License-Identifier: Apache-2.0
// The Swift half of the test of toolchain/tests/test_objc_metadata.py, module NMClasses: classes,
// an extension and a protocol whose Objective-C metadata the compiler emits. It is written
// against Stdlib.swift and calls nothing of the Swift runtime, which the target does not have
// yet: no stored property of a Swift type, no allocation by Swift, optimized (-O) and without
// exclusivity checks.
import Swift

// Keeps the name the compiler gives it: _TtC9NMClasses9NMMangled.
public class NMMangled: NMRoot {
  @objc public func twice() -> CInt { return self.answer() }
}

@objc(NMNamed) public class Named: NMRoot, NMGreeting {
  @objc public var other: NMRoot? = nil

  @objc public override func answer() -> CInt { return NMRoot.classAnswer() }
  @objc public func superAnswer() -> CInt { return super.answer() }
  @objc public func greet() -> CInt { return self.stored }
  @objc public func make() -> NMRoot { return NMRoot() }
  @objc public func makeInline() -> NMRoot { return NMMakeRoot() }
  @objc public func ask(_ greeter: NMGreeting) -> CInt { return greeter.greet() }
  @objc public func askOnlySwift(_ root: NMRoot) -> CInt { return root.onlySwiftAsks() }
}

@objc(NMCounting) public protocol Counting {
  func countUp() -> CInt
}

extension NMRoot: Counting {
  @objc public func countUp() -> CInt { return self.stored }
  @objc public func fromExtension() -> CInt { return self.answer() }
}
