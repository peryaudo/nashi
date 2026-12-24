// SPDX-License-Identifier: Apache-2.0
// The generic password calls (docs/spec/Security/GenericPasswords.md), from
// https://developer.apple.com/documentation/security/secitemadd(_:_:) and the pages of the other
// members. OSStatus is the SInt32 of CFBase.h in swift-corelibs-foundation. The strings and numbers
// of the constants are those of the probe Security/GenericPasswords/constant_values. What the calls
// answer is what the probes of the area record; the names of the other keys, the hashing of the
// account and service and the order it gives are those of Apple's Security, apple-oss-distributions
// keychain/securityd/SecItemSchema.c, SecDbItem.c and OSX/sec/Security/SecItemConstants.c
// (https://github.com/apple-oss-distributions/Security).
@_exported import Foundation
internal import Glibc
internal import NashiRuntime

public typealias OSStatus = Int32

public let errSecSuccess: OSStatus = 0
public let errSecItemNotFound: OSStatus = -25300
public let errSecDuplicateItem: OSStatus = -25299
public let errSecParam: OSStatus = -50

public let kSecClass: CFString = "class"
public let kSecClassGenericPassword: CFString = "genp"
public let kSecAttrService: CFString = "svce"
public let kSecAttrAccount: CFString = "acct"
public let kSecValueData: CFString = "v_Data"

public let kSecAttrAccessible: CFString = "pdmn"
public let kSecAttrAccessibleWhenUnlocked: CFString = "ak"
public let kSecAttrAccessibleAfterFirstUnlock: CFString = "ck"
public let kSecAttrAccessibleWhenUnlockedThisDeviceOnly: CFString = "aku"
public let kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly: CFString = "cku"
public let kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly: CFString = "akpu"

public let kSecMatchLimit: CFString = "m_Limit"
public let kSecMatchLimitOne: CFString = "m_LimitOne"
public let kSecMatchLimitAll: CFString = "m_LimitAll"

public let kSecReturnData: CFString = "r_Data"
public let kSecReturnAttributes: CFString = "r_Attributes"
public let kSecReturnRef: CFString = "r_Ref"
public let kSecReturnPersistentRef: CFString = "r_PersistentRef"

public func SecItemAdd(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    let function = "SecItemAdd"
    let request: Request
    do { request = try Request(attributes, in: function) } catch { return error.status }
    if request.limit != nil {
        // An add with a match limit succeeds and stores nothing.
        if !request.returns.isEmpty { nashiUnimplemented("\(function): kSecMatchLimit with a return key") }
        return errSecSuccess
    }
    request.requireRecordedShape(added: true, in: function)
    var item = request.attributes
    for name in [kSecAttrService, kSecAttrAccount] where item[name] == nil { item[name] = "" }
    if item[kSecAttrAccessible] == nil { item[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlocked }
    item[creationDate] = Date()
    item[modificationDate] = item[creationDate]
    item[itemIdentifier] = UUID().uuidString
    let status = ItemStore.modify { items in
        if items.contains(where: { sameKeys($0, item) }) { return errSecDuplicateItem }
        items.append(item)
        return errSecSuccess
    }
    if status == errSecSuccess, let found = request.returned(item, added: true) { result?.pointee = found }
    return status
}

public func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    let function = "SecItemCopyMatching"
    let request: Request
    do { request = try Request(query, in: function) } catch { return error.status }
    request.requireRecordedShape(added: false, in: function)
    let matches = inIndexOrder(ItemStore.items().filter(request.matches))
    let found: CFTypeRef?
    switch request.limit ?? .upTo(1) {
    case .upTo(let count):
        let limited = matches.prefix(count)
        guard let first = limited.first else { return errSecItemNotFound }
        found = count == 1
            ? request.returned(first, added: false)
            : limited.compactMap { request.returned($0, added: false) } as NSArray
    case .all:
        if matches.isEmpty { return errSecItemNotFound }
        found = matches.compactMap { request.returned($0, added: false) } as NSArray
    }
    if let found { result?.pointee = found }
    return errSecSuccess
}

