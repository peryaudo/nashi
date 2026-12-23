// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct LineSeedRequest: Decodable {
    struct Seeds: Decodable {
        let start: Int
        let count: Int
    }
    let fuzz: Int
    let module: String
    let generate: Seeds
}

private struct LineRandom {
    var state: UInt64

    mutating func below(_ bound: Int) -> Int {
        state &+= 0x9E37_79B9_7F4A_7C15
        var bits = state
        bits = (bits ^ (bits >> 30)) &* 0xBF58_476D_1CE4_E5B9
        bits = (bits ^ (bits >> 27)) &* 0x94D0_49BB_1331_11EB
        bits ^= bits >> 31
        return Int(bits % UInt64(bound))
    }

    mutating func pick<T>(_ choices: [T]) -> T { choices[below(choices.count)] }
}

private let fonts = ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular", "BIZUDGothic-Bold"]

private let words = [
    "a", "i", "l", "m", "W", "T", "o", "A", "V", "AV", "To", "fi", "the", "quick", "Text", "lines", "12", "3.5",
    "0", ".", ",", "-", "(", ")", "!", "?", "\"", "'", "/", ":", "\u{E9}", "\u{FC}", "\u{2013}", "\u{2014}",
    "\u{2018}", "\u{2019}", "\u{201C}", "\u{201D}", "\u{2026}",
]
// A base with a mark is one piece, so a mark always stands on its letter.
private let latinMarked = ["e\u{301}", "a\u{300}", "o\u{302}", "n\u{303}", "u\u{308}", "q\u{301}"]
private let liberationMarked = ["a\u{30A}", "c\u{327}"]
private let japaneseMarked = ["\u{304B}\u{3099}", "\u{30CF}\u{309A}", "\u{304B}\u{309A}"]
private let wide = [
    "\u{3042}", "\u{3044}", "\u{3046}", "\u{304B}", "\u{304D}", "\u{3057}", "\u{3066}", "\u{306E}", "\u{3063}",
    "\u{30A2}", "\u{30A4}", "\u{30B9}", "\u{30C8}", "\u{30FC}", "\u{65E5}", "\u{672C}", "\u{8A9E}", "\u{6F22}",
    "\u{5B57}", "\u{3001}", "\u{3002}", "\u{300C}", "\u{300D}", "\u{FF08}", "\u{FF09}", "\u{FF01}", "\u{FF1F}",
    "\u{FF21}", "\u{FF41}", "\u{FF10}", "\u{FF11}", "\u{3005}", "\u{30FB}",
]
private let breaks = ["\n", "\r\n", "\r", "\u{2028}", "\u{2029}"]

private func lineCase(_ seed: Int) -> [[String: Any]] {
    var random = LineRandom(state: UInt64(seed))
    // One case in five takes a size, a width or a text at the edge of what is measured.
    let boundary = random.below(5) == 0
    let font = random.pick(fonts)
    let japanese = font.hasPrefix("BIZ")
    let size = boundary
        ? random.pick(["0", "-12", "0.5", "1", "200", "1000"])
        : random.pick(["8", "10", "12", "13", "14", "16", "17", "20", "24", "32", "48", "13.5"])
    var ops: [[String: Any]] = [["op": "font", "name": font, "size": size]]
    let count = boundary ? random.pick([0, 1, 2, 40]) : 1 + random.below(16)
    let onlyBlank = boundary && random.below(4) == 0
    let spaces = japanese ? [" ", " ", " ", "  ", "\u{A0}", "\u{3000}"] : [" ", " ", " ", "  ", "\u{A0}"]
    // Half the texts keep their blanks apart, so that a middle cut with a token is measured.
    let apart = random.below(2) == 0
    var blank = false
    for _ in 0..<count {
        let kind = onlyBlank ? 8 + random.below(2) : random.below(10)
        let piece: String
        switch kind {
        case 0...3: piece = random.pick(words)
        case 4: piece = japanese ? random.pick(wide) : random.pick(words)
        case 5: piece = japanese ? random.pick(wide) : random.pick(words)
        case 6:
            piece = random.pick(latinMarked + (japanese ? japaneseMarked : liberationMarked))
        case 7, 8: piece = random.pick(spaces)
        default: piece = random.below(3) == 0 || onlyBlank ? random.pick(breaks) : random.pick(spaces)
        }
        let isBlank = piece.unicodeScalars.allSatisfy { $0.properties.isWhitespace }
        if apart && isBlank && (blank || piece.unicodeScalars.count > 1) { continue }
        blank = isBlank
        ops.append(["op": "append", "text": piece])
    }
    if apart && blank { ops.append(["op": "append", "text": "a"]) }
    let points = Double(size) ?? 12
    let em = points > 0 ? points : 12
    let width = boundary
        ? random.pick(["0", "-1", "0.001", "1", "1000000"])
        : String((em * Double(1 + random.below(40)) / 4 * 100).rounded() / 100)
    ops.append(["op": "width", "value": width])
    ops.append(["op": "metrics"])
    ops.append(["op": "line"])
    ops.append(["op": "carets"])
    for _ in 0..<3 {
        let fraction = boundary
            ? random.pick(["-1", "0", "0.001", "0.997", "1.003", "2"])
            : String(Double(5 + random.below(90)) / 100)
        ops.append(["op": "truncate", "type": random.below(3), "token": random.pick(["\u{2026}", "\u{2026}", "..", ""]),
                    "fraction": fraction])
    }
    let height = boundary ? random.pick(["0", "1", "20", "100"]) : "10000"
    ops.append(["op": "frame", "height": height])
    ops.append(["op": "suggest", "height": height])
    return ops
}

func probe_CoreText_Fuzz_Generator(_ r: Recorder) {
    guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"],
          let attributes = try? FileManager.default.attributesOfItem(atPath: path),
          attributes[.type] as? FileAttributeType == .typeRegular,
          let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
          let request = try? JSONDecoder().decode(LineSeedRequest.self, from: data),
          request.fuzz == 1, request.module == "CoreText",
          request.generate.start >= 0, request.generate.start <= 1 << 62,
          (1...1000).contains(request.generate.count) else {
        fatalError("NashiFuzz: unusable input: expected a CoreText format 1 seed request in a regular file")
    }
    let range = request.generate
    r.record("fuzz", ["format": 1, "module": "CoreText", "generated": range.count])
    for seed in range.start..<(range.start + range.count) {
        r.record("case s\(seed)", ["id": "s\(seed)", "ops": lineCase(seed)])
    }
}
