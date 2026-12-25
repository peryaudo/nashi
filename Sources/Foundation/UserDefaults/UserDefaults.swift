// SPDX-License-Identifier: Apache-2.0
// Documented behavior and oracle observations: docs/spec/Foundation/UserDefaults.md.

import ObjectiveC
@_spi(NashiFoundation) import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

@objc(NSUserDefaults)
open class UserDefaults: NSObject {
    private static let shared = Mutex(DefaultsStore())
    private nonisolated(unsafe) static let standardInstance = UserDefaults()

    let writeDomain: String
    // These fields are accessed under shared's lock along with the persistent domains.
    private var suites: [String] = []
    private var volatile: [String: [String: Any]] = [:]
    private var volatileNames: [String] = []

    open class var standard: UserDefaults { standardInstance }

    public convenience override init() {
        self.init(suiteName: nil)!
    }

    public init?(suiteName suitename: String?) {
        if let suitename, suitename == DefaultsStore.application || suitename == Self.globalDomain {
            return nil
        }
        writeDomain = suitename ?? DefaultsStore.application
        super.init()
    }

    @available(iOS, unavailable)
    public convenience init?(user username: String) {
        nashiUnimplemented("UserDefaults.init(user:)")
    }

    // D4 and U25. Reset preserves the shared instance and its values.
    open class func resetStandardUserDefaults() {}

    open func register(defaults registrationDictionary: [String: Any]) {
        let values = defaultsSnapshot(registrationDictionary)
        Self.shared.withLock { $0.registration.merge(values) { _, new in new } }
        for key in values.keys.sorted() { nashiPostKeyChange(self, key) }
        postChange()
    }

    open func object(forKey defaultName: String) -> Any? {
        Self.shared.withLock { store in
            if let value = argumentValues[defaultName] { return value }
            for name in persistentSearchOrder {
                if let value = store.domain(name)[defaultName] { return value }
            }
            return store.registration[defaultName]
        }
    }

    open func bool(forKey defaultName: String) -> Bool {
        let value = object(forKey: defaultName)
        if let number = value as? NSNumber { return number.boolValue }
        guard let text = value as? String else { return false }
        let word = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return word == "true" || word == "yes" || word == "1"
    }

    open func integer(forKey defaultName: String) -> Int {
        let value = object(forKey: defaultName)
        if let number = value as? NSNumber {
            if case let .unsigned(integer) = number.contents { return Int(clamping: integer) }
            return number.intValue
        }
        guard let text = value as? String else { return 0 }
        return Int(text.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
    }

    open func float(forKey defaultName: String) -> Float {
        let value = object(forKey: defaultName)
        if let number = value as? NSNumber { return number.floatValue }
        return (value as? NSString)?.floatValue ?? 0
    }

    open func double(forKey defaultName: String) -> Double {
        let value = object(forKey: defaultName)
        if let number = value as? NSNumber { return number.doubleValue }
        return (value as? NSString)?.doubleValue ?? 0
    }

    open func url(forKey defaultName: String) -> URL? {
        let value = object(forKey: defaultName)
        if let path = value as? String {
            if path == "~" { return DefaultsStore.home }
            let filePath: String
            if path.hasPrefix("~/") {
                filePath = DefaultsStore.home.path + path.dropFirst()
            } else {
                filePath = path.hasPrefix("/") ? path : "/" + path
            }
            return URL(fileURLWithPath: filePath).standardizedFileURL
        }
        guard let data = value as? Data,
              let url = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSURL.self, from: data) else {
            return nil
        }
        return url as URL
    }

    open func string(forKey defaultName: String) -> String? {
        let value = object(forKey: defaultName)
        return (value as? String) ?? (value as? NSNumber)?.stringValue
    }

    open func stringArray(forKey defaultName: String) -> [String]? {
        object(forKey: defaultName) as? [String]
    }

    open func data(forKey defaultName: String) -> Data? {
        object(forKey: defaultName) as? Data
    }

