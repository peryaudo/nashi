// SPDX-License-Identifier: Apache-2.0
// The generic password calls (docs/spec/Security/GenericPasswords.md), from
// https://developer.apple.com/documentation/security/secitemadd(_:_:) and the pages of the other
// members. OSStatus is the SInt32 of CFBase.h in swift-corelibs-foundation. The strings and numbers
// of the constants are those of the probe Security/GenericPasswords/constant_values.
@_exported import Foundation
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
    guard let request = Request(attributes, in: "SecItemAdd"), request.isGenericPassword,
          request.limit == nil else { return errSecParam }
    var item = request.attributes
    if item[kSecAttrAccessible] == nil { item[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlocked }
    let status = ItemStore.modify { items in
        if items.contains(where: { sameKeys($0, item) }) { return errSecDuplicateItem }
        items.append(item)
        return errSecSuccess
    }
    if status == errSecSuccess, let found = request.returned(item) { result?.pointee = found }
    return status
}

public func SecItemCopyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
    let function = "SecItemCopyMatching"
    guard let request = Request(query, in: function), request.isGenericPassword else { return errSecParam }
    request.requireNoData(in: function)
    // The data of several password items cannot be asked for at once.
    if request.limit == .all && request.returns.contains(kSecReturnData) { return errSecParam }
    let matches = ItemStore.items().filter(request.matches)
    guard let first = matches.first else { return errSecItemNotFound }
    let found: CFTypeRef?
    switch request.limit ?? .upTo(1) {
    case .upTo(1):
        found = request.returned(first)
    case .upTo(let count):
        found = request.returned(Array(matches.prefix(count)))
    case .all:
        found = request.returned(matches)
    }
    if let found { result?.pointee = found }
    return errSecSuccess
}

public func SecItemUpdate(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
    let function = "SecItemUpdate"
    guard let request = Request(query, in: function), request.isGenericPassword, !request.hasReturnKey,
          let changes = Request(attributesToUpdate, in: function), !changes.hasClass,
          !changes.hasReturnKey, changes.limit == nil, !changes.attributes.isEmpty else { return errSecParam }
    request.requireNoData(in: function)
    if request.limit != nil { nashiUnimplemented("\(function): kSecMatchLimit") }
    return ItemStore.modify { items in
        var updated = items
        let selected = items.indices.filter { request.matches(items[$0]) }
        if selected.isEmpty { return errSecItemNotFound }
        for index in selected {
            updated[index].merge(changes.attributes) { $1 }
        }
        for index in selected {
            let item = updated[index]
            if updated.indices.contains(where: { $0 != index && sameKeys(updated[$0], item) }) {
                return errSecDuplicateItem
            }
        }
        items = updated
        return errSecSuccess
    }
}

public func SecItemDelete(_ query: CFDictionary) -> OSStatus {
    let function = "SecItemDelete"
    guard let request = Request(query, in: function), request.isGenericPassword,
          !request.hasReturnKey else { return errSecParam }
    request.requireNoData(in: function)
    if request.limit != nil { nashiUnimplemented("\(function): kSecMatchLimit") }
    return ItemStore.modify { items in
        let count = items.count
        items.removeAll(where: request.matches)
        return items.count < count ? errSecSuccess : errSecItemNotFound
    }
}

/// Strings of the store are compared as bytes, not by Unicode equivalence.
private func sameString(_ one: Any?, _ other: Any?) -> Bool {
    switch (one as? String, other as? String) {
    case let (one?, other?): one.utf8.elementsEqual(other.utf8)
    case (nil, nil): true
    default: false
    }
}

/// Whether two items have the same primary key.
private func sameKeys(_ one: [String: Any], _ other: [String: Any]) -> Bool {
    sameString(one[kSecAttrService], other[kSecAttrService])
        && sameString(one[kSecAttrAccount], other[kSecAttrAccount])
}

private enum MatchLimit: Equatable {
    case upTo(Int)
    case all