public func SecItemUpdate(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
    let function = "SecItemUpdate"
    let request: Request
    let changes: [String: Any]
    do {
        request = try Request(query, in: function)
        if !request.returns.isEmpty || request.limit != nil { return errSecParam }
        changes = try changedAttributes(attributesToUpdate, in: function)
    } catch { return error.status }
    return ItemStore.modify { items in
        // One item after the other, in the order of the index: those changed before a
        // duplicate stops the call keep their change.
        let selected = inIndexOrder(items.filter(request.matches)).map { identifier($0) }
        if selected.isEmpty { return errSecItemNotFound }
        if changes.isEmpty { return errSecSuccess }
        for name in selected {
            guard let index = items.firstIndex(where: { identifier($0) == name }) else { continue }
            var item = items[index].merging(changes) { $1 }
            item[modificationDate] = Date()
            if items.indices.contains(where: { $0 != index && sameKeys(items[$0], item) }) {
                return errSecDuplicateItem
            }
            items[index] = item
        }
        return errSecSuccess
    }
}

public func SecItemDelete(_ query: CFDictionary) -> OSStatus {
    let request: Request
    do { request = try Request(query, in: "SecItemDelete") } catch { return error.status }
    if request.limit != nil { return errSecParam }
    return ItemStore.modify { items in
        let count = items.count
        items.removeAll(where: request.matches)
        return items.count < count ? errSecSuccess : errSecItemNotFound
    }
}

/// The codes errSecNoSuchAttr, errSecNoSuchClass and errSecDecode, whose constants the area does
/// not declare.
private let noSuchAttribute: OSStatus = -25303
private let noSuchClass: OSStatus = -25306
private let undecodable: OSStatus = -26275

/// The fields of a stored item beside those of the constants above.
private let creationDate = "cdat"
private let modificationDate = "mdat"
private let itemIdentifier = "UUID"

/// The classes and attributes Apple's Security names that the area lacks.
private let otherClasses: Set<String> = ["inet", "apls", "cert", "keys", "idnt"]
private let otherAttributes: Set<String> = [
    "accc", "addr", "afps", "agrp", "alis", "asen", "atag", "atyp", "bini", "binn", "bsiz", "cdat", "cenc",
    "com.apple.token", "crle", "crlt", "crtr", "ctyp", "cusi", "decr", "desc", "drve", "dspk", "edat",
    "encr", "esiz", "extr", "gena", "icmt", "invi", "issr", "kcls", "klbl", "labl", "mdat", "modi",
    "musr", "nega", "next", "nleg", "path", "pcsi", "pcsk", "pcss", "perm", "persistref", "pkhh", "port",
    "priv", "ptcl", "scrp", "sdat", "sdmn", "sens", "sha1", "sign", "skid", "slnr", "snrc", "srvr",
    "subj", "sync", "sysb", "tkid", "toid", "tomb", "type", "UUID", "unwp", "volm", "vrfy", "vwht",
    "vyrc", "wrap",
]

/// A call ends with a code instead of doing anything.
private struct Refusal: Error {
    var status: OSStatus
}

/// Every number made from a Bool is one of two objects.
private func isBoolean(_ number: NSNumber) -> Bool {
    number === NSNumber(value: true) || number === NSNumber(value: false)
}

/// The number when it is a whole one that 64 bits hold.
private func wholeNumber(_ number: NSNumber) -> Int64? {
    Double(number.int64Value) == number.doubleValue ? number.int64Value : nil
}

/// The bytes an account or service is known by: the UTF-8 of a string, data as it is, a number as
/// the four bytes of its SInt32 value. `nil` for a value that can be none of these.
private func keyBytes(_ value: Any?) -> Data? {
    if let text = value as? String { return Data(text.utf8) }
    if let data = value as? Data { return data }
    guard let number = value as? NSNumber, !isBoolean(number), let whole = wholeNumber(number) else { return nil }
    return withUnsafeBytes(of: Int32(truncatingIfNeeded: whole).littleEndian) { Data($0) }
}