    open func array(forKey defaultName: String) -> [Any]? {
        object(forKey: defaultName) as? [Any]
    }

    open func dictionary(forKey defaultName: String) -> [String: Any]? {
        object(forKey: defaultName) as? [String: Any]
    }

    open func dictionaryRepresentation() -> [String: Any] {
        Self.shared.withLock { store in
            var result = store.registration
            for name in persistentSearchOrder.reversed() {
                result.merge(store.domain(name)) { _, new in new }
            }
            result.merge(argumentValues) { _, new in new }
            return result
        }
    }

    open func set(_ value: Bool, forKey defaultName: String) {
        update(NSNumber(value: value), forKey: defaultName)
    }

    open func set(_ value: Int, forKey defaultName: String) {
        update(NSNumber(value: value), forKey: defaultName)
    }

    open func set(_ value: Float, forKey defaultName: String) {
        update(NSNumber(value: value), forKey: defaultName)
    }

    open func set(_ value: Double, forKey defaultName: String) {
        update(NSNumber(value: value), forKey: defaultName)
    }

    open func set(_ url: URL?, forKey defaultName: String) {
        guard let url else {
            removeObject(forKey: defaultName)
            return
        }
        if url.isFileURL {
            let home = DefaultsStore.home.path
            let path = url.path
            update(path == home ? "~" : (path.hasPrefix(home + "/") ? "~" + path.dropFirst(home.count) : path),
                   forKey: defaultName)
        } else {
            let archive = try! NSKeyedArchiver.archivedData(withRootObject: url as NSURL, requiringSecureCoding: false)
            update(archive, forKey: defaultName)
        }
    }

    open func set(_ value: Any?, forKey defaultName: String) {
        var snapshot = PropertyListSnapshot(context: "UserDefaults")
        update(value.map { snapshot.copy($0 as AnyObject) }, forKey: defaultName)
    }

    open func removeObject(forKey defaultName: String) {
        update(nil, forKey: defaultName)
    }

    open func addSuite(named suiteName: String) {
        Self.shared.withLock { _ in
            if !suites.contains(suiteName) { suites.append(suiteName) }
        }
    }

    open func removeSuite(named suiteName: String) {
        Self.shared.withLock { _ in suites.removeAll { $0 == suiteName } }
    }

    // docs/spec/Foundation/UserDefaults.md U1 confirms this constant.
    public class var argumentDomain: String { "NSArgumentDomain" }
    // docs/spec/Foundation/UserDefaults.md U1 confirms this constant.
    public class var globalDomain: String { "NSGlobalDomain" }
    // docs/spec/Foundation/UserDefaults.md U1 confirms this constant.
    public class var registrationDomain: String { "NSRegistrationDomain" }

    open var volatileDomainNames: [String] {
        Self.shared.withLock { _ in [Self.registrationDomain, Self.argumentDomain] + volatileNames }
    }

    open func persistentDomain(forName domainName: String) -> [String: Any]? {
        guard !Self.isBuiltInVolatile(domainName) else { return nil }
        return Self.shared.withLock { store in
            let values = store.domain(domainName)
            return values.isEmpty ? nil : values
        }
    }

    open func setPersistentDomain(_ domain: [String: Any], forName domainName: String) {
        precondition(!Self.isBuiltInVolatile(domainName), "A built-in volatile domain cannot be written as persistent")
        let values = defaultsSnapshot(domain)
        Self.shared.withLock { $0.replace(domainName, with: values) }
        postChange()
    }

    open func volatileDomain(forName domainName: String) -> [String: Any] {
        Self.shared.withLock { store in
            switch domainName {
            case Self.registrationDomain: return store.registration
            case Self.argumentDomain: return argumentValues
            default: return volatile[domainName] ?? [:]
            }
        }
    }

