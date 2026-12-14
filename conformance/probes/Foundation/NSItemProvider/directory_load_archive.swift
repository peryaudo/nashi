// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ResultBox<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var result: Value?

    func set(_ value: Value) {
        lock.lock()
        defer { lock.unlock() }
        result = value
    }

    func get() -> Value? {
        lock.lock()
        defer { lock.unlock() }
        return result
    }
}

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

private enum ArchiveError: Error {
    case invalid, unsupported
}

// Decode only the small, single-disk ZIP archives used by this fixture.
private struct ZIP {
    let bytes: [UInt8]

    func number(at index: Int, count: Int) throws -> Int {
        guard index >= 0, index + count <= bytes.count else { throw ArchiveError.invalid }
        return (0..<count).reduce(0) { $0 | (Int(bytes[index + $1]) << (8 * $1)) }
    }

    func entries() throws -> [(String, [UInt8])] {
        guard bytes.count >= 22, bytes.count <= 8192 else { throw ArchiveError.invalid }
        var end = bytes.count - 22
        while try number(at: end, count: 4) != 0x06054b50 { end -= 1 }
        let count = try number(at: end + 10, count: 2)
        guard count <= 16 else { throw ArchiveError.unsupported }
        var entry = try number(at: end + 16, count: 4)
        var result: [(String, [UInt8])] = []
        for _ in 0..<count {
            guard try number(at: entry, count: 4) == 0x02014b50 else { throw ArchiveError.invalid }
            let method = try number(at: entry + 10, count: 2)
            let packed = try number(at: entry + 20, count: 4)
            let size = try number(at: entry + 24, count: 4)
            let nameLength = try number(at: entry + 28, count: 2)
            let extraLength = try number(at: entry + 30, count: 2)
            let commentLength = try number(at: entry + 32, count: 2)
            let local = try number(at: entry + 42, count: 4)
            guard entry + 46 + nameLength <= bytes.count, nameLength <= 256, size <= 256,
                  try number(at: local, count: 4) == 0x04034b50 else { throw ArchiveError.invalid }
            let name = String(decoding: bytes[(entry + 46)..<(entry + 46 + nameLength)], as: UTF8.self)
            let start = local + 30 + (try number(at: local + 26, count: 2)) + (try number(at: local + 28, count: 2))
            guard start + packed <= bytes.count else { throw ArchiveError.invalid }
            let payload = Array(bytes[start..<(start + packed)])
            let data: [UInt8]
            switch method {
            case 0: data = payload
            case 8:
                var reader = Deflate(bytes: payload)
                data = try reader.decode(limit: size)
            default: throw ArchiveError.unsupported
            }
            guard data.count == size else { throw ArchiveError.invalid }
            result.append((name, data))
            entry += 46 + nameLength + extraLength + commentLength
        }
        return result.sorted { $0.0 < $1.0 }
    }
}

private struct Deflate {
    let bytes: [UInt8]
    var position = 0

    mutating func bits(_ count: Int) throws -> Int {
        guard position + count <= bytes.count * 8 else { throw ArchiveError.invalid }
        var value = 0
        for offset in 0..<count {
            value |= Int((bytes[position / 8] >> (position % 8)) & 1) << offset
            position += 1
        }
        return value
    }

    private func codes(_ lengths: [Int]) -> [Int: Int] {
        var table: [Int: Int] = [:]
        var code = 0
        for length in 1...15 {
            code <<= 1
            for (symbol, width) in lengths.enumerated() where width == length {
                table[(1 << length) | code] = symbol
                code += 1
            }
        }
        return table
    }

    private mutating func symbol(_ table: [Int: Int]) throws -> Int {
        var code = 1
        for _ in 1...15 {
            code = (code << 1) | (try bits(1))
            if let symbol = table[code] { return symbol }
        }
        throw ArchiveError.invalid
    }

