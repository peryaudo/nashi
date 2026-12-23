// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct GeometrySeedRequest: Decodable {
    struct Seeds: Decodable {
        let start: Int
        let count: Int
    }
    let fuzz: Int
    let module: String
    let generate: Seeds
}

private struct GeometryRandom {
    var state: UInt64

    mutating func pick<T>(_ choices: [T]) -> T {
        state &+= 0x9E37_79B9_7F4A_7C15
        var bits = state
        bits = (bits ^ (bits >> 30)) &* 0xBF58_476D_1CE4_E5B9
        bits = (bits ^ (bits >> 27)) &* 0x94D0_49BB_1331_11EB
        bits ^= bits >> 31
        return choices[Int(bits % UInt64(choices.count))]
    }

    mutating func numbers(_ count: Int) -> [String] {
        (0..<count).map { _ in
            let coefficient = pick([0.0, -0.0, -4, -1.25, -0.5, 0.25, 1, 3.5, 8])
            let scale = pick([1.0, 1, 1, 1e-150, 1e-30, 1e30, 1e150])
            return String(coefficient * scale)
        }
    }
}

private func geometryCase(_ seed: Int) -> [[String: Any]] {
    var random = GeometryRandom(state: UInt64(seed))
    let operations: [(String, Int)] = [
        ("point", 4), ("size", 4), ("vector", 4), ("rect", 8), ("integerConstruct", 4),
        ("rectBounds", 4), ("rectContains", 10), ("rectInset", 6),
        ("rectOffset", 6), ("rectUnion", 8), ("rectIntersection", 8),
        ("rectDivide", 5), ("transform", 12), ("transformConstruct", 3),
        ("transformConcat", 12), ("transformInvert", 6),
        ("transformRotate", 7), ("transformScale", 8), ("transformTranslate", 8),
        ("transformComponents", 6), ("transformDecompose", 6),
        ("pointApply", 8), ("sizeApply", 8), ("rectApply", 10),
    ]
    return operations.map { name, count in
        var values = name == "integerConstruct"
            ? (0..<count).map { _ in String(random.pick([-1000000, -3, 0, 7, 1000000])) }
            : random.numbers(count)
        if ["point", "size", "vector", "rect", "transform"].contains(name),
           random.pick([true, false]) {
            values = Array(values.prefix(count / 2)) + Array(values.prefix(count / 2))
        }
        if name == "rectContains", random.pick([true, false]) {
            // Identical rectangles and a point at their stored origin.
            values = Array(values.prefix(4)) + Array(values.prefix(4)) + Array(values.prefix(2))
        }
        if name == "transform", random.pick([true, false, false, false]) {
            values.replaceSubrange(0..<6, with: ["1", "0", "0", "1", "0", "0"])
        }
        return ["op": name, "values": values]
    }
}

// One drawing operation with its operands, from the stream of its caller.
private func shape(_ random: inout GeometryRandom, _ names: [String]) -> [String: Any] {
    let name = random.pick(names)
    func number() -> String { String(random.pick(Array(-100...100))) }
    func numbers(_ count: Int) -> [String] { (0..<count).map { _ in number() } }
    func twelfths(_ limit: Int) -> Int { random.pick(Array(-limit...limit)) }
    func radians(_ twelfths: Int) -> String { String(Double(twelfths) * Double.pi / 12) }
    func angle(_ limit: Int) -> String { radians(twelfths(limit)) }
    func transform() -> [String] {
        let matrices: [[Double]] = [
            [1, 0, 0, 1, 12, -7], [2, 0, 0, 0.5, 0, 0], [-1, 0, 0, 1, 0, 0], [0, 1, -1, 0, 5, 9],
            [0.8660254037844386, 0.5, -0.5, 0.8660254037844386, 3, 4], [1, 0, 0.5, 1, 0, 0],
        ]
        let identity: [Double] = [1, 0, 0, 1, 0, 0]
        return random.pick([identity, identity, identity, identity, identity, identity] + matrices).map { String($0) }
    }
    func radius() -> String { String(random.pick(Array(1...60))) }
    func extent() -> String { String(random.pick([-80, -35, -10, 5, 20, 45, 90])) }

    var values: [String]
    switch name {
    case "pathMove", "pathLine": values = numbers(2) + transform()
    case "pathQuad": values = numbers(4) + transform()
    case "pathCubic": values = numbers(6) + transform()
    case "pathRect": values = numbers(2) + [extent(), extent()] + transform()
    case "pathArc":
        let center = numbers(2), size = radius()
        let start = twelfths(24), end = twelfths(24)
        var clockwise = random.pick(["0", "1"])
        // The simulator ends the process (assertion start >= end) on a clockwise arc from
        // -5π/3 to π/3. No clockwise arc of whole turns upward from a start other than 0 is made.
        if start != 0 && end > start && (end - start) % 24 == 0 { clockwise = "0" }
        values = center + [size, radians(start), radians(end), clockwise] + transform()
    case "pathRelativeArc": values = numbers(2) + [radius(), angle(24), angle(24)] + transform()
    case "pathTangentArc":
        var a = random.pick(Array(-60...60))
        let b = random.pick(Array(-60...60))
        if a == 0 && b == 0 { a = 1 }
        // The second leg is turned by 45, 90 or 135 degrees, never along the first.
        let turned = random.pick([(-b, a), (b, -a), (a - b, a + b), (a + b, b - a), (-a - b, a - b), (b - a, -a - b)])
        values = [a, b, turned.0, turned.1].map { String($0) } + [radius()] + transform()
    case "pathTransform": values = transform()
    default: values = []
    }
    return ["op": name, "values": values]
}