    open func setVolatileDomain(_ domain: [String: Any], forName domainName: String) {
        let values = defaultsSnapshot(domain)
        Self.shared.withLock { store in
            if domainName == Self.registrationDomain {
                store.registration = values
            } else {
                if domainName != Self.argumentDomain, volatile[domainName] == nil {
                    volatileNames.append(domainName)
                }
                volatile[domainName] = values
                if domainName == Self.argumentDomain, self === Self.standardInstance {
                    Locale._setApplicationPreferredLanguages(argumentValues["AppleLanguages"] as? [String])
                }
            }
        }
        postChange()
    }

    open func removePersistentDomain(forName domainName: String) {
        precondition(!Self.isBuiltInVolatile(domainName), "A built-in volatile domain cannot be removed as persistent")
        Self.shared.withLock { $0.replace(domainName, with: [:]) }
        postChange()
    }

    open func removeVolatileDomain(forName domainName: String) {
        Self.shared.withLock { _ in
            volatile.removeValue(forKey: domainName)
            volatileNames.removeAll { $0 == domainName }
            if domainName == Self.argumentDomain, self === Self.standardInstance {
                Locale._setApplicationPreferredLanguages(argumentValues["AppleLanguages"] as? [String])
            }
        }
        postChange()
    }

    @available(iOS, unavailable)
    open func persistentDomainNames() -> [Any] {
        nashiUnimplemented("UserDefaults.persistentDomainNames()")
    }

    // D24 and U20. The Nashi sandbox has no managed preferences.
    open func objectIsForced(forKey key: String) -> Bool { false }
    // D24 and U20. Named domains in the Nashi sandbox have no managed preferences.
    open func objectIsForced(forKey key: String, inDomain domain: String) -> Bool { false }

    open func synchronize() -> Bool {
        Self.shared.withLock { store in
            let domains = [writeDomain] + store.pending.filter { $0 != writeDomain }
            for domain in domains { store.flush(domain) }
            return store.pending.isEmpty
        }
    }

    public class var didChangeNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "NSUserDefaultsDidChangeNotification")
    }

    public class var sizeLimitExceededNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "com.apple.CFPreferences.byteCountLimitReached")
    }

    @available(iOS, deprecated: 9.3)
    public class var completedInitialCloudSyncNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "NSUbiquitousUserDefaultsCompletedInitialSyncNotification")
    }

    @available(iOS, deprecated: 9.3)
    public class var didChangeCloudAccountsNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "NSUbiquitousUserDefaultsDidChangeAccountsNotification")
    }

    @available(iOS, deprecated: 9.3)
    public class var noCloudAccountNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "NSUbiquitousUserDefaultsNoCloudAccountNotification")
    }

    private static func isBuiltInVolatile(_ name: String) -> Bool {
        name == argumentDomain || name == registrationDomain
    }

    private var persistentSearchOrder: [String] { [writeDomain] + suites + [Self.globalDomain] }
    private var argumentValues: [String: Any] { volatile[Self.argumentDomain] ?? DefaultsStore.arguments }

    private func update(_ value: Any?, forKey key: String) {
        Self.shared.withLock { store in
            var values = store.domain(writeDomain)
            if value != nil || values[key] != nil {
                values[key] = value
                store.replace(writeDomain, with: values)
            }
        }
        nashiPostKeyChange(self, key)
        postChange()
    }

    private func postChange() {
        NotificationCenter.default.post(name: UserDefaults.didChangeNotification, object: self)
    }
}

private struct DefaultsStore {
    static let application = Bundle.main.bundleIdentifier
        ?? Bundle.main.executableURL?.lastPathComponent
        ?? URL(fileURLWithPath: CommandLine.arguments[0]).lastPathComponent

    static let arguments: [String: String] = {
        var result: [String: String] = [:]
        var arguments = CommandLine.arguments.dropFirst()
        while let flag = arguments.popFirst() {
            if flag.hasPrefix("-"), flag.count > 1, let value = arguments.first, !value.hasPrefix("-") {
                arguments.removeFirst()
                result[String(flag.dropFirst())] = value
            }
        }
        return result
    }()

