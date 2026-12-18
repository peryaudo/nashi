// SPDX-License-Identifier: Apache-2.0
// Foundation/Bundle. See docs/spec/Foundation/Bundle.md for the public behavior.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
import Glibc

@objc(NSBundle)
open class Bundle: NSObject {
    private struct Location {
        let root: String
        let contents: String?
        let executable: String?

        init(root: String, executable: String? = nil) {
            self.root = root
            let candidate = Bundle.child("Contents", of: root)
            self.contents = Bundle.isDirectory(candidate) ? candidate : nil
            self.executable = executable
        }

        var metadata: String { contents ?? root }
        var resources: String { contents.map { $0 + "/Resources" } ?? root }
        var executables: String { contents.map { $0 + "/MacOS" } ?? root }
    }

    private final class Metadata: @unchecked Sendable {
        private let path: String
        private let identifier: String?
        private let cached = Mutex<[String: Any]?>(nil)

        init(path: String, identifier: String?) {
            self.path = path
            self.identifier = identifier
        }

        var dictionary: [String: Any] {
            cached.withLock { cached in
                if let cached { return cached }
                var info = Bundle.readDictionary(path) ?? [:]
                if let identifier, info["CFBundleIdentifier"] == nil {
                    info["CFBundleIdentifier"] = identifier
                }
                precondition(info["CFBundleIdentifier"] == nil || info["CFBundleIdentifier"] is String,
                             "CFBundleIdentifier must be a string")
                cached = info
                return info
            }
        }
    }

    private let location: Location
    private let information: Metadata
    private var metadata: [String: Any] { information.dictionary }
    private struct BundleKey: Hashable {
        let root: String
        let type: ObjectIdentifier

        init(root: String, type: Bundle.Type) {
            self.root = root
            self.type = ObjectIdentifier(type)
        }
    }

    private static let bundles = Mutex<[BundleKey: Bundle]>([:])

    private init(location: Location, identifier: String? = nil) {
        self.location = location
        information = Metadata(path: Self.child("Info.plist", of: location.metadata), identifier: identifier)
        super.init()
    }

    private static func existingBundle(at location: Location, identifier: String? = nil) -> Bundle {
        let key = BundleKey(root: location.root, type: Bundle.self)
        return bundles.withLock { entries in
            if let existing = entries[key] { return existing }
            let bundle = Bundle(location: location, identifier: identifier)
            entries[key] = bundle
            return bundle
        }
    }

    private static func intern(_ receiver: NSObject, using bundle: Bundle) -> Bundle {
        guard let receiver = receiver as? Bundle, type(of: receiver) != Bundle.self else { return bundle }
        let key = BundleKey(root: bundle.location.root, type: type(of: receiver))
        return bundles.withLock { entries in
            if let existing = entries[key] { return existing }
            entries[key] = receiver
            return receiver
        }
    }

    private static func prepareInitialization(using bundle: Bundle) {
        _NashiPrepareObjectInitializer(Unmanaged.passUnretained(bundle).toOpaque()) { context, receiver in
            Bundle.intern(receiver, using: Unmanaged<Bundle>.fromOpaque(context).takeUnretainedValue())
        }
    }

    private static let processBundle: Bundle = {
        let executable = (try? FileManager.default.destinationOfSymbolicLink(atPath: "/proc/self/exe"))
            ?? URL(fileURLWithPath: CommandLine.arguments[0]).standardizedFileURL.path
        let executableDirectory = URL(fileURLWithPath: executable).deletingLastPathComponent()
        let contents = executableDirectory.deletingLastPathComponent()
        let root = executableDirectory.lastPathComponent == "MacOS" && contents.lastPathComponent == "Contents"
            ? contents.deletingLastPathComponent().path : executableDirectory.path
        return existingBundle(at: Location(root: root, executable: executable))
    }()

    open class var main: Bundle { processBundle }

    public init?(path: String) {
        guard !path.isEmpty, !path.utf8.contains(0),
              let resolved = realpath(path, nil) else { return nil }
        defer { free(resolved) }
        let root = String(cString: resolved)
        guard Self.isDirectory(root), access(root, R_OK | X_OK) == 0 else { return nil }
        let main = Self.processBundle
        let bundle = root == main.location.root ? main : Self.existingBundle(at: Location(root: root))
        location = bundle.location
        information = bundle.information
        Bundle.prepareInitialization(using: bundle)
        super.init()
    }

