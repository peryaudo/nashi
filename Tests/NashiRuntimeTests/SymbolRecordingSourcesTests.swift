// SPDX-License-Identifier: Apache-2.0

// The symbol sizes under Sources/UIKit are held against the public goldens of the `table_*` probes
// they come from, in both directions, and the line between recorded sizes is held against
// docs/spec/UIKit/SymbolLookup.md. The test is here because nothing under Sources/ may refer to a
// golden. What a test app records, the drawn boxes and the sizes of names no probe asks, is held
// against its recording.

import Foundation
import XCTest

private let comparison = #"""
import Foundation

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
func layout(_ family: String) -> [(Double, Int, Int)]? {
    let weights = Array(1...9), scales = Array(1...3)
    func each(_ sizes: [Double], _ weights: [Int]) -> [(Double, Int, Int)] {
        sizes.flatMap { size in weights.flatMap { w in scales.map { (size, w, $0) } } }
    }
    switch family {
    case "table_default": return [(17, 4, 2)]
    case "table_point_17": return each([17], weights)
    case "table_point_100": return each([100], weights)
    case "table_style_sizes": return each([11, 12, 13, 15, 16, 20, 22, 28, 34], [4, 6, 7])
    case "table_integer_point": return (8...100).map { (Double($0), 4, 2) }
    default: return nil
    }
}
var golden: [String: [Double]] = [:], missing: Set<String> = [], names: Set<String> = []
var files = 0, problems: [String] = []
for file in try! FileManager.default.contentsOfDirectory(atPath: folder.path).sorted() where file.hasPrefix("table_") {
    // A golden of one family keys its records by the name; `table_thumb_sparkle` holds every family and
    // keys them by the family without `table_`, a space and the name.
    let keyed = file == "table_thumb_sparkle.json"
    let family = file.dropLast(5).split(separator: "_").dropLast().joined(separator: "_")
    guard file.hasSuffix(".json"), keyed || layout(family) != nil else {
        problems.append("not a table golden: \(file)")
        continue
    }
    files += 1
    let json = try! JSONSerialization.jsonObject(with: Data(contentsOf: folder.appendingPathComponent(file))) as! [String: Any]
    for record in json["records"] as! [[String: Any]] {
        let key = record["key"] as! String
        let parts = key.split(separator: " ").map(String.init)
        precondition(parts.count == (keyed ? 2 : 1), file)
        let name = parts[parts.count - 1]
        let rows = layout(keyed ? "table_" + parts[0] : family)!
        names.insert(name)
        var values = record["value"] as! [Any]
        if rows.count == 1 { values = [values] }
        precondition(values.count == rows.count, file)
        for ((size, weight, scale), value) in zip(rows, values) {
            let v = value as! [NSNumber]
            // A name without an image gives an empty row.
            if v.isEmpty { missing.insert(name); continue }
            precondition(v.count == 7, file)
            let entry = v.map { ($0.doubleValue * 3).rounded() }
            let key = "\(name) \(weight) \(scale) \(size)"
            if let other = golden.updateValue(entry, forKey: key), other != entry { problems.append("goldens differ: \(key)") }
        }
    }
}
var held: [String: [Double]] = [:]
for (name, text) in nashiSymbolSizes {
    if text.isEmpty {
        if !missing.contains(name) { problems.append("no golden answers nil: \(name)") }
        continue
    }
    let recording = SymbolRecording(text)
    for weight in 1...9 {
        for scale in 1...3 {
            for size in SymbolRecording.pointSizes(weight: weight, scale: scale) {
                let e = recording.entry(pointSize: size, weight: weight, scale: scale)!
                held["\(name) \(weight) \(scale) \(size)"] = [e.w, e.h, e.top, e.left, e.bottom, e.right, e.base]
            }
        }
    }
}
for key in Set(golden.keys).union(held.keys) where golden[key] != held[key] { problems.append("not as recorded: \(key)") }
if names != Set(nashiSymbolSizes.keys) { problems.append("names differ") }
print("files", files)
print("names", names.count, "nil", missing.count, "entries", held.count)
print(problems.sorted().prefix(5).joined(separator: "; "))