    static let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)

    private let directory = DefaultsStore.home
        .appendingPathComponent("Library", isDirectory: true)
        .appendingPathComponent("Preferences", isDirectory: true)
    private let applicationDirectory = DefaultsStore.home
        .appendingPathComponent("SystemData", isDirectory: true)
        .appendingPathComponent("Preferences", isDirectory: true)
    private var domains: [String: [String: Any]] = [:]
    private(set) var pending: Set<String> = []
    var registration: [String: Any] = [:]

    private static func read(_ file: URL) -> [String: Any] {
        guard let bytes = try? Data(contentsOf: file),
              let list = try? PropertyListSerialization.propertyList(from: bytes, format: nil) else { return [:] }
        return list as? [String: Any] ?? [:]
    }

    private func file(for name: String, in directory: URL) -> URL {
        let filename = name.replacingOccurrences(of: "%", with: "%25")
            .replacingOccurrences(of: "/", with: "%2F")
            .replacingOccurrences(of: "\u{0}", with: "%00")
        return directory.appendingPathComponent(filename + ".plist")
    }

    mutating func domain(_ name: String) -> [String: Any] {
        if let cached = domains[name] { return cached }
        let storage = name == Self.application ? applicationDirectory : directory
        let values = Self.read(file(for: name, in: storage))
        domains[name] = values
        return values
    }

    mutating func replace(_ name: String, with values: [String: Any]) {
        domains[name] = values
        pending.insert(name)
        flush(name)
    }

    mutating func flush(_ name: String) {
        guard pending.contains(name), let values = domains[name] else { return }
        do {
            let bytes = try PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)
            let manager = FileManager.default
            let storage = name == Self.application ? applicationDirectory : directory
            try manager.createDirectory(at: storage, withIntermediateDirectories: true)
            if name == Self.application {
                // The visible app plist exists without the new settings (U22, ADR-0222).
                let visible = file(for: name, in: directory)
                if !manager.fileExists(atPath: visible.path) {
                    let empty = try PropertyListSerialization.data(
                        fromPropertyList: [String: Any](), format: .binary, options: 0)
                    try empty.write(to: visible, options: .atomic)
                }
            }
            try bytes.write(to: file(for: name, in: storage), options: .atomic)
            pending.remove(name)
        } catch {
            // Keep the in-memory values and retry on synchronize().
        }
    }
}

private func defaultsSnapshot(_ values: [String: Any]) -> [String: Any] {
    var snapshot = PropertyListSnapshot(context: "UserDefaults")
    return values.mapValues { snapshot.copy($0 as AnyObject) }
}

internal struct PropertyListSnapshot {
    let context: String

    init(context: String) { self.context = context }
    private var path: Set<ObjectIdentifier> = []
    private var copies: [ObjectIdentifier: (original: AnyObject, copy: Any)] = [:]

    mutating func copy(_ object: AnyObject) -> Any {
        let id = ObjectIdentifier(object)
        if let entry = copies[id] { return entry.copy }
        precondition(path.insert(id).inserted, "\(context) values cannot contain recursive containers")
        defer { path.remove(id) }

        let result: Any
        switch PropertyListKind(object) {
        case .array(let array):
            result = NSArray(array: objects(of: array).map { copy($0) })
        case .dictionary(let dictionary):
            var values: [String: Any] = [:]
            for (key, value) in entries(of: dictionary) {
                guard let key = key as? String else {
                    preconditionFailure("\(context) dictionary keys must be strings")
                }
                values[key] = copy(value)
            }
            result = values as NSDictionary
        case .string(let string):
            result = string.copy()
        case .data(let data):
            result = data.copy()
        case .number(let number):
            result = number
        case .boolean, .date:
            result = object
        case .uid, .other:
            preconditionFailure("\(context) values must be property-list objects")
        }
        copies[id] = (object, result)
        return result
    }
}