// A path sequence has its own random stream, so the geometry operations of a
// seed do not depend on it. Every operation is usable without the others.
private func pathCase(_ seed: Int) -> [[String: Any]] {
    var random = GeometryRandom(state: UInt64(seed) ^ 0xA076_1D64_78BD_642F)

    func query() -> [String: Any] {
        ["op": "pathQuery", "values": (0..<12).map { _ in String(random.pick(Array(-70...70))) }]
    }

    let drawing = [
        "pathMove", "pathLine", "pathLine", "pathQuad", "pathCubic", "pathClose", "pathRect",
        "pathArc", "pathRelativeArc", "pathTangentArc", "pathTransform",
    ]
    var operations = [shape(&random, ["pathMove", "pathMove", "pathMove", "pathRect", "pathArc"])]
    for _ in 0..<random.pick([1, 2, 3]) { operations.append(shape(&random, drawing)) }
    if random.pick([true, false, false, false]) { operations.append(query()) }
    for _ in 0..<random.pick([1, 2, 3]) { operations.append(shape(&random, drawing)) }
    operations.append(query())
    return operations
}

// The set operations have their own stream too. They follow the path sequence:
// pathKeep sets its path aside as the first operand and the second is built.
private func setCase(_ seed: Int) -> [[String: Any]] {
    var random = GeometryRandom(state: UInt64(seed) ^ 0xE703_7ED1_A0B4_28DB)
    let chosen = (0..<2).map { _ in
        ["op": random.pick(["pathUnion", "pathIntersection", "pathSubtracting", "pathSymmetricDifference",
                            "pathNormalized", "pathIntersects", "pathComponents"]),
         "values": [random.pick(["0", "1"])]] as [String: Any]
    }
    var before: [[String: Any]] = [], after: [[String: Any]] = []
    for var operation in chosen {
        let name = operation["op"] as! String
        // What these give for a segment right after a close is not known (README, "Refusals and exclusions").
        if !["pathIntersects", "pathComponents"].contains(name) { operation["reopen"] = true }
        let unary = ["pathNormalized", "pathComponents"].contains(name)
        if unary && random.pick([true, false]) { before.append(operation) } else { after.append(operation) }
    }
    var second = [shape(&random, ["pathMove", "pathMove", "pathRect", "pathArc"])]
    for _ in 0..<random.pick([1, 2, 3]) {
        second.append(shape(&random, ["pathLine", "pathLine", "pathLine", "pathQuad", "pathCubic",
                                      "pathClose", "pathRect", "pathArc", "pathRelativeArc"]))
    }
    return before + [["op": "pathKeep", "values": [String]()]] + second + after
}

func probe_CoreGraphics_Fuzz_Generator(_ r: Recorder) {
    guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"],
          let attributes = try? FileManager.default.attributesOfItem(atPath: path),
          attributes[.type] as? FileAttributeType == .typeRegular,
          let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
          let request = try? JSONDecoder().decode(GeometrySeedRequest.self, from: data),
          request.fuzz == 1, request.module == "CoreGraphics",
          request.generate.start >= 0, request.generate.start <= 1 << 62,
          (1...1000).contains(request.generate.count) else {
        fatalError("NashiFuzz: unusable input: expected a CoreGraphics format 1 seed request in a regular file")
    }
    let range = request.generate
    r.record("fuzz", ["format": 1, "module": "CoreGraphics", "generated": range.count])
    for seed in range.start..<(range.start + range.count) {
        r.record("case s\(seed)", ["id": "s\(seed)", "ops": geometryCase(seed) + pathCase(seed) + setCase(seed)])
    }
}