/// The value of one of the stored attributes, when its key can have it.
private func checked(_ value: Any, for name: String, in function: String) throws(Refusal) -> Any {
    switch name {
    case kSecAttrService, kSecAttrAccount:
        if keyBytes(value) != nil { return value }
        if let number = value as? NSNumber, !isBoolean(number) { throw Refusal(status: undecodable) }
    case kSecAttrAccessible:
        let values = [
            kSecAttrAccessibleWhenUnlocked, kSecAttrAccessibleAfterFirstUnlock,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
        ]
        if let text = value as? String {
            if values.contains(text) { return text }
            if text == "dk" || text == "dku" { nashiUnimplemented("\(function): kSecAttrAccessibleAlways") }
        }
    default:
        if let data = value as? Data { return data }
    }
    throw Refusal(status: errSecParam)
}

/// The entries of a dictionary by their string keys, in the order of the keys.
private func entries(_ dictionary: CFDictionary) throws(Refusal) -> [(String, Any)] {
    let dictionary = dictionary as NSDictionary
    var found: [(String, Any)] = []
    for key in dictionary.allKeys {
        guard let name = key as? String, let value = dictionary.object(forKey: key) else {
            throw Refusal(status: errSecParam)
        }
        found.append((name, value))
    }
    return found.sorted { $0.0 < $1.0 }
}

/// The second dictionary of an update.
private func changedAttributes(_ dictionary: CFDictionary, in function: String) throws(Refusal) -> [String: Any] {
    var changes: [String: Any] = [:]
    for (name, value) in try entries(dictionary) {
        switch name {
        case kSecAttrService, kSecAttrAccount, kSecAttrAccessible, kSecValueData:
            changes[name] = try checked(value, for: name, in: function)
        default:
            if otherAttributes.contains(name) { nashiUnimplemented("\(function): \(name)") }
            throw Refusal(status: noSuchAttribute)
        }
    }
    return changes
}

private enum MatchLimit {
    case upTo(Int)
    case all

    init(_ value: Any) throws(Refusal) {
        if let text = value as? String {
            switch text {
            case kSecMatchLimitOne: self = .upTo(1)
            case kSecMatchLimitAll: self = .all
            default: throw Refusal(status: errSecParam)
            }
        } else if let number = value as? NSNumber, !isBoolean(number) {
            guard let count = wholeNumber(number) else { throw Refusal(status: undecodable) }
            // A negative number asks for all of them, zero for none.
            self = count < 0 ? .all : .upTo(Int(count))
        } else {
            throw Refusal(status: errSecParam)
        }
    }
}

/// The dictionary of an add or the query of another call.
private struct Request {
    /// The stored attributes and the data, by their keys.
    var attributes: [String: Any] = [:]
    /// The return keys that are set.
    var returns: Set<String> = []
    var limit: MatchLimit?

    init(_ dictionary: CFDictionary, in function: String) throws(Refusal) {
        let entries = try entries(dictionary)
        guard let itemClass = entries.first(where: { $0.0 == kSecClass })?.1 as? String else {
            throw Refusal(status: errSecParam)
        }
        if itemClass != kSecClassGenericPassword {
            if otherClasses.contains(itemClass) { nashiUnimplemented("\(function): class \(itemClass)") }
            throw Refusal(status: noSuchClass)
        }
        for (name, value) in entries {
            switch name {
            case kSecClass:
                break
            case kSecAttrService, kSecAttrAccount, kSecAttrAccessible, kSecValueData:
                attributes[name] = try checked(value, for: name, in: function)
            case kSecReturnData, kSecReturnAttributes, kSecReturnRef, kSecReturnPersistentRef:
                guard let number = value as? NSNumber, isBoolean(number) else { throw Refusal(status: errSecParam) }
                if number.boolValue { returns.insert(name) }
            case kSecMatchLimit:
                limit = try MatchLimit(value)
            default:
                // The other search, use and value keys all start this way.
                if otherAttributes.contains(name) || ["m_", "u_", "v_"].contains(where: name.hasPrefix) {
                    nashiUnimplemented("\(function): \(name)")
                }
                throw Refusal(status: errSecParam)
            }
        }
    }

