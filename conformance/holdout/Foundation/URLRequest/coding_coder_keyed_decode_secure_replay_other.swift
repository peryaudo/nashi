// SPDX-License-Identifier: Apache-2.0
import Foundation
#if canImport(Darwin)
import ObjectiveC
#endif
import ProbeKit

// A coder that logs what it is given and hands the same values back.
private final class Coder: NSCoder {
    let keyed: Bool
    let secure: Bool
    var store: [String: Any] = [:]
    var queue: [(String, Any?)] = []
    var next = 0
    var log: [String] = []
    var failed: [String] = []
    var stored: NSError?
    var buffers: [UnsafeMutableRawPointer] = []
    init(keyed: Bool, secure: Bool = false) { self.keyed = keyed; self.secure = secure; super.init() }
    deinit { for b in buffers { b.deallocate() } }
    override var allowsKeyedCoding: Bool { keyed }
    override var requiresSecureCoding: Bool { secure }
    override var error: (any Error)? { stored }
    override func failWithError(_ error: any Error) {
        let ns = error as NSError
        failed.append("\(ns.domain) \(ns.code)")
        stored = ns
    }

    // Keyed coding.
    private func put(_ method: String, _ key: String, _ value: Any?) {
        if let value { store[key] = value }
        log.append(method + " " + key + " " + show(value, 0))
    }
    override func encode(_ value: Bool, forKey key: String) { put("Bool", key, NSNumber(value: value)) }
    override func encodeCInt(_ value: Int32, forKey key: String) { put("CInt", key, NSNumber(value: value)) }
    override func encode(_ value: Int, forKey key: String) { put("Int", key, NSNumber(value: value)) }
    override func encode(_ value: Int32, forKey key: String) { put("Int32", key, NSNumber(value: value)) }
    override func encode(_ value: Int64, forKey key: String) { put("Int64", key, NSNumber(value: value)) }
    override func encode(_ value: Float, forKey key: String) { put("Float", key, NSNumber(value: value)) }
    override func encode(_ value: Double, forKey key: String) { put("Double", key, NSNumber(value: value)) }
    override func encode(_ object: Any?, forKey key: String) { put("object", key, object) }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { put("conditional", key, object) }
    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        put("bytes", key, bytes.map { Data(bytes: $0, count: length) } ?? Data())
    }
    override func containsValue(forKey key: String) -> Bool { log.append("contains " + key); return store[key] != nil }
    private func number(_ method: String, _ key: String) -> NSNumber? {
        log.append(method + " " + key)
        return store[key] as? NSNumber
    }
    override func decodeBool(forKey key: String) -> Bool { number("Bool", key)?.boolValue ?? false }
    override func decodeCInt(forKey key: String) -> Int32 { number("CInt", key)?.int32Value ?? 0 }
    override func decodeInteger(forKey key: String) -> Int { number("Int", key)?.intValue ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { number("Int32", key)?.int32Value ?? 0 }
    override func decodeInt64(forKey key: String) -> Int64 { number("Int64", key)?.int64Value ?? 0 }
    override func decodeFloat(forKey key: String) -> Float { number("Float", key)?.floatValue ?? 0 }
    override func decodeDouble(forKey key: String) -> Double { number("Double", key)?.doubleValue ?? 0 }
    override func decodeObject(forKey key: String) -> Any? { log.append("object " + key); return store[key] }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        log.append("bytes " + key)
        guard let d = store[key] as? Data else { lengthp?.pointee = 0; return nil }
        lengthp?.pointee = d.count
        return UnsafeRawPointer(copy(d)).assumingMemoryBound(to: UInt8.self)
    }
    private func copy(_ d: Data) -> UnsafeMutableRawPointer {
        let p = UnsafeMutableRawPointer.allocate(byteCount: Swift.max(d.count, 1), alignment: 8)
        d.withUnsafeBytes { if let base = $0.baseAddress { p.copyMemory(from: base, byteCount: $0.count) } }
        buffers.append(p)
        return p
    }

#if !canImport(Darwin)
    @nonobjc override func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? { restricted(classes ?? [], key) }