    public convenience init?(url: URL) {
        precondition(url.isFileURL, "Bundle.init(url:) requires a file URL")
        self.init(path: url.path)
    }

    public init(for aClass: AnyClass) {
        let bundle = Self.bundle(containing: aClass)
        location = bundle.location
        information = bundle.information
        Bundle.prepareInitialization(using: bundle)
        super.init()
    }

    private static func bundle(containing type: AnyClass) -> Bundle {
        guard let image = class_getImageName(type) else { return processBundle }
        let url = URL(fileURLWithPath: String(cString: image)).standardizedFileURL
        var directory = url.deletingLastPathComponent()
        while directory.path != "/" {
            if ["framework", "app", "bundle"].contains(directory.pathExtension) {
                return existingBundle(at: Location(root: directory.path, executable: url.path))
            }
            directory.deleteLastPathComponent()
        }
        let imageURL = url.resolvingSymlinksInPath()
        let imageDirectory = imageURL.deletingLastPathComponent()
        let imageName = imageURL.lastPathComponent
        // A native image can install an adjacent symlink to its framework directory.
        let adjacent = imageDirectory.appendingPathComponent(imageName + ".framework").resolvingSymlinksInPath()
        if isDirectory(adjacent.path) {
            return existingBundle(at: Location(root: adjacent.path, executable: imageURL.path))
        }
        // Swift frameworks carry metadata in the image so it follows the library when copied.
        guard imageName.hasPrefix("lib"), imageName.hasSuffix(".so"), imageName.utf8.count > 6,
              let handle = dlopen(imageURL.path, RTLD_LAZY | RTLD_NOLOAD) else { return processBundle }
        defer { _ = dlclose(handle) }
        let library = imageName.dropFirst(3).dropLast(3)
        // Qualify the symbol by library name so a dependency cannot supply its metadata.
        guard let symbol = dlsym(handle, "_NashiBundleMetadata_" + library) else { return processBundle }
        let metadata = unsafeBitCast(symbol, to: (@convention(c) () -> UnsafePointer<UInt8>).self)
        let fields = String(cString: metadata()).split(separator: "\n", maxSplits: 1)
        guard let name = fields.first else { return processBundle }
        let root = imageDirectory.appendingPathComponent(String(name) + ".framework").path
        return existingBundle(at: Location(root: root, executable: imageURL.path),
                              identifier: fields.dropFirst().first.map(String.init))
    }

    open var bundleIdentifier: String? { metadata["CFBundleIdentifier"] as? String }
    open var bundlePath: String { location.root }
    open var bundleURL: URL { URL(fileURLWithPath: bundlePath, isDirectory: true) }
    open var infoDictionary: [String: Any]? { metadata }

    open var localizedInfoDictionary: [String: Any]? {
        path(forResource: "InfoPlist", ofType: "strings").flatMap { Self.readDictionary($0) }
    }

    open func object(forInfoDictionaryKey key: String) -> Any? {
        localizedInfoDictionary?[key] ?? infoDictionary?[key]
    }

    open var resourcePath: String? { location.resources }
    open var resourceURL: URL? { resourcePath.map(Self.directoryURL) }
    open var privateFrameworksPath: String? { Self.child("Frameworks", of: location.metadata) }
    open var privateFrameworksURL: URL? { privateFrameworksPath.map(Self.directoryURL) }
    open var sharedFrameworksPath: String? { Self.child("SharedFrameworks", of: location.metadata) }
    open var sharedFrameworksURL: URL? { sharedFrameworksPath.map(Self.directoryURL) }
    open var sharedSupportPath: String? { Self.child("SharedSupport", of: location.metadata) }
    open var sharedSupportURL: URL? { sharedSupportPath.map(Self.directoryURL) }
    open var builtInPlugInsPath: String? { Self.child("PlugIns", of: location.metadata) }
    open var builtInPlugInsURL: URL? { builtInPlugInsPath.map(Self.directoryURL) }

    open var executablePath: String? {
        if let executable = location.executable { return executable }
        let name = metadata["CFBundleExecutable"] as? String ?? bundleURL.deletingPathExtension().lastPathComponent
        return path(forAuxiliaryExecutable: name)
    }