    /// Data in a query does not narrow it.
    func matches(_ item: [String: Any]) -> Bool {
        attributes.allSatisfy { name, value in
            switch name {
            case kSecValueData: true
            case kSecAttrAccessible: item[name] as? String == value as? String
            default: keyBytes(item[name]) == keyBytes(value)
            }
        }
    }

    /// Ends the process for return keys whose result the oracle has not recorded together.
    func requireRecordedShape(added: Bool, in function: String) {
        guard returns.contains(kSecReturnRef), returns.contains(kSecReturnPersistentRef) else { return }
        if returns.contains(kSecReturnAttributes) || (added && returns.contains(kSecReturnData)) {
            nashiUnimplemented("\(function): kSecReturnRef and kSecReturnPersistentRef with further return keys")
        }
    }

    /// What the return keys ask of an item; `nil` when there is nothing to give. An add gives
    /// fewer attributes than a search does.
    func returned(_ item: [String: Any], added: Bool) -> CFTypeRef? {
        let wantsData = returns.contains(kSecReturnData)
        let wantsAttributes = returns.contains(kSecReturnAttributes)
        let wantsReference = returns.contains(kSecReturnRef)
        let wantsPersistent = returns.contains(kSecReturnPersistentRef)
        let data = item[kSecValueData] as? Data
        var fields = shown(item, added: added)
        if wantsReference {
            // A reference to a password is not given by itself; with data, attributes or a
            // persistent reference it brings the whole item.
            if !wantsData && !wantsAttributes && !wantsPersistent { return nil }
            fields[kSecClass] = kSecClassGenericPassword
            fields[kSecValueData] = data
            if !added { fields[itemIdentifier] = identifier(item) }
            if wantsPersistent {
                fields["v_PersistentRef"] = persistentReference(item)
                if !added && !wantsData { fields["persistref"] = persistentReference(item) }
            }
        } else if wantsPersistent {
            let reference = persistentReference(item)
            if !wantsData && !wantsAttributes { return reference as NSData }
            if added && !wantsAttributes { fields = [:] }
            if !added && !wantsAttributes { fields["accc"] = Data(accessibility(item).utf8) }
            fields["v_PersistentRef"] = reference
            if wantsData { fields[kSecValueData] = data }
        } else if wantsAttributes {
            if wantsData { fields[kSecValueData] = data }
        } else {
            return wantsData ? data.map { $0 as NSData } : nil
        }
        return fields as NSDictionary
    }
}

/// The attributes of an item as a result carries them. What `sha1`, `accc` and `agrp` hold on the
/// target is Nashi's own: the oracle records no value of them.
private func shown(_ item: [String: Any], added: Bool) -> [String: Any] {
    var fields: [String: Any] = [:]
    for name in [kSecAttrService, kSecAttrAccount, kSecAttrAccessible, creationDate, modificationDate] {
        fields[name] = item[name]
    }
    fields["agrp"] = Bundle.main.bundleIdentifier ?? ""
    fields["sha1"] = digest(item)
    fields["sync"] = NSNumber(value: 0)
    if !added {
        fields["accc"] = AccessControl()
        fields["musr"] = Data()
        fields["tomb"] = NSNumber(value: 0)
    }
    return fields
}

/// A digest of what tells an item from others and of what an update can change.
private func digest(_ item: [String: Any]) -> Data {
    let key = primaryKey(item)
    var bytes = Data()
    for part in [Data(identifier(item).utf8), key.account, key.service, Data(accessibility(item).utf8),
                 item[kSecValueData] as? Data ?? Data()] {
        withUnsafeBytes(of: UInt64(part.count).littleEndian) { bytes.append(contentsOf: $0) }
        bytes.append(part)
    }
    return sha1(bytes)
}

/// Stands for the access control object of a result, which the area gives no member.
private final class AccessControl: NSObject {}

