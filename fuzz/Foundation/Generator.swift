// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct FoundationFuzzRequest: Decodable {
    struct Seeds: Decodable {
        let start: Int
        let count: Int
    }

    let fuzz: Int
    let module: String
    let generate: Seeds
}

private struct FoundationFuzzRandom {
    var state: UInt64

    // SplitMix64, as used by the Combine generator.
    mutating func pick<T>(_ choices: [T]) -> T {
        state &+= 0x9E37_79B9_7F4A_7C15
        var bits = state
        bits = (bits ^ (bits >> 30)) &* 0xBF58_476D_1CE4_E5B9
        bits = (bits ^ (bits >> 27)) &* 0x94D0_49BB_1331_11EB
        bits ^= bits >> 31
        return choices[Int(bits % UInt64(choices.count))]
    }
}

private func foundationFuzzCase(_ seed: Int) -> [[String: Any]] {
    var random = FoundationFuzzRandom(state: UInt64(seed))
    let words = ["a", "ba", "é", "e\u{301}", "😀", "中", "A", "ß"]
    let keys = ["label", "other"]
    var ops: [[String: Any]] = [
        ["op": "arrayAdd", "text": random.pick(words)], ["op": "arrayGet", "index": 0],
        ["op": "stringSet", "text": random.pick(words)], ["op": "stringUnit", "index": 0],
    ]
    for _ in 0..<random.pick([2, 3, 4, 5]) {
        let word = random.pick(words)
        let key = random.pick(keys)
        let id = random.pick([0, 1])
        ops += [
            ["op": random.pick(["arrayAdd", "arrayRemove", "arrayFind"]), "text": word],
            ["op": random.pick(["dictSet", "dictRemove", "dictGet"]), "key": key, "text": word],
            ["op": random.pick(["stringSet", "stringAppend", "stringFind"]), "text": word],
            ["op": "observe", "key": key, "id": id, "initial": random.pick([true, false]),
             "prior": random.pick([true, false])],
            ["op": "kvcSet", "key": random.pick(keys), "text": word],
            ["op": "kvcGet", "key": key],
        ]
        if random.pick([true, false]) {
            ops.append(["op": "unobserve", "key": key, "id": id])
        }
    }
    if seed % 5 == 4 {
        let edge: [String: Any] = random.pick([
            ["op": "arrayFind", "text": ""],
            ["op": "stringFind", "text": ""],
            ["op": "kvcSet", "key": random.pick(keys), "text": JSONValue.null],
            ["op": "arrayGet", "index": random.pick([-1, Int.max])],
            ["op": "stringUnit", "index": random.pick([-1, Int.max])],
        ])
        ops.insert(edge, at: random.pick(Array(0...ops.count)))
    }
    // Append independent experiments so legacy operation sequences and boundary
    // placement keep their original random stream.
    let mixed: [Any] = [
        random.pick(words), random.pick([-3, 0, 7]), random.pick([0.5, 2.25, -1.5]),
        JSONValue.null, [random.pick(words), 2, JSONValue.null] as [Any],
        ["nested": [random.pick(words), 3] as [Any]], random.pick(words),
    ]
    let items = mixed.map { _ in random.pick(mixed) } + mixed
    let offset = random.pick(Array(0...8))
    let length = random.pick(Array(0...5))
    for name in [
        random.pick(["arrayRange", "arrayReplace", "arrayEnumerate", "arraySort", "arrayCopy"]),
        random.pick(["dictionaryReplace", "dictionaryEnumerate", "dictionarySort", "dictionaryCopy"]),
        random.pick(["setReplace", "setEnumerate", "setCopy"]),
        random.pick(["orderedRange", "orderedReplace", "orderedEnumerate", "orderedSort", "orderedCopy"]),
        random.pick(["indexRange", "indexReplace", "indexEnumerate", "indexCopy"]),
    ] {
        ops.append(["op": name, "items": items, "offset": offset, "length": length, "operand": "replacement-" + random.pick(words)])
    }
    ops.append([
        "op": random.pick(["stringRange", "stringReplace", "stringCompare", "stringCase", "stringComponents", "stringEnumerate"]),
        "text": random.pick(words) + random.pick(["-a", " 2", "10", ""]), "operand": random.pick(words),
        "offset": offset, "length": length, "option": random.pick([0, 1, 2]),
    ])
    let numericValues: [Any] = [-7, 0, 15, -2.5, 0.5, 8.25]
    let numbers = [random.pick(numericValues), random.pick(numericValues)]
    ops.append(["op": random.pick(["numberConvert", "numberCompare"]), "items": numbers])
    ops.append(["op": random.pick(["decimalConvert", "decimalCompare", "decimalArithmetic"]),
                "text": random.pick(["-7.25", "0", "15.5", "123456.125"]),
                "operand": random.pick(["0.5", "2", "-4", "8"])])
    ops.append(["op": "kvcOperators", "text": "name:" + random.pick(words),
                "items": [random.pick([-8, -2, 0, 4]), random.pick([-4, 0, 2, 8])]])
    ops.append(["op": "kvcNilScalar"])
    for name in ["kvcPath", "kvcUndefined", "kvoPath", "kvoDependent", "kvoArrayProxy", "kvoSetProxy"] {
        ops.append(["op": name, "text": random.pick(words),
                    "initial": random.pick([true, false]), "prior": random.pick([true, false])])
    }
    return ops
}

private func foundationFuzzSeedRequest() -> FoundationFuzzRequest {
    guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"] else {
        fatalError("NashiFuzz: unusable input: NASHI_PROBE_INPUT is missing")
    }
    do {
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        guard attributes[.type] as? FileAttributeType == .typeRegular else {
            fatalError("NashiFuzz: unusable input: NASHI_PROBE_INPUT must name a regular file")
        }
        return try JSONDecoder().decode(FoundationFuzzRequest.self, from: Data(contentsOf: URL(fileURLWithPath: path)))
    } catch {
        fatalError("NashiFuzz: unusable input: cannot read or decode seed request: \(error)")
    }
}

func probe_Foundation_Fuzz_Generator(_ r: Recorder) {
    let request = foundationFuzzSeedRequest()
    let range = request.generate
    guard request.fuzz == 1, request.module == "Foundation",
          range.start >= 0, range.start <= 1 << 62, (1...1000).contains(range.count) else {
        fatalError("NashiFuzz: unusable input: expected a Foundation format 1 seed request")
    }
    r.record("fuzz", ["format": 1, "module": "Foundation", "generated": range.count])
    for seed in range.start..<(range.start + range.count) {
        r.record("case s\(seed)", ["id": "s\(seed)", "ops": foundationFuzzCase(seed)])
    }
}