    open var executableURL: URL? { executablePath.map { URL(fileURLWithPath: $0, isDirectory: false) } }

    open func path(forAuxiliaryExecutable executableName: String) -> String? {
        guard !executableName.isEmpty, !executableName.hasPrefix("/"),
              Self.isRelativeResourcePath(executableName) else { return nil }
        let path = Self.child(executableName, of: location.executables)
        return Self.isRegularFile(path) ? path : nil
    }

    open func url(forAuxiliaryExecutable executableName: String) -> URL? {
        path(forAuxiliaryExecutable: executableName).map { URL(fileURLWithPath: $0, isDirectory: false) }
    }

    private static func child(_ name: String, of path: String) -> String {
        path == "/" ? "/" + name : path + "/" + name
    }

    private static func directoryURL(_ path: String) -> URL {
        URL(fileURLWithPath: path, isDirectory: true)
    }

    private static func isDirectory(_ path: String) -> Bool {
        var directory = ObjCBool(false)
        return FileManager.default.fileExists(atPath: path, isDirectory: &directory) && directory.boolValue
    }

    private static func isRegularFile(_ path: String) -> Bool {
        var status = stat()
        return stat(path, &status) == 0 && status.st_mode & S_IFMT == S_IFREG
    }

    private static func readDictionary(_ path: String, allowOpenStep: Bool = true) -> [String: Any]? {
        guard isRegularFile(path), let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else { return nil }
        var format = PropertyListSerialization.PropertyListFormat.xml
        guard let dictionary = (try? PropertyListSerialization.propertyList(from: data, format: &format)) as? [String: Any],
              allowOpenStep || format != .openStep else { return nil }
        return dictionary
    }

    // Entitlements in Nashi's unsigned bundles (NSUbiquitousKeyValueStore memo T3–T4).
    internal var entitlements: [String: Any] {
        guard let executableURL else { return [:] }
        return Self.readDictionary(Self.child(executableURL.lastPathComponent + ".entitlements",
                                              of: bundlePath), allowOpenStep: false) ?? [:]
    }

    // MARK: Resource lookup

    private enum SearchLanguage {
        case preferred
        case explicit(String?)
    }

    private static func isRelativeResourcePath(_ path: String) -> Bool {
        !path.utf8.contains(0) && !path.split(separator: "/").contains("..")
    }

    private func searchDirectories(_ subpath: String?, language: SearchLanguage,
                                   includeDevelopmentFallback: Bool) -> [String] {
        let subpath = subpath ?? ""
        guard Self.isRelativeResourcePath(subpath) else { return [] }
        var suffix = subpath
        while suffix.hasSuffix("/") { suffix.removeLast() }

        let languages: [String]
        switch language {
        case .explicit(let name):
            languages = name.flatMap { $0.isEmpty || $0.contains("/") ? nil : [$0] } ?? []
        case .preferred:
            let available = localizations
            let preferences = Self.userLanguages
            let selected = Self.match(available, preferences: preferences)
            let development = includeDevelopmentFallback || selected.isEmpty ? developmentLocalization : nil
            languages = selected + ["Base"] + [development].compactMap { $0 }
        }

        var seen: Set<String> = []
        let localized = languages.filter {
            !$0.isEmpty && !$0.contains("/") && seen.insert($0).inserted
        }
        return ([location.resources] + localized.map { Self.child($0 + ".lproj", of: location.resources) })
            .map { suffix.isEmpty ? $0 : Self.child(suffix, of: $0) }
    }