    private mutating func dynamicCodes() throws -> ([Int: Int], [Int: Int]) {
        let literals = try bits(5) + 257
        let distances = try bits(5) + 1
        let count = try bits(4) + 4
        let order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]
        var widths = Array(repeating: 0, count: 19)
        for slot in order.prefix(count) { widths[slot] = try bits(3) }
        let table = codes(widths)
        var lengths: [Int] = []
        while lengths.count < literals + distances {
            let value = try symbol(table)
            switch value {
            case 0...15: lengths.append(value)
            case 16:
                guard let last = lengths.last else { throw ArchiveError.invalid }
                lengths += Array(repeating: last, count: try bits(2) + 3)
            case 17: lengths += Array(repeating: 0, count: try bits(3) + 3)
            case 18: lengths += Array(repeating: 0, count: try bits(7) + 11)
            default: throw ArchiveError.invalid
            }
        }
        guard lengths.count == literals + distances else { throw ArchiveError.invalid }
        return (codes(Array(lengths.prefix(literals))), codes(Array(lengths.suffix(distances))))
    }

    mutating func decode(limit: Int) throws -> [UInt8] {
        var result: [UInt8] = []
        var final = false
        while !final {
            final = try bits(1) == 1
            let kind = try bits(2)
            if kind == 0 {
                position = (position + 7) & ~7
                let count = try bits(16)
                guard try bits(16) == (count ^ 0xffff), count <= limit - result.count else {
                    throw ArchiveError.invalid
                }
                for _ in 0..<count { result.append(UInt8(try bits(8))) }
                continue
            }
            let tables: ([Int: Int], [Int: Int])
            switch kind {
            case 1:
                let lengths = (0..<288).map { $0 < 144 ? 8 : $0 < 256 ? 9 : $0 < 280 ? 7 : 8 }
                tables = (codes(lengths), codes(Array(repeating: 5, count: 32)))
            case 2: tables = try dynamicCodes()
            default: throw ArchiveError.invalid
            }
            while true {
                let value = try symbol(tables.0)
                if value == 256 { break }
                guard result.count < limit, value <= 285 else { throw ArchiveError.invalid }
                if value < 256 {
                    result.append(UInt8(value))
                    continue
                }
                let index = value - 257
                let width = max(0, (index - 4) / 4)
                let count: Int
                if index == 28 {
                    count = 258
                } else if index < 8 {
                    count = index + 3
                } else {
                    count = 3 + ((4 + index % 4) << width) + (try bits(width))
                }
                let slot = try symbol(tables.1)
                guard slot < 30 else { throw ArchiveError.invalid }
                let distanceWidth = max(0, slot / 2 - 1)
                let distance = slot < 4 ? slot + 1 :
                    1 + ((2 + slot % 2) << distanceWidth) + (try bits(distanceWidth))
                guard distance <= result.count, count <= limit - result.count else { throw ArchiveError.invalid }
                for _ in 0..<count { result.append(result[result.count - distance]) }
            }
        }
        return result
    }
}

func probe_Foundation_NSItemProvider_directory_load_archive(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent("nashi-itemprovider-archive")
    try? fm.removeItem(at: root)
    defer { try? fm.removeItem(at: root) }
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    try! Data([65]).write(to: root.appendingPathComponent("one.txt"))
    try! Data([66, 0, 67]).write(to: root.appendingPathComponent("two.bin"))
    guard let provider = NSItemProvider(contentsOf: root) else {
        r.record("provider", false)
        return
    }
    r.record("provider", true)
    let types = provider.registeredTypeIdentifiers
    r.record("identifiers", types)
    guard let type = types.first else { return }
    let bytes = ResultBox<Data>()
    let completion = ResultBox<[String?]>()
    _ = provider.loadDataRepresentation(forTypeIdentifier: type) { data, error in
        if let data { bytes.set(data) }
        completion.set(errorFields(error))
    }
    _ = ProbeRunLoop.run(until: { completion.get() != nil }, timeout: 0.4)
    r.record("load_error", completion.get())
    guard let data = bytes.get() else { return }
    guard data.count <= 8192, let entries = try? ZIP(bytes: Array(data)).entries() else {
        r.record("archive_decoded", false)
        return
    }
    r.record("archive_decoded", true)
    r.record("names", entries.map { $0.0 })
    r.record("bytes", entries.map { $0.1.map(Int.init) })
}
