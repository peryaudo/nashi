// SPDX-License-Identifier: Apache-2.0
// A program of the standard library alone, for toolchain/tests/test_stdlib.py: it imports
// nothing, and what it prints does not depend on the platform. The test builds it for the Nashi
// target and for the Linux host with the same compiler and holds both to Pure.expected.

protocol Shape {
  var name: String { get }
  func area() -> Double
}

struct Rect: Shape, Hashable, Comparable, CustomStringConvertible {
  var width: Int
  var height: Int
  var name: String { "rect" }
  func area() -> Double { Double(width * height) }
  var description: String { "\(width)x\(height)" }
  static func < (a: Rect, b: Rect) -> Bool { a.width * a.height < b.width * b.height }
}

final class Circle: Shape {
  let radius: Double
  init(radius: Double) { self.radius = radius }
  var name: String { "circle" }
  func area() -> Double { 3 * radius * radius }
}

enum Failure: Error, Equatable {
  case empty
  case tooLong(Int)
}

func first<T: Collection>(_ items: T, atMost limit: Int) throws -> T.Element {
  guard let head = items.first else { throw Failure.empty }
  if items.count > limit { throw Failure.tooLong(items.count) }
  return head
}

indirect enum Tree<Value: Comparable> {
  case leaf
  case node(Tree, Value, Tree)

  func inserting(_ value: Value) -> Tree {
    switch self {
    case .leaf: return .node(.leaf, value, .leaf)
    case let .node(left, mine, right):
      return value < mine ? .node(left.inserting(value), mine, right) : .node(left, mine, right.inserting(value))
    }
  }

  var sorted: [Value] {
    switch self {
    case .leaf: return []
    case let .node(left, mine, right): return left.sorted + [mine] + right.sorted
    }
  }
}

final class Node {
  static var alive = 0
  let label: String
  var next: Node?
  weak var back: Node?
  init(_ label: String) { self.label = label; Node.alive += 1 }
  deinit { Node.alive -= 1 }
}

// Strings: Unicode, views, interpolation, conversion.
let text = "nashi 梨 🍐 e\u{301}"
print("characters:", text.count, "scalars:", text.unicodeScalars.count, "utf16:", text.utf16.count, "utf8:", text.utf8.count)
print("uppercased:", text.uppercased(), "| reversed:", String(text.reversed()))
print("split:", text.split(separator: " ").map { String($0) })
print("equal under canonical equivalence:", "e\u{301}" == "\u{e9}", "| hasPrefix:", text.hasPrefix("nashi"))
print("numbers:", Int("-42") ?? 0, Double("2.5") ?? 0, String(255, radix: 16), 1.0 / 3.0, Float(0.1), Int.max, UInt8.max &+ 1)
print("description of nil and some:", String(describing: Int("x")), String(describing: Int("7")))

// Collections.
var numbers = Array(1...10)
numbers.removeAll { $0 % 3 == 0 }
print("filtered:", numbers, "sum:", numbers.reduce(0, +), "sorted descending:", numbers.sorted(by: >).prefix(3))
var counts: [String: Int] = [:]
for word in ["pear", "apple", "pear", "quince", "apple", "pear"] { counts[word, default: 0] += 1 }
print("counts:", counts.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))
let set: Set<Rect> = [Rect(width: 1, height: 2), Rect(width: 2, height: 1), Rect(width: 1, height: 2)]
print("set:", set.count, set.sorted { ($0.width, $0.height) < ($1.width, $1.height) }, "max:", set.max()!.area())
print("zip and enumerated:", zip("abc", [1, 2, 3]).map { "\($0)\($1)" }, Array("xy".enumerated()).map { "\($0.offset):\($0.element)" })
print("lazy:", Array((1...).lazy.map { $0 * $0 }.filter { $0 % 2 == 1 }.prefix(4)))

// Generics, existentials, dynamic casts of Swift values.
let shapes: [any Shape] = [Rect(width: 3, height: 4), Circle(radius: 2)]
print("areas:", shapes.map { "\($0.name) \($0.area())" })
let anything: [Any] = [1, "two", 3.0, Rect(width: 1, height: 1), Circle(radius: 1), Optional<Int>.none as Any, [1, 2]]
print("casts:", anything.map { value -> String in
  switch value {
  case let number as Int: return "Int \(number)"
  case let string as String: return "String \(string)"
  case let shape as any Shape: return "Shape \(shape.name)"
  case let list as [Int]: return "[Int] \(list.count)"
  default: return "other \(type(of: value))"
  }
})
print("tree:", [5, 3, 8, 1, 4].reduce(Tree<Int>.leaf) { $0.inserting($1) }.sorted)

// Errors.
for input in [[7, 8], [], [1, 2, 3, 4]] {
  do { print("first:", try first(input, atMost: 3)) } catch Failure.empty { print("caught: empty") } catch { print("caught:", error) }
}
print("result:", Result { try first([Int](), atMost: 1) }.mapError { $0 as! Failure } == .failure(.empty))

// Classes: reference counting, weak references, identity.
do {
  let head = Node("head")
  let tail = Node("tail")
  head.next = tail
  tail.back = head
  print("alive inside:", Node.alive, "| back:", tail.back?.label ?? "none", "| identical:", head.next === tail,
        "| unique:", isKnownUniquelyReferenced(&head.next!))
}
print("alive outside:", Node.alive)
var kept: Node? = Node("temporary")
weak var gone = kept
kept = nil
print("weak after release:", gone == nil)

// Reflection and type names.
print("mirror:", Mirror(reflecting: Rect(width: 6, height: 7)).children.map { "\($0.label ?? "?")=\($0.value)" })
print("types:", type(of: shapes[1]), [Int: [String]].self, String(reflecting: Failure.tooLong(2)))
var dumped = ""
dump(Rect(width: 1, height: 2), to: &dumped)
print("dump:", dumped.split(separator: "\n").map { String($0.drop(while: { $0 == " " })) })

// Closures, key paths, unsafe memory.
let adders = (1...3).map { step in { (value: Int) in value + step } }
print("closures:", adders.map { $0(10) }, "| key path:", shapes.map(\.name), [Rect(width: 2, height: 5)].map(\.width))
let buffer = UnsafeMutableBufferPointer<UInt16>.allocate(capacity: 4)
_ = buffer.initialize(from: [1, 2, 3, 4])
print("buffer:", buffer.reduce(0, +), withUnsafeBytes(of: UInt32(0x01020304).littleEndian) { Array($0) })
buffer.deallocate()
print("command line arguments:", CommandLine.arguments.count)
