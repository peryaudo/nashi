// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_header_case_matched_other(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/a")!)
    m.setValue("1", forHTTPHeaderField: "Content-Type")
    m.addValue("2", forHTTPHeaderField: "content-TYPE")
    m.setValue("t", forHTTPHeaderField: "x-trace-id")
    m.httpBody = Data("payload".utf8)
    indirect enum Value {
        case leaf(String)
        case uid(Int)
        case array([Value])
        case dict([String: Value])
    }
    func parseBinary(_ data: Data) -> (top: [String: Value], objects: [Value])? {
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
    // Reads the XML text itself, so that the references stay visible as CF$UID dictionaries.
    func parseXML(_ data: Data) -> (top: [String: Value], objects: [Value])? {
        let bytes = Array(data)
        var at = 0
        func text(_ slice: ArraySlice<UInt8>) -> String {
            var s = String(decoding: slice, as: UTF8.self)
            for (entity, plain) in [("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&apos;", "'"),
                                    ("&#13;", "\r"), ("&#10;", "\n"), ("&amp;", "&")] {
                s = s.replacingOccurrences(of: entity, with: plain, options: .literal)
            }
            return s
        }
        func nextTag() -> String? {
            while at < bytes.count, bytes[at] != UInt8(ascii: "<") { at += 1 }
            guard at < bytes.count else { return nil }
            at += 1
            let start = at
            while at < bytes.count, bytes[at] != UInt8(ascii: ">") { at += 1 }
            let tag = String(decoding: bytes[start..<at], as: UTF8.self)
            at += 1
            return tag
        }
        func content() -> String {
            let start = at
            while at < bytes.count, bytes[at] != UInt8(ascii: "<") { at += 1 }
            let s = text(bytes[start..<at])
            _ = nextTag()
            return s
        }
        func value(_ tag: String) -> Value {
            switch tag {
            case "dict":
                var entries: [String: Value] = [:]
                while let t = nextTag(), t == "key" {
                    let key = content()
                    guard let v = nextTag() else { break }
                    entries[key] = value(v)
                }
                if entries.count == 1, case .leaf(let s)? = entries["CF$UID"], s.hasPrefix("int:"),
                   let n = Int(s.dropFirst(4)) {
                    return .uid(n)
                }
                return .dict(entries)
            case "array":
                var items: [Value] = []
                while let t = nextTag(), t != "/array" { items.append(value(t)) }
                return .array(items)
            case "dict/": return .dict([:])
            case "array/": return .array([])
            case "true/": return .leaf("bool:true")
            case "false/": return .leaf("bool:false")
            case "string/": return .leaf("string:")
            case "data/": return .leaf("data:")
            case "string": return .leaf("string:" + content())
            case "integer": return .leaf("int:" + content())
            case "real": return .leaf("real:" + content())
            case "data": return .leaf("data:" + content().filter { !$0.isWhitespace })
            default: return .leaf("tag:" + tag)
            }
        }
        while let tag = nextTag() {
            if tag == "dict" {
                guard case .dict(let archive) = value(tag),
                      case .array(let objects)? = archive["$objects"],
                      case .dict(let top)? = archive["$top"] else { return nil }
                return (top, objects)
            }
        }
        return nil
    }
    r.record("publicKeys", (m.allHTTPHeaderFields ?? [:]).keys.sorted())
    r.record("publicValues", (m.allHTTPHeaderFields ?? [:]).keys.sorted().map { m.allHTTPHeaderFields![$0]! })
    for secure in [false, true] {
        for xml in [false, true] {
            let tag = (xml ? "xml_" : "binary_") + (secure ? "secure" : "plain")
            let archiver = NSKeyedArchiver(requiringSecureCoding: secure)
            archiver.outputFormat = xml ? .xml : .binary
            archiver.encode(m, forKey: NSKeyedArchiveRootObjectKey)
            archiver.finishEncoding()
            guard let archive = xml ? parseXML(archiver.encodedData) : parseBinary(archiver.encodedData) else {
                r.record(tag + "_parsed", false)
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
                r.record(tag + "_outerKeys", outer.keys.sorted())
                r.record(tag + "_outerValues", outer.keys.sorted().map { outer[$0]! })
                r.record(tag + "_payloadKeys", payload.keys.sorted())
                r.record(tag + "_payloadValues", payload.keys.sorted().map { payload[$0]! })
            }
        }
    }
}
