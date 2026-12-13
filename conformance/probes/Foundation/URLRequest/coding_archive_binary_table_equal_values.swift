// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_archive_binary_table_equal_values(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/s")!, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 2)
    m.httpMethod = "POST"
    m.mainDocumentURL = URL(string: "https://example.com/s")
    m.setValue("POST", forHTTPHeaderField: "X-Same")
    m.cookiePartitionIdentifier = "POST"
    m.httpBody = Data("POST".utf8)
    let object: NSURLRequest = m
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
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let archive = parse(data) else {
        r.record("parsed", false)
        return
    }
    let objects = archive.objects
    var ids: [Int: Int] = [:]
    var queue: [Int] = []
    func reference(_ n: Int) -> String {
        if let id = ids[n] { return "#\(id)" }
        ids[n] = queue.count
        queue.append(n)
        return "#\(queue.count - 1)"
    }
    func render(_ v: Value) -> String {
        switch v {
        case .leaf(let s):
            if let headers = headerPayload(s) {
                return "headerPayload{" + headers.keys.sorted().map { $0 + "=" + headers[$0]! }.joined(separator: ";") + "}"
            }
            return s
        case .uid(let n): return reference(n)
        case .array(let items): return "[" + items.map { render($0) }.joined(separator: ",") + "]"
        case .dict(let d):
            if case .array(let keys)? = d["NS.keys"], case .array(let values)? = d["NS.objects"] {
                func name(_ k: Value) -> String {
                    if case .uid(let n) = k, n < objects.count, case .leaf(let s) = objects[n] { return s }
                    return ""
                }
                let pairs = zip(keys, values).sorted { name($0.0) < name($1.0) }
                    .map { pair -> String in
                        let k = render(pair.0)
                        return k + "=" + render(pair.1)
                    }
                let rest = d.keys.filter { $0 != "NS.keys" && $0 != "NS.objects" }.sorted()
                    .map { $0 + "=" + render(d[$0]!) }
                return "{" + (rest + pairs).joined(separator: ";") + "}"
            }
            return "{" + d.keys.sorted().map { $0 + "=" + render(d[$0]!) }.joined(separator: ";") + "}"
        }
    }
    r.record("parsed", true)
    r.record("tableCount", objects.count)
    guard case .uid(let rootID)? = archive.top["root"], rootID < objects.count,
          case .dict(let root) = objects[rootID] else {
        r.record("rootFound", false)
        return
    }
    r.record("top_root", reference(rootID))
    for key in root.keys.sorted() { r.record("root_" + key, render(root[key]!)) }
    // The root's own entry is recorded above; walk every other entry it reaches.
    var next = 1
    while next < queue.count {
        let n = queue[next]
        r.record("entry_\(next)", n < objects.count ? render(objects[n]) : "badReference")
        next += 1
    }
    r.record("unreachedCount", objects.count - queue.count)
}