let commonFolder = URL(fileURLWithPath: CommandLine.arguments[2])
let partNames = ["point_17", "point_100", "style_sizes", "integer_point"]
var common: [String: String] = [:]
for batch in 0..<4 {
    let file = commonFolder.appendingPathComponent("sizes_batch_\(batch).json")
    let json = try! JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
    for record in json["records"] as! [[String: Any]] {
        let key = record["key"] as! String
        precondition(common.updateValue(record["value"] as! String, forKey: key) == nil, "duplicate: \(key)")
    }
}
var commonProblems: [String] = []
for (name, text) in nashiSymbolSizesCommon {
    let parts = text.split(separator: "|", omittingEmptySubsequences: false)
    precondition(parts.count == partNames.count, name)
    for (part, value) in zip(partNames, parts) {
        let key = "\(part) \(name)"
        if common.removeValue(forKey: key) != String(value) { commonProblems.append("not as recorded: \(key)") }
    }
}
commonProblems.append(contentsOf: common.keys.map { "missing from source: \($0)" })
print("common names", nashiSymbolSizesCommon.count)
print(commonProblems.sorted().prefix(5).joined(separator: "; "))

// The line outside the domain: entries are width, height, top, left, bottom, right and baseline.
func text(_ e: SymbolEntry) -> String { "\([e.w, e.h, e.top, e.left, e.bottom, e.right, e.base].map { Int($0) })" }
// Part k, entry i holds the width 1000 k + i and the top inset 10 k - i.
let made = SymbolRecording([27, 27, 81, 93].enumerated().map { part, count in
    (0..<count).map { "\(1000 * part + $0) 6 \(10 * part - $0) 0 0 0 1" }.joined(separator: ",")
}.joined(separator: "|"))
// Between 8 and 9 points, regular medium: entries 0 and 1 of the whole points.
print("between", text(made.values(pointSize: 8.5, weight: 4, scale: 2)))
// Between 17 and 100 under thin medium, which has no other size: entries 4 and 1004.
print("sparse", text(made.values(pointSize: 58.5, weight: 2, scale: 2)))
// Beyond 100, on the line from 17 to 100.
print("above", text(made.values(pointSize: 183, weight: 2, scale: 2)))
// Below 17, extended; the width stays at least 0.
print("below", text(made.values(pointSize: 1, weight: 2, scale: 2)))
let huge = made.values(pointSize: 1.7976931348623157e308, weight: 4, scale: 2)
print("huge", huge.w.isFinite && huge.w >= 0 && huge.top.isFinite)
"""#

private let boxComparison = #"""
import Foundation

func recordedLines(_ path: String) -> [String] {
    let json = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: path)))
    return (json as! [String: Any])["lines"] as! [String]
}
var boxes: [String: String] = [:], sizes: [String: [String]] = [:]
for line in recordedLines(CommandLine.arguments[1]) {
    let fields = line.split(separator: " ").map(String.init)
    if fields[0] == "box", nashiSymbolSizes[fields[1]] ?? nashiSymbolSizesFromApps[fields[1]] != nil,
       fields.dropFirst(2).allSatisfy({ $0.contains(":") }) {
        let value = fields.dropFirst(2).map { $0.split(separator: ":")[1].replacingOccurrences(of: ",", with: " ") }
        precondition(boxes.updateValue(value.joined(separator: ","), forKey: fields[1]) == nil, line)
    }
    // A size line holds commas between entries and spaces within them.
    if fields[0] == "size" {
        let text = line.split(separator: " ", maxSplits: 3)[3]
        precondition(Int(fields[2]) == sizes[fields[1], default: []].count, line)
        sizes[fields[1], default: []].append(String(text))
    }
}
var commonBoxes: [String: String] = [:]
for line in recordedLines(CommandLine.arguments[2]) {
    let fields = line.split(separator: " ").map(String.init)
    guard fields[0] == "box", nashiSymbolSizesCommon[fields[1]] != nil,
          fields.dropFirst(2).allSatisfy({ $0.contains(":") }) else { continue }
    let value = fields.dropFirst(2).map { $0.split(separator: ":")[1].replacingOccurrences(of: ",", with: " ") }
    precondition(commonBoxes.updateValue(value.joined(separator: ","), forKey: fields[1]) == nil, line)
}
boxes.merge(commonBoxes) { earlier, _ in earlier }
var problems = Set(boxes.keys).union(nashiSymbolBoxes.keys).filter { boxes[$0] != nashiSymbolBoxes[$0] }
    .map { "box not as recorded: \($0)" }
