// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_header_case_add_sixteen(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.addValue("a", forHTTPHeaderField: "X-Key")
    m.addValue("b", forHTTPHeaderField: "x-key")
    m.addValue("c", forHTTPHeaderField: "X-KEY")
    m.addValue("d", forHTTPHeaderField: "x-Key")
    m.addValue("e", forHTTPHeaderField: "X-kEy")
    indirect enum Value {
        case leaf(String)
        case uid(Int)
        case array([Value])
        case dict([String: Value])
    }
    func parse(_ data: Data) -> (top: [String: Value], objects: [Value])? {
        let b = Array(data)
        guard b.count > 40, b.starts(with: Array("bplist00".utf8)) else { return nil }
        func number(_ at: Int, _ width: Int) -> UInt64 {
            b[at..<at + width].reduce(0) { $0 << 8 | UInt64($1) }
        }
        let offsetWidth = Int(b[b.count - 26]), refWidth = Int(b[b.count - 25])
        let rootRef = Int(number(b.count - 16, 8)), table = Int(number(b.count - 8, 8))
        func object(_ index: Int, _ depth: Int) -> Value {
            if depth > 12 { return .leaf("deep") }
            var at = Int(number(table + index * offsetWidth, offsetWidth))
            let marker = b[at], kind = marker >> 4, low = Int(marker & 0x0F)
            at += 1
            switch marker {
            case 0x00: return .leaf("null")
            case 0x08: return .leaf("bool:false")
            case 0x09: return .leaf("bool:true")
            case 0x22: return .leaf("real32:\((Double(Float(bitPattern: UInt32(number(at, 4)))) * 1e6).rounded() / 1e6)")
            case 0x23: return .leaf("real64:\((Double(bitPattern: number(at, 8)) * 1e6).rounded() / 1e6)")
            default: break
            }
            if kind == 1 { return .leaf("int:\(Int64(bitPattern: number(at + max(0, (1 << low) - 8), min(8, 1 << low))))") }
            if kind == 8 { return .uid(Int(number(at, low + 1))) }
            var count = low
            if low == 0x0F {
                let width = 1 << Int(b[at] & 0x0F)
                count = Int(number(at + 1, width))
                at += 1 + width
            }
            func child(_ i: Int) -> Value { object(Int(number(at + i * refWidth, refWidth)), depth + 1) }
            switch kind {
            case 0x4: return .leaf("data:" + Data(b[at..<at + count]).base64EncodedString())
            case 0x5: return .leaf("string:" + String(decoding: b[at..<at + count], as: UTF8.self))
            case 0x6:
                let units = (0..<count).map { UInt16(number(at + 2 * $0, 2)) }
                return .leaf("string:" + String(decoding: units, as: UTF16.self))
            case 0xA: return .array((0..<count).map { child($0) })
            case 0xD:
                var entries: [String: Value] = [:]
                for i in 0..<count {
                    guard case .leaf(let key) = child(i), key.hasPrefix("string:") else { continue }
                    entries[String(key.dropFirst(7))] = child(count + i)
                }
                return .dict(entries)
            default: return .leaf("marker:\(marker)")
            }
        }
        guard case .dict(let archive) = object(rootRef, 0),
              case .array(let objects)? = archive["$objects"],
              case .dict(let top)? = archive["$top"] else { return nil }
        return (top, objects)
    }
    // The header payload is a string: two CR LF pairs, then a base64 property list.
    func headerPayload(_ s: String) -> [String: String]? {
        let raw = Array(s.utf8)
        let lead = Array("string:".utf8) + [13, 10, 13, 10]
        guard raw.starts(with: lead),
              let data = Data(base64Encoded: String(decoding: raw.dropFirst(lead.count), as: UTF8.self),
                              options: .ignoreUnknownCharacters),
              let list = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let headers = list as? [String: Any] else { return nil }
        return headers.mapValues { value in
            if let values = value as? [String] { return "[" + values.joined(separator: "|") + "]" }
            return (value as? String) ?? "other"
        }
    }
    // The other eleven casings of the name; the views are read after each one.
    let later = ["x-KEY", "X-keY", "x-keY", "X-kEY", "x-kEY", "X-key",
                 "x-kEy", "X-KEy", "x-KEy", "X-KeY", "x-KeY"]
    var seen: [String: [String]] = [:]
    func note(_ key: String, _ entries: [String: String]) {
        let names = entries.keys.sorted()
        seen[key + "Keys", default: []].append(names.joined(separator: "|"))
        seen[key + "Values", default: []].append(names.map { entries[$0]! }.joined(separator: "|"))
    }
    for (name, value) in zip(later, ["f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p"]) {
        m.addValue(value, forHTTPHeaderField: name)
        note("public", m.allHTTPHeaderFields ?? [:])
        for secure in [false, true] {
            let tag = secure ? "secure" : "plain"
            guard let data = try? NSKeyedArchiver.archivedData(withRootObject: m, requiringSecureCoding: secure),
                  let archive = parse(data) else {
                seen[tag + "_failed", default: []].append(name)
                continue
            }
            func entry(_ v: Value) -> Value {
                if case .uid(let n) = v, n < archive.objects.count { return archive.objects[n] }
                return v
            }
            func leaf(_ v: Value) -> String {
                if case .leaf(let s) = entry(v) { return s }
                return "other"
            }
            for object in archive.objects {
                guard case .dict(let d) = object, case .array(let keys)? = d["NS.keys"],
                      case .array(let values)? = d["NS.objects"] else { continue }
                var outer: [String: String] = [:]
                var payload: [String: String] = [:]
                for (k, v) in zip(keys, values) {
                    let key = String(leaf(k).dropFirst(7))
                    if key == "__hhaa__" {
                        payload = headerPayload(leaf(v)) ?? [:]
                    } else {
                        outer[key] = String(leaf(v).dropFirst(7))
                    }
                }
                note(tag + "_outer", outer)
                note(tag + "_payload", payload)
            }
        }
    }
    for key in seen.keys.sorted() {
        r.record(key, seen[key]!)
    }
}
