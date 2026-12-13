// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_coding_wire_graph_immutable_secure(_ r: Recorder) {
    let m = NSMutableURLRequest(url: URL(string: "https://example.com/p?q=1")!, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 12.5)
    m.httpMethod = "PATCH"
    m.setValue("text/plain", forHTTPHeaderField: "Accept")
    m.addValue("application/json", forHTTPHeaderField: "accept")
    m.setValue("v", forHTTPHeaderField: "X-Test")
    m.httpBody = Data([0, 1, 254, 255])
    m.mainDocumentURL = URL(string: "https://example.com/doc")
    m.allowsCellularAccess = false
    m.allowsExpensiveNetworkAccess = false
    m.httpShouldHandleCookies = false
    m.httpShouldUsePipelining = true
    m.networkServiceType = .video
    m.attribution = .user
    m.cookiePartitionIdentifier = "part"
    m.assumesHTTP3Capable = true
    let object: NSURLRequest = m.copy() as! NSURLRequest
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(object, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()

    // Reads the XML text itself, so that each value keeps the type it was written with.
    indirect enum Node {
        case dict([String: Node])
        case array([Node])
        case leaf(String)
    }
    let bytes = Array(archiver.encodedData)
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
    func value(_ tag: String) -> Node {
        switch tag {
        case "dict":
            var entries: [String: Node] = [:]
            while let t = nextTag(), t == "key" {
                let key = content()
                guard let v = nextTag() else { break }
                entries[key] = value(v)
            }
            return .dict(entries)
        case "array":
            var items: [Node] = []
            while let t = nextTag(), t != "/array" { items.append(value(t)) }
            return .array(items)
        case "dict/": return .dict([:])
        case "array/": return .array([])
        case "true/": return .leaf("bool:true")
        case "false/": return .leaf("bool:false")
        case "string/": return .leaf("string:")
        case "data/": return .leaf("data:")
        case "string": return .leaf("string:" + content())
        case "integer": return .leaf("integer:" + content())
        case "real":
            let s = content()
            return .leaf("real:" + (Double(s).map { String($0) } ?? s))
        case "data": return .leaf("data:" + content().filter { !$0.isWhitespace })
        default: return .leaf("tag:" + tag)
        }
    }
    var document: Node = .leaf("none")
    while let tag = nextTag() {
        if tag == "dict" {
            document = value(tag)
            break
        }
    }
    guard case .dict(let archive) = document,
          case .array(let objects)? = archive["$objects"],
          case .dict(let top)? = archive["$top"] else {
        r.record("parsed", false)
        return
    }
    func uid(_ node: Node) -> Int? {
        guard case .dict(let d) = node, case .leaf(let s)? = d["CF$UID"], s.hasPrefix("integer:") else { return nil }
        return Int(s.dropFirst("integer:".count))
    }
    // The header payload is a string: two CR LF pairs, then a base64 property list.
    func headerPayload(_ s: String) -> String? {
        let raw = Array(s.utf8)
        let lead = Array("string:".utf8) + [13, 10, 13, 10]
        guard raw.starts(with: lead),
              let data = Data(base64Encoded: String(decoding: raw.dropFirst(lead.count), as: UTF8.self),
                              options: .ignoreUnknownCharacters),
              let list = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let headers = list as? [String: Any] else { return nil }
        let pairs = headers.keys.sorted().map { key -> String in
            if let values = headers[key] as? [String] { return key + "=[" + values.joined(separator: "|") + "]" }
            if let single = headers[key] as? String { return key + "=" + single }
            return key + "=other"
        }
        return "headerPayload{" + pairs.joined(separator: ";") + "}"
    }
    // Follows references, so that the numbering of the object table does not matter.
    func render(_ node: Node, _ depth: Int) -> String {
        if depth > 8 { return "deep" }
        if let n = uid(node) {
            guard n >= 0, n < objects.count else { return "badUID" }
            return render(objects[n], depth + 1)
        }
        switch node {
        case .leaf(let s):
            return headerPayload(s) ?? s
        case .array(let items):
            return "[" + items.map { render($0, depth + 1) }.joined(separator: ",") + "]"
        case .dict(let d):
            if case .array(let keys)? = d["NS.keys"], case .array(let values)? = d["NS.objects"] {
                let pairs = zip(keys, values).map { render($0.0, depth + 1) + "=" + render($0.1, depth + 1) }
                let rest = d.keys.filter { $0 != "NS.keys" && $0 != "NS.objects" }.sorted()
                    .map { $0 + "=" + render(d[$0]!, depth + 1) }
                return "{" + (rest + pairs.sorted()).joined(separator: ";") + "}"
            }
            return "{" + d.keys.sorted().map { $0 + "=" + render(d[$0]!, depth + 1) }.joined(separator: ";") + "}"
        }
    }
    r.record("parsed", true)
    for key in ["$archiver", "$version"] {
        r.record(key, archive[key].map { render($0, 0) })
    }
    r.record("topKeys", top.keys.sorted())
    guard let rootNode = top[NSKeyedArchiveRootObjectKey], let rootID = uid(rootNode),
          rootID < objects.count, case .dict(let root) = objects[rootID] else {
        r.record("rootFound", false)
        return
    }
    for key in root.keys.sorted() {
        r.record("root_" + key, render(root[key]!, 0))
    }
}