#endif
    fileprivate func restricted(_ classes: [AnyClass], _ key: String) -> Any? {
        log.append("classes[" + classes.map { NSStringFromClass($0) }.sorted().joined(separator: ",") + "] " + key)
        return store[key]
    }

    // Unkeyed coding.
    private func push(_ method: String, _ type: String, _ value: Any?) {
        queue.append((type, value))
        log.append(method + " " + show(value, 0))
    }
    override func encode(_ object: Any?) { push("object", "@", object) }
    override func encodeConditionalObject(_ object: Any?) { push("conditional", "@", object) }
    override func encode(_ data: Data) { push("data", "data", data) }
    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        push("bytes", "bytes", bytes.map { Data(bytes: $0, count: length) } ?? Data())
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        let t = String(cString: type)
        var v: Any? = nil
        var known = true
        switch t {
        case "@": v = addr.load(as: AnyObject?.self)
        case "c": v = NSNumber(value: addr.load(as: Int8.self))
        case "C": v = NSNumber(value: addr.load(as: UInt8.self))
        case "B": v = NSNumber(value: addr.load(as: Bool.self))
        case "s": v = NSNumber(value: addr.load(as: Int16.self))
        case "S": v = NSNumber(value: addr.load(as: UInt16.self))
        case "i", "l": v = NSNumber(value: addr.load(as: Int32.self))
        case "I", "L": v = NSNumber(value: addr.load(as: UInt32.self))
        case "q": v = NSNumber(value: addr.load(as: Int64.self))
        case "Q": v = NSNumber(value: addr.load(as: UInt64.self))
        case "f": v = NSNumber(value: addr.load(as: Float.self))
        case "d": v = NSNumber(value: addr.load(as: Double.self))
        case "*": if let p = addr.load(as: UnsafePointer<CChar>?.self) { v = String(cString: p) }
        default: known = false
        }
        queue.append((t, v))
        log.append("value " + t + " " + (known ? show(v, 0) : "unread"))
    }
    private func pop(_ type: String) -> Any? {
        guard next < queue.count else { log.append("exhausted"); return nil }
        let item = queue[next]
        next += 1
        if item.0 != type { log.append("mismatch " + item.0); return nil }
        return item.1
    }
    override func decodeObject() -> Any? { log.append("decodeObject"); return pop("@") }
    override func decodeData() -> Data? { log.append("decodeData"); return pop("data") as? Data }
    override func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        log.append("decodeBytes")
        guard let d = pop("bytes") as? Data else { lengthp.pointee = 0; return nil }
        lengthp.pointee = d.count
        return copy(d)
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        let t = String(cString: type)
        log.append("decodeValue " + t)
        let v = pop(t)
        let n = v as? NSNumber
        switch t {
        case "@":
            // The caller of this method owns the object it receives.
            var bits: UInt = 0
            if let v { bits = UInt(bitPattern: Unmanaged.passRetained(v as AnyObject).toOpaque()) }
            data.storeBytes(of: bits, as: UInt.self)
        case "c": data.storeBytes(of: n?.int8Value ?? 0, as: Int8.self)
        case "C": data.storeBytes(of: n?.uint8Value ?? 0, as: UInt8.self)
        case "B": data.storeBytes(of: n?.boolValue ?? false, as: Bool.self)
        case "s": data.storeBytes(of: n?.int16Value ?? 0, as: Int16.self)
        case "S": data.storeBytes(of: n?.uint16Value ?? 0, as: UInt16.self)
        case "i", "l": data.storeBytes(of: n?.int32Value ?? 0, as: Int32.self)
        case "I", "L": data.storeBytes(of: n?.uint32Value ?? 0, as: UInt32.self)
        case "q": data.storeBytes(of: n?.int64Value ?? 0, as: Int64.self)
        case "Q": data.storeBytes(of: n?.uint64Value ?? 0, as: UInt64.self)
        case "f": data.storeBytes(of: n?.floatValue ?? 0, as: Float.self)
        case "d": data.storeBytes(of: n?.doubleValue ?? 0, as: Double.self)
        case "*":
            var bits: UInt = 0
            if let s = v as? String { bits = UInt(bitPattern: copy(Data(Array(s.utf8) + [0]))) }
            data.storeBytes(of: bits, as: UInt.self)
        default: log.append("unfilled " + t)
        }
    }
}

// The class-restricted reads have no overridable Swift declaration on Darwin, so
// they are added to the coder by their documented Objective-C selectors.
private func installRestrictedReads() {
#if canImport(Darwin)
    func add(_ name: String, _ types: String, _ block: Any) {
        _ = class_addMethod(Coder.self, NSSelectorFromString(name), imp_implementationWithBlock(block), types)
    }
    func read(_ me: AnyObject, _ classes: [AnyClass], _ key: NSString) -> AnyObject? {
        (me as! Coder).restricted(classes, key as String).map { $0 as AnyObject }
    }
    func list(_ set: NSSet?) -> [AnyClass] { set?.allObjects.compactMap { $0 as? AnyClass } ?? [] }
    let one: @convention(block) (AnyObject, AnyClass, NSString) -> AnyObject? = { me, cls, key in
        read(me, [cls], key)
    }
    add("decodeObjectOfClass:forKey:", "@@:#@", one)
    let many: @convention(block) (AnyObject, NSSet?, NSString) -> AnyObject? = { me, set, key in
        read(me, list(set), key)
    }
    add("decodeObjectOfClasses:forKey:", "@@:@@", many)
#endif
}