private func identifier(_ item: [String: Any]) -> String {
    guard let name = item[itemIdentifier] as? String else { fatalError("nashi: a keychain item has no identifier") }
    return name
}

private func accessibility(_ item: [String: Any]) -> String {
    guard let value = item[kSecAttrAccessible] as? String else {
        fatalError("nashi: a keychain item has no accessibility")
    }
    return value
}

private func persistentReference(_ item: [String: Any]) -> Data {
    Data((kSecClassGenericPassword + identifier(item)).utf8)
}

private func primaryKey(_ item: [String: Any]) -> (account: Data, service: Data) {
    guard let account = keyBytes(item[kSecAttrAccount]), let service = keyBytes(item[kSecAttrService]) else {
        fatalError("nashi: a keychain item has no account or service")
    }
    return (account, service)
}

/// Whether two items have the same primary key.
private func sameKeys(_ one: [String: Any], _ other: [String: Any]) -> Bool {
    primaryKey(one) == primaryKey(other)
}

/// The order a search gives items in: by the SHA-1 of the account, which is what the database
/// indexes, and among those of one account by the order they were added in.
private func inIndexOrder(_ items: [[String: Any]]) -> [[String: Any]] {
    items.enumerated().map { (hash: sha1(primaryKey($0.element).account), added: $0.offset, item: $0.element) }
        .sorted { $0.hash == $1.hash ? $0.added < $1.added : $0.hash.lexicographicallyPrecedes($1.hash) }
        .map(\.item)
}

/// SHA-1 by the system's libcrypto (ADR-0322).
private func sha1(_ data: Data) -> Data {
    var digest = [UInt8](repeating: 0, count: 20)
    data.withUnsafeBytes { bytes in
        digest.withUnsafeMutableBufferPointer { _ = sha1Function(bytes.baseAddress, bytes.count, $0.baseAddress) }
    }
    return Data(digest)
}

private typealias SHA1Function = @convention(c) (UnsafeRawPointer?, Int, UnsafeMutablePointer<UInt8>?)
    -> UnsafeMutablePointer<UInt8>?

private let sha1Function: SHA1Function = {
    guard let library = dlopen("libcrypto.so.3", RTLD_NOW), let symbol = dlsym(library, "SHA1") else {
        fatalError("nashi: the keychain needs SHA1 of the system's libcrypto.so.3")
    }
    return unsafeBitCast(symbol, to: SHA1Function.self)
}()

/// The app's items, in a property list below the Library directory of its sandbox. Every call reads
/// the file, so it holds nothing that a later launch would not find.
private enum ItemStore {
    private static let lock = NSLock()

    private static var file: URL {
        URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
            .appendingPathComponent("Library/Nashi/Keychain.plist", isDirectory: false)
    }

    static func items() -> [[String: Any]] {
        lock.lock()
        defer { lock.unlock() }
        return read()
    }

    /// Runs `change` on the items and writes them when it changed any.
    static func modify(_ change: (inout [[String: Any]]) -> OSStatus) -> OSStatus {
        lock.lock()
        defer { lock.unlock() }
        var items = read()
        let before = items as NSArray
        let status = change(&items)
        if !before.isEqual(items as NSArray) { write(items) }
        return status
    }

    private static func read() -> [[String: Any]] {
        let file = file
        if !FileManager.default.fileExists(atPath: file.path) { return [] }
        do {
            let list = try PropertyListSerialization.propertyList(
                from: Data(contentsOf: file), format: nil)
            guard let items = list as? [[String: Any]] else {
                fatalError("nashi: the keychain store \(file.path) is not a list of items")
            }
            return items
        } catch {
            fatalError("nashi: cannot read the keychain store \(file.path): \(error)")
        }
    }

    private static func write(_ items: [[String: Any]]) {
        let file = file
        do {
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try PropertyListSerialization.data(fromPropertyList: items, format: .binary, options: 0)
                .write(to: file, options: .atomic)
        } catch {
            fatalError("nashi: cannot write the keychain store \(file.path): \(error)")
        }
    }
}