var parts = 0
for (name, text) in nashiSymbolSizesFromApps {
    if nashiSymbolSizes[name] != nil { problems.append("in both: \(name)") }
    if sizes[name]?.joined(separator: "|") != text { problems.append("sizes not as recorded: \(name)") }
    parts += sizes[name]?.count ?? 0
}
print("names", boxes.count, "sizes", nashiSymbolSizesFromApps.count, "parts", parts)
print(problems.sorted().prefix(5).joined(separator: "; "))
"""#

final class SymbolRecordingSourcesTests: XCTestCase {
    func testTheRecordingsAreThoseOfTheirProbes() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<3 { root.deleteLastPathComponent() }
        let scratch = FileManager.default.temporaryDirectory
            .appendingPathComponent("nashi-symbol-recordings-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: scratch) }
        let main = scratch.appendingPathComponent("main.swift")
        try comparison.write(to: main, atomically: false, encoding: .utf8)
        let program = scratch.appendingPathComponent("compare").path
        let sources = ["SymbolSizeRule.swift", "SymbolSizeData.swift", "SymbolAppSizeData.swift", "SymbolCommonSizeData.swift"]
            .map { root.appendingPathComponent("Sources/UIKit/\($0)").path }
        _ = try run(["/usr/bin/env", "swiftc", "-o", program, main.path] + sources, in: scratch)
        let goldens = root.appendingPathComponent("conformance/goldens/UIKit/SymbolLookup").path
        let commonGoldens = root.appendingPathComponent("conformance/goldens/UIKit/CommonSymbols").path
        XCTAssertEqual(try run([program, goldens, commonGoldens], in: scratch), """
            files 308
            names 636 nil 2 entries 137578

            common names 311

            between [3001, 6, 30, 0, 0, 0, 1]
            sparse [504, 6, 1, 0, 0, 0, 1]
            above [2004, 6, 16, 0, 0, 0, 1]
            below [0, 6, -6, 0, 0, 0, 1]
            huge true

            """)
    }

    func testTheBoxesAndTheAppSizesAreThoseOfTheAppRecording() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<3 { root.deleteLastPathComponent() }
        let scratch = FileManager.default.temporaryDirectory
            .appendingPathComponent("nashi-symbol-boxes-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: scratch) }
        let main = scratch.appendingPathComponent("main.swift")
        try boxComparison.write(to: main, atomically: false, encoding: .utf8)
        let program = scratch.appendingPathComponent("compare").path
        let sources = ["SymbolSizeData.swift", "SymbolAppSizeData.swift", "SymbolBoxData.swift", "SymbolCommonSizeData.swift"]
            .map { root.appendingPathComponent("Sources/UIKit/\($0)").path }
        _ = try run(["/usr/bin/env", "swiftc", "-o", program, main.path] + sources, in: scratch)
        let recording = root.appendingPathComponent("Tests/SymbolExtentApp/recorded-launch.json").path
        let commonRecording = root.appendingPathComponent("Tests/CommonSymbolsApp/recorded-launch.json").path
        XCTAssertEqual(try run([program, recording, commonRecording], in: scratch), """
            names 946 sizes 1 parts 4


            """)
    }

    private struct Failed: Error, CustomStringConvertible {
        var description: String
    }

    /// Runs a command that has to succeed and returns what it prints; it writes to files, so that no
    /// amount of output blocks it.
    private func run(_ command: [String], in scratch: URL) throws -> String {
        let files = ["output", "errors"].map { scratch.appendingPathComponent($0) }
        let handles = try files.map { file in
            guard FileManager.default.createFile(atPath: file.path, contents: nil) else {
                throw Failed(description: "cannot create \(file.path)")
            }
            return try FileHandle(forWritingTo: file)
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: command[0])
        process.arguments = Array(command.dropFirst())
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = handles[0]
        process.standardError = handles[1]
        try process.run()
        process.waitUntilExit()
        for handle in handles { try handle.close() }
        let text = try files.map { try String(contentsOf: $0, encoding: .utf8) }
        guard process.terminationStatus == 0, process.terminationReason == .exit else {
            throw Failed(description: "\(command.joined(separator: " ")) ended with status \(process.terminationStatus):\n\(text.joined())")
        }
        return text[0]
    }
}