    private static func directoryEntries(_ path: String) -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: path)) ?? []
        // Apple File System Reference: j_drec_hashed_key_t.
        return names.map { name in
            let decomposed = name.decomposedStringWithCanonicalMapping
            return (name: name, decomposed: decomposed, hash: directoryHash(decomposed))
        }.sorted {
            if $0.hash != $1.hash { return $0.hash < $1.hash }
            if !$0.decomposed.utf8.elementsEqual($1.decomposed.utf8) {
                return $0.decomposed.utf8.lexicographicallyPrecedes($1.decomposed.utf8)
            }
            return $0.name.utf8.lexicographicallyPrecedes($1.name.utf8)
        }.map(\.name)
    }

    private static func directoryHash(_ name: String) -> UInt32 {
        var folded = String.UnicodeScalarView()
        for scalar in name.unicodeScalars {
            if let mapping = caseFolding(scalar.value) {
                for value in mapping {
                    folded.append(Unicode.Scalar(value)!)
                }
            } else {
                folded.append(scalar)
            }
        }
        let normalized = String(folded).decomposedStringWithCanonicalMapping
        var crc = UInt32.max
        for scalar in normalized.unicodeScalars {
            crc ^= scalar.value
            for _ in 0..<32 {
                let polynomial: UInt32 = crc & 1 == 0 ? 0 : 0x82F63B78
                crc = (crc >> 1) ^ polynomial
            }
        }
        return crc & 0x003F_FFFF
    }

    private static func resourceExtension(_ ext: String?) -> String {
        guard let ext else { return "" }
        return ext.hasPrefix(".") ? String(ext.dropFirst()) : ext
    }

    private func findResource(_ name: String?, extension ext: String?, subpath: String?,
                              language: SearchLanguage) -> String? {
        let ext = Self.resourceExtension(ext)
        guard !ext.contains("/"), !ext.utf8.contains(0) else { return nil }
        let directories = searchDirectories(subpath, language: language, includeDevelopmentFallback: true)
        guard let name, !name.isEmpty else {
            guard !ext.isEmpty else { return nil }
            return firstResource(withExtension: ext, in: directories)
        }
        guard !name.hasPrefix("/"), Self.isRelativeResourcePath(name) else { return nil }
        let relative = ext.isEmpty ? name : name + "." + ext
        for directory in directories {
            let candidate = Self.child(relative, of: directory)
            var status = stat()
            if lstat(candidate, &status) == 0 { return candidate }
        }
        return nil
    }

    private func firstResource(withExtension ext: String, in directories: [String]) -> String? {
        for directory in directories {
            if let name = Self.directoryEntries(directory).first(where: { $0.hasSuffix("." + ext) }) {
                return Self.child(name, of: directory)
            }
        }
        return nil
    }

    private func findResources(_ ext: String?, subpath: String?, language: SearchLanguage) -> [String] {
        let ext = Self.resourceExtension(ext)
        guard !ext.contains("/"), !ext.utf8.contains(0) else { return [] }
        func matches(in directories: [String]) -> [String] {
            directories.flatMap { directory in
                Self.directoryEntries(directory).compactMap { name in
                    guard ext.isEmpty || name.hasSuffix("." + ext) else { return nil }
                    return Self.child(name, of: directory)
                }
            }
        }

        let directories = searchDirectories(subpath, language: language, includeDevelopmentFallback: false)
        let resources = matches(in: directories)
        guard resources.isEmpty, case .preferred = language else { return resources }
        let fallback = searchDirectories(subpath, language: language, includeDevelopmentFallback: true)
        return matches(in: Array(fallback.dropFirst(directories.count)))
    }

    private static func resourceURL(at path: String) -> URL {
        URL(fileURLWithPath: path, isDirectory: isDirectory(path))
    }

    open func url(forResource name: String?, withExtension ext: String?) -> URL? {
        url(forResource: name, withExtension: ext, subdirectory: nil)
    }

    open func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?) -> URL? {
        path(forResource: name, ofType: ext, inDirectory: subpath).map(Self.resourceURL(at:))
    }

    open func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?,
                  localization localizationName: String?) -> URL? {
        path(forResource: name, ofType: ext, inDirectory: subpath, forLocalization: localizationName)
            .map(Self.resourceURL(at:))
    }

    open func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?) -> [URL]? {
        paths(forResourcesOfType: ext, inDirectory: subpath).map(Self.resourceURL(at:))
    }

    open func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?,
                   localization localizationName: String?) -> [URL]? {
        paths(forResourcesOfType: ext, inDirectory: subpath, forLocalization: localizationName)
            .map(Self.resourceURL(at:))
    }

    open class func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?,
                        in bundleURL: URL) -> URL? {
        guard bundleURL.isFileURL else { return nil }
        return Bundle(url: bundleURL)?.url(forResource: name, withExtension: ext, subdirectory: subpath)
    }

    open class func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?,
                         in bundleURL: URL) -> [URL]? {
        guard bundleURL.isFileURL else { return nil }
        return Bundle(url: bundleURL)?.urls(forResourcesWithExtension: ext, subdirectory: subpath)
    }

    open func path(forResource name: String?, ofType ext: String?) -> String? {
        path(forResource: name, ofType: ext, inDirectory: nil)
    }

    open func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?) -> String? {
        findResource(name, extension: ext, subpath: subpath, language: .preferred)
    }

    open func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?,
                   forLocalization localizationName: String?) -> String? {
        findResource(name, extension: ext, subpath: subpath, language: .explicit(localizationName))
    }

    open func paths(forResourcesOfType ext: String?, inDirectory subpath: String?) -> [String] {
        findResources(ext, subpath: subpath, language: .preferred)
    }

    open func paths(forResourcesOfType ext: String?, inDirectory subpath: String?,
                    forLocalization localizationName: String?) -> [String] {
        findResources(ext, subpath: subpath, language: .explicit(localizationName))
    }

    open class func path(forResource name: String?, ofType ext: String?, inDirectory bundlePath: String) -> String? {
        Bundle(path: bundlePath)?.path(forResource: name, ofType: ext)
    }

    open class func paths(forResourcesOfType ext: String?, inDirectory bundlePath: String) -> [String] {
        Bundle(path: bundlePath)?.paths(forResourcesOfType: ext, inDirectory: nil) ?? []
    }

    // MARK: Localization

    private struct StringTableKey: Hashable {
        let name: String
        let locale: String?
    }

    private let stringTables = Mutex<[StringTableKey: [String: String]]>([:])

    @objc(localizedStringForKey:value:table:)
    open func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        localizedString(forKey: key, value: value, table: tableName, locale: nil)
    }

    internal func localizedString(forKey key: String, value: String?, table tableName: String?,
                                  locale: Locale?) -> String {
        let name = tableName.flatMap { $0.isEmpty ? nil : $0 } ?? "Localizable"
        let fallback = value.flatMap { $0.isEmpty ? nil : $0 } ?? key
        if !name.hasPrefix("/"), Self.isRelativeResourcePath(name),
           let translation = stringTable(StringTableKey(name: name, locale: locale?.identifier))[key] {
            return translation
        }
        guard UserDefaults.standard.bool(forKey: "NSShowNonLocalizedStrings") else { return fallback }
        let message = "Missing localized string '\(key)' in table '\(name)' of bundle '\(bundlePath)'"
        message.withCString { pointer in
            withVaList([pointer]) { vsyslog(LOG_WARNING, "%s", $0) }
        }
        return fallback.uppercased()
    }

    private func stringTable(_ tableKey: StringTableKey) -> [String: String] {
        if tableKey.name.hasSuffix(".nocache") { return loadStringTable(tableKey) }
        if let cached = stringTables.withLock({ $0[tableKey] }) {
            return cached
        }
        let table = loadStringTable(tableKey)
        return stringTables.withLock { cache in
            if let cached = cache[tableKey] { return cached }
            cache[tableKey] = table
            return table
        }
    }

    private func loadStringTable(_ table: StringTableKey) -> [String: String] {
        let available = localizations
        let preferences = table.locale.map { [$0] } ?? Self.userLanguages
        let selected = Self.match(available, preferences: preferences)
        let language = selected.first ?? developmentLocalization
        let directories = [location.resources] + [language, "Base"].compactMap { name in
            guard let name, Self.isRelativeResourcePath(name), !name.contains("/") else { return nil }
            return Self.child(name + ".lproj", of: location.resources)
        }
        func read(_ path: String, plain: Bool) -> [String: Any]? {
            guard Self.isRegularFile(path) else { return nil }
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else { return [:] }
            // String tables use BOM-marked UTF-16 or UTF-8, apart from binary property lists.
            if plain, !data.starts(with: [0xFF, 0xFE]),
               !data.starts(with: [0xFE, 0xFF]), !data.starts(with: "bplist".utf8),
               data.contains(0) {
                return [:]
            }
            return (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any] ?? [:]
        }

        for directory in directories {
            let plain = read(Self.child(table.name + ".strings", of: directory), plain: true)
            let plural = read(Self.child(table.name + ".stringsdict", of: directory), plain: false)
            guard plain != nil || plural != nil else { continue }
            var strings = plain?.compactMapValues { $0 as? String } ?? [:]
            for (key, entry) in plural ?? [:] {
                if let dictionary = entry as? [String: Any],
                   let format = dictionary["NSStringLocalizedFormatKey"] as? String {
                    strings[key] = LocalizedPluralFormat.register(format, dictionary: dictionary)
                }
            }
            return strings
        }
        return [:]
    }

    open var localizations: [String] {
        let declared = metadata["CFBundleLocalizations"] as? [String] ?? []
        let entries = Self.directoryEntries(location.resources).compactMap { name -> String? in
            guard name.hasSuffix(".lproj"), name.count > 6 else { return nil }
            return String(name.dropLast(6))
        }
        let available = declared + entries
        if available.isEmpty, let developmentLocalization { return [developmentLocalization] }
        return available
    }

    open var preferredLocalizations: [String] {
        let available = localizations
        let matches = Self.match(available, preferences: Self.userLanguages)
        if !matches.isEmpty { return matches }
        return [developmentLocalization ?? available.first ?? "en"]
    }

    open var developmentLocalization: String? {
        guard let language = metadata["CFBundleDevelopmentRegion"] as? String, !language.isEmpty else { return nil }
        return language
    }

    private static var userLanguages: [String] {
        let preferred = Locale.preferredLanguages
        return preferred.isEmpty ? ["en"] : preferred
    }

    open class func preferredLocalizations(from localizationsArray: [String]) -> [String] {
        preferredLocalizations(from: localizationsArray, forPreferences: nil)
    }

    open class func preferredLocalizations(from localizationsArray: [String],
                                           forPreferences preferencesArray: [String]?) -> [String] {
        let matches = match(localizationsArray, preferences: preferencesArray ?? userLanguages)
        if !matches.isEmpty { return matches }
        let english = match(localizationsArray, preferences: ["en"])
        return english.isEmpty ? [localizationsArray.first ?? "en"] : english
    }

    private struct LanguageTag {
        let original: String
        let parts: [String]

        init(_ value: String) {
            original = value
            parts = value.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" }).map(String.init)
        }

        var language: String { parts.first ?? "" }
        var isGeneric: Bool { parts.count == 1 }

        var script: String? {
            Locale.Language(identifier: original).script?.identifier.lowercased()
        }

        var region: String? {
            parts.dropFirst().first { $0.count == 2 || ($0.count == 3 && $0.allSatisfy(\.isNumber)) }
        }
    }

    private static func match(_ available: [String], preferences: [String]) -> [String] {
        let tags = available.map(LanguageTag.init)
        for preference in preferences.map(LanguageTag.init) where !preference.language.isEmpty {
            let candidates = tags.filter { $0.language == preference.language }
            let base = candidates.first(where: \.isGeneric)?.original
            if let exact = candidates.first(where: { $0.parts == preference.parts }) {
                return exact.isGeneric ? [exact.original] : [exact.original] + [base].compactMap { $0 }
            }
            let preferredLanguage = Locale.Language(identifier: preference.original)
            if preference.region != nil, let parent = preferredLanguage.parent,
               parent != Locale.Language(identifier: preference.language) {
                let regional = candidates.filter { $0.region != nil }
                let match = regional.first { Locale.Language(identifier: $0.original) == parent }
                    ?? regional.first { Locale.Language(identifier: $0.original).parent == parent }
                if let match { return [match.original] + [base].compactMap { $0 } }
            }
            if let scriptMatch = candidates.first(where: {
                !$0.isGeneric && $0.region == nil && $0.script == preference.script
            }) {
                return [scriptMatch.original] + [base].compactMap { $0 }
            }
            if let base { return [base] }
            if preference.language == "en", let base = tags.first(where: { $0.language == "base" }) {
                return [base.original]
            }
        }
        return []
    }
}

extension Bundle: @unchecked Sendable {}

@_cdecl("_NashiBundleMetadata_Foundation")
@usableFromInline
func nashiFoundationBundleMetadata() -> UnsafePointer<UInt8> {
    let metadata: StaticString = "Foundation\ncom.apple.Foundation"
    return metadata.utf8Start
}