    init?(_ value: Any) {
        if let text = value as? String {
            switch text {
            case kSecMatchLimitOne: self = .upTo(1)
            case kSecMatchLimitAll: self = .all
            default: return nil
            }
        } else if let number = value as? NSNumber, !isBoolean(number),
                  let count = Int(exactly: number.doubleValue), count > 0 {
            self = .upTo(count)
        } else {
            return nil
        }
    }
}

/// Every number made from a Bool is one of two objects.
private func isBoolean(_ number: NSNumber) -> Bool {
    number === NSNumber(value: true) || number === NSNumber(value: false)
}

/// A dictionary given to a call; `nil` when a value is not one its key can have.
private struct Request {
    var hasClass = false
    var isGenericPassword = false
    /// The stored attributes and the data, by their keys.
    var attributes: [String: Any] = [:]
    var hasReturnKey = false
    /// The return keys that are set.
    var returns: Set<String> = []
    var limit: MatchLimit?

    init?(_ dictionary: CFDictionary, in function: String) {
        let dictionary = dictionary as NSDictionary
        for key in dictionary.allKeys {
            guard let name = key as? String, let value = dictionary.object(forKey: key) else { return nil }
            switch name {
            case kSecClass:
                guard let itemClass = value as? String else { return nil }
                if itemClass != kSecClassGenericPassword { nashiUnimplemented("\(function): class \(itemClass)") }
                hasClass = true
                isGenericPassword = true
            case kSecAttrService, kSecAttrAccount:
                guard let text = value as? String else { return nil }
                attributes[name] = text
            case kSecAttrAccessible:
                let values = [
                    kSecAttrAccessibleWhenUnlocked, kSecAttrAccessibleAfterFirstUnlock,
                    kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
                    kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
                    kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                ]
                guard let text = value as? String, values.contains(text) else { return nil }
                attributes[name] = text
            case kSecValueData:
                guard let data = value as? Data else { return nil }
                attributes[name] = data
            case kSecReturnData, kSecReturnAttributes, kSecReturnRef, kSecReturnPersistentRef:
                guard let number = value as? NSNumber,
                      number.doubleValue == 0 || number.doubleValue == 1 else { return nil }
                hasReturnKey = true
                if number.doubleValue == 1 { returns.insert(name) }
            case kSecMatchLimit:
                guard let limit = MatchLimit(value) else { return nil }
                self.limit = limit
            default:
                nashiUnimplemented("\(function): \(name)")
            }
        }
        for name in [kSecReturnRef, kSecReturnPersistentRef] where returns.contains(name) {
            nashiUnimplemented("\(function): \(name == kSecReturnRef ? "kSecReturnRef" : "kSecReturnPersistentRef")")
        }
    }

    func requireNoData(in function: String) {
        if attributes[kSecValueData] != nil { nashiUnimplemented("\(function): kSecValueData in a query") }
    }

    func matches(_ item: [String: Any]) -> Bool {
        attributes.allSatisfy { sameString(item[$0.key], $0.value) }
    }

    /// What the return keys ask of an item; `nil` when there is nothing to give.
    func returned(_ item: [String: Any]) -> CFTypeRef? {
        if returns.contains(kSecReturnAttributes) {
            var fields = item
            if !returns.contains(kSecReturnData) { fields[kSecValueData] = nil }
            return fields as NSDictionary
        }
        guard returns.contains(kSecReturnData), let data = item[kSecValueData] as? Data else { return nil }
        return data as NSData
    }

    func returned(_ items: [[String: Any]]) -> CFTypeRef? {
        let found = items.compactMap { returned($0) }
        return found.isEmpty ? nil : found as NSArray
    }
}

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

    /// Runs `change` on the items and writes them when it succeeds.
    static func modify(_ change: (inout [[String: Any]]) -> OSStatus) -> OSStatus {
        lock.lock()
        defer { lock.unlock() }
        var items = read()
        let status = change(&items)
        if status == errSecSuccess { write(items) }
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
