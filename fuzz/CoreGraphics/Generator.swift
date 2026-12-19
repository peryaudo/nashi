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
        r.record("case s\(seed)", ["id": "s\(seed)", "ops": geometryCase(seed)])
    }
}