// The header payload is a string: two CR LF pairs, then a base64 property list.
private func headerPayload(_ s: String) -> String? {
    let raw = Array(s.utf8)
    let lead: [UInt8] = [13, 10, 13, 10]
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
private func show(_ value: Any?, _ depth: Int) -> String {
    guard let value else { return "nil" }
    if depth > 6 { return "deep" }
    if let s = value as? String { return headerPayload(s) ?? "string:" + s }
    if value is NSNull { return "null" }
    if let u = value as? NSURL { return "url:" + u.relativeString + (u.baseURL.map { " base " + $0.absoluteString } ?? "") }
    if let d = value as? NSData { return "data:" + Data(referencing: d).map { String($0) }.joined(separator: ",") }
    if let n = value as? NSNumber { return "number(" + String(cString: n.objCType) + "):" + n.stringValue }
    if let d = value as? NSDictionary {
        let pairs = d.allKeys.map { show($0, depth + 1) + "=" + show(d.object(forKey: $0), depth + 1) }
        return "dict{" + pairs.sorted().joined(separator: ";") + "}"
    }
    if let a = value as? NSArray { return "array[" + a.map { show($0, depth + 1) }.joined(separator: ",") + "]" }
    return "other"
}

private func describe(_ r: Recorder, _ d: NSURLRequest) {
    r.record("class_isMutable", d is NSMutableURLRequest)
    r.record("url", d.url?.absoluteString)
    r.record("method", d.httpMethod)
    r.record("headers", d.allHTTPHeaderFields)
    r.record("body", d.httpBody.map { Array($0).map(Int.init) })
    r.record("hasStream", d.httpBodyStream != nil)
    r.record("timeout", (d.timeoutInterval * 1e6).rounded() / 1e6)
    r.record("cachePolicy", Int(d.cachePolicy.rawValue))
    r.record("mainDocumentURL", d.mainDocumentURL?.absoluteString)
    r.record("cellular", d.allowsCellularAccess)
    r.record("expensive", d.allowsExpensiveNetworkAccess)
    r.record("constrained", d.allowsConstrainedNetworkAccess)
    r.record("ultraConstrained", d.allowsUltraConstrainedNetworkAccess)
    r.record("cookies", d.httpShouldHandleCookies)
    r.record("pipelining", d.httpShouldUsePipelining)
    r.record("serviceType", Int(d.networkServiceType.rawValue))
    r.record("attribution", Int(d.attribution.rawValue))
    r.record("partition", d.cookiePartitionIdentifier)
    r.record("http3", d.assumesHTTP3Capable)
    r.record("persistentDNS", d.allowsPersistentDNS)
    r.record("dnssec", d.requiresDNSSECValidation)
}

func probe_Foundation_URLRequest_coding_coder_keyed_decode_secure_replay_other(_ r: Recorder) {
    installRestrictedReads()
    let m = NSMutableURLRequest(url: URL(string: "http://other.example/items/7#top")!, cachePolicy: .returnCacheDataDontLoad, timeoutInterval: 3.25)
    m.httpMethod = "PUT"
    m.setValue("fr", forHTTPHeaderField: "Accept-Language")
    m.httpBody = Data([9, 8, 7])
    m.mainDocumentURL = URL(string: "http://other.example/")
    m.allowsCellularAccess = false
    m.allowsExpensiveNetworkAccess = true
    m.httpShouldHandleCookies = false
    m.networkServiceType = .background
    m.attribution = .user
    m.cookiePartitionIdentifier = "alt"
    m.assumesHTTP3Capable = true
    m.requiresDNSSECValidation = false
    let object: NSURLRequest = m
    let coder = Coder(keyed: true, secure: true)
    object.encode(with: coder)
    coder.log = []
    let decoded = NSMutableURLRequest(coder: coder)
    r.record("reads", coder.log)
    r.record("failed", coder.failed)
    r.record("decodedNil", decoded == nil)
    if let d = decoded {
        describe(r, d)
        r.record("equalsOriginal", d.isEqual(object))
    }
}
