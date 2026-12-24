// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The tool cannot give an answer; the text names the input and what is wrong with it.
public struct Failure: Error, Equatable {
    public var message: String
    public init(_ message: String) {
        self.message = message
    }
}

public struct AppTally: Equatable, Sendable {
    public struct Untallied: Equatable, Sendable {
        /// Relative to the app's `src` directory.
        public var path: String
        public var reason: String
    }

    public var name: String
    /// The commit `apps/PINS.json` pins the app to.
    public var commit: String
    public var swiftFiles = 0
    public var untallied: [Untallied] = []
    public var objcSources = 0
    public var headers = 0
    public var symlinks = 0
    public var objcAttributes = 0
    public var objcMembersAttributes = 0
    public var selectors = 0
    public var ifOSiOS = 0
    public var ifCanImportUIKit = 0
    public var imports: [String: Int] = [:]
    public var types: [String: Int] = [:]
    public var members: [String: Int] = [:]
    public var declaredMembers: Set<String> = []
    var propertyTypes: [String: Set<String>] = [:]
}

enum EntryKind: Equatable {
    case regular(size: Int)
    case directory
    case symlink
    case other
}

/// The kind of the entry itself; a symbolic link is never followed.
func entryKind(_ path: String) throws -> EntryKind {
    var status = stat()
    guard lstat(path, &status) == 0 else {
        throw Failure("\(path) cannot be examined (\(String(cString: strerror(errno))))")
    }
    switch status.st_mode & S_IFMT {
    case S_IFREG: return .regular(size: Int(status.st_size))
    case S_IFDIR: return .directory
    case S_IFLNK: return .symlink
    default: return .other
    }
}

func sortedEntries(_ directory: String) throws -> [String] {
    do {
        return try FileManager.default.contentsOfDirectory(atPath: directory).sorted()
    } catch {
        throw Failure("the directory \(directory) cannot be listed")
    }
}

/// What `apps/PINS.json` says of the target apps; the docstring of tools/clone-apps states its format (schema 1).
public struct Pins: Equatable, Sendable {
    public struct App: Equatable, Sendable {
        public var name: String
        public var commit: String
    }

    public static let schema = 1
    public static let maximumBytes = 1024 * 1024

    /// In the order of their names; no private app is among them or among the removed.
    public var pinned: [App]
    public var removed: [String]
    /// The apps marked private: never read, and never named in a report or a failure.
    public var secret: [String] = []

    private struct File: Decodable {
        struct Entry: Decodable {
            var name: String
            var status: String
            var commit: String?
            var isPrivate: Bool

            enum CodingKeys: String, CodingKey {
                case name, status, commit
                case isPrivate = "private"
            }

            init(from decoder: any Decoder) throws {
                let entry = try decoder.container(keyedBy: CodingKeys.self)
                name = try entry.decode(String.self, forKey: .name)
                status = try entry.decode(String.self, forKey: .status)
                commit = try entry.decodeIfPresent(String.self, forKey: .commit)
                isPrivate = entry.contains(.isPrivate)
                // The mark is true where it is stated; anything else may not be read as public.
                if isPrivate, try !entry.decode(Bool.self, forKey: .isPrivate) {
                    throw DecodingError.dataCorruptedError(forKey: .isPrivate, in: entry, debugDescription: "private is not true")
                }
            }
        }
        var schema: Int
        var apps: [Entry]
    }

    public static func read(_ path: String) throws -> Pins {
        guard let kind = try? entryKind(path), case .regular(let size) = kind, size <= maximumBytes,
            let data = FileManager.default.contents(atPath: path)
        else {
            throw Failure("the list of pins \(path) is not a regular file of at most \(maximumBytes) bytes that can be read")
        }
        guard let file = try? JSONDecoder().decode(File.self, from: data) else {
            throw Failure("the list of pins \(path) is not JSON in the format tools/clone-apps documents")
        }
        guard file.schema == schema else {
            throw Failure("the list of pins \(path) has schema \(file.schema); this tool reads schema \(schema)")
        }
        var pins = Pins(pinned: [], removed: [])
        var seen: [String: (name: String, isPrivate: Bool)] = [:]
        for entry in file.apps {
            guard entry.name.range(of: "^[A-Za-z0-9][A-Za-z0-9._-]*$", options: .regularExpression) != nil else {
                throw Failure("the list of pins \(path) names an app outside [A-Za-z0-9._-] or starting with a punctuation mark")
            }
            if let other = seen.updateValue((entry.name, entry.isPrivate), forKey: entry.name.lowercased()) {
                let names = entry.isPrivate || other.isPrivate ? "a private app and another entry, whose names" : "\(other.name) and \(entry.name), which"
                throw Failure("the list of pins \(path) names \(names) are the same or differ only in case")
            }
            let shown = entry.isPrivate ? "a private app" : entry.name
            switch entry.status {
            case "pinned":
                guard let commit = entry.commit, commit.range(of: "^[0-9a-f]{40}$", options: .regularExpression) != nil else {
                    let subject = entry.isPrivate ? shown : "the pinned app \(shown)"
                    throw Failure("the list of pins \(path) gives \(subject) no commit of 40 hexadecimal digits")
                }
                if !entry.isPrivate { pins.pinned.append(App(name: entry.name, commit: commit)) }
            case "removed":
                if !entry.isPrivate { pins.removed.append(entry.name) }
            case "unpinned":
                let subject = entry.isPrivate ? shown : "the app \(shown)"
                throw Failure("the list of pins \(path) has \(subject) unpinned; tools/clone-apps pins it")
            default:
                let subject = entry.isPrivate ? shown : "the app \(shown)"
                throw Failure("the list of pins \(path) gives \(subject) a status that is not pinned, removed, or unpinned")
            }
            if entry.isPrivate { pins.secret.append(entry.name) }
        }
        guard !pins.pinned.isEmpty else {
            throw Failure("the list of pins \(path) pins no app")
        }
        pins.pinned.sort { $0.name < $1.name }
        pins.removed.sort()
        return pins
    }
}

public enum Scan {
    /// A Swift file larger than this stops the run; no hand-written source comes near it.
    public static let maximumSwiftBytes = 64 * 1024 * 1024

    /// One tally per pinned app, in the order of their names. Every pinned app must have its
    /// clone at `directory/<name>/src`, and every directory there must be an app the pins name.
    /// Whatever stands there under a private app's name is left unexamined.
    public static func apps(in directory: String, pins: Pins) throws -> [AppTally] {
        guard try entryKind(directory) == .directory else {
            throw Failure("the apps directory \(directory) is not a directory")
        }
        let named = Set(pins.pinned.map(\.name)).union(pins.removed)
        let secret = Set(pins.secret.map { $0.lowercased() })
        for name in try sortedEntries(directory) where !secret.contains(name.lowercased()) {
            let path = directory + "/" + name
            switch try entryKind(path) {
            case .regular:
                continue
            case .symlink, .other:
                throw Failure("\(path) is neither an app directory nor a regular file")
            case .directory:
                guard named.contains(name) else {
                    throw Failure("the directory \(path) is not an app the list of pins names")
                }
            }
        }
        return try pins.pinned.map { try app(named: $0.name, commit: $0.commit, source: directory + "/" + $0.name + "/src") }
    }

    /// How many of the pinned apps have anything at `directory/<name>/src`.
    public static func clones(in directory: String, pins: Pins) -> Int {
        pins.pinned.count(where: { (try? entryKind(directory + "/" + $0.name + "/src")) != nil })
    }

    /// The tally of the source tree at `source`, which must be a directory and not a link to one.
    public static func app(named name: String, commit: String, source: String, selectedPaths: Set<String>? = nil, perFile: (([AppTally]) -> Void)? = nil) throws -> AppTally {
        guard let kind = try? entryKind(source) else {
            throw Failure("the app \(name) has no source directory \(source) that can be examined")
        }
        guard kind == .directory else {
            throw Failure("the source directory \(source) of the app \(name) is not a directory")
        }
        var tally = AppTally(name: name, commit: commit)
        var files: [FileFacts] = []
        var paths: [String] = []
        var pending = [""]
        while let relative = pending.popLast() {
            let directory = relative.isEmpty ? source : source + "/" + relative
            for entry in try sortedEntries(directory).reversed() where entry != ".git" {
                let path = directory + "/" + entry
                let shown = relative.isEmpty ? entry : relative + "/" + entry
                switch try entryKind(path) {
                case .directory:
                    // Build output of a build in the clone, not the app's source (README.md).
                    if entry != ".build" { pending.append(shown) }
                case .symlink:
                    tally.symlinks += 1
                case .other:
                    throw Failure("\(path) is not a regular file, a directory, or a symbolic link")
                case .regular(let size):
                    if let selectedPaths, !selectedPaths.contains(shown) { continue }
                    switch (entry as NSString).pathExtension.lowercased() {
                    case "m", "mm":
                        tally.objcSources += 1
                    case "h":
                        tally.headers += 1
                    case "swift":
                        guard size <= maximumSwiftBytes else {
                            throw Failure("\(path) is larger than \(maximumSwiftBytes) bytes")
                        }
                        guard let data = FileManager.default.contents(atPath: path) else {
                            throw Failure("\(path) cannot be read")
                        }
                        guard let text = String(data: data, encoding: .utf8) else {
                            tally.untallied.append(.init(path: shown, reason: "not UTF-8"))
                            continue
                        }
                        guard let facts = FileFacts.collect(source: text, extendedReferences: perFile != nil) else {
                            tally.untallied.append(.init(path: shown, reason: "syntax errors"))
                            continue
                        }
                        tally.swiftFiles += 1
                        files.append(facts)
                        paths.append(shown)
                    default:
                        continue
                    }
                }
            }
        }
        if let selectedPaths, selectedPaths != Set(paths).union(tally.untallied.map(\.path)) {
            throw Failure("selected sources are missing or are not Swift files in \(source)")
        }
        tally.untallied.sort { $0.path < $1.path }
        resolve(files, into: &tally)
        if let perFile {
            perFile(zip(paths, files).map { path, facts in
                var row = AppTally(name: path, commit: commit)
                resolve([facts], into: &row, scope: files)
                return row
            })
        }
        return tally
    }

    /// Sums the files of one app, leaving out references to the types the app itself declares.
    static func resolve(_ files: [FileFacts], into tally: inout AppTally, scope: [FileFacts]? = nil) {
        var topLevel: Set<String> = []
        var nested: [String: Set<String>] = [:]
        var inherited: [String: Set<String>] = [:]
        var attributes: [String: Set<String>] = [:]
        var propertyTypes: [String: Set<String>] = [:]
        var declaredMemberStems: Set<String> = []
        for file in scope ?? files {
            topLevel.formUnion(file.topLevelTypes)
            nested.merge(file.nestedTypes) { $0.union($1) }
            inherited.merge(file.inheritedTypes) { $0.union($1) }
            attributes.merge(file.typeAttributes) { $0.union($1) }
            propertyTypes.merge(file.propertyTypes) { $0.union($1) }
            declaredMemberStems.formUnion(file.declaredMembers.map { String($0.prefix { $0 != "(" }) })
        }
        func declares(_ owner: String, member: String) -> Bool {
            let stem = owner + "." + member
            return declaredMemberStems.contains(stem) || declaredMemberStems.contains { $0.hasSuffix("." + stem) }
        }
        func propertyType(_ owner: String, member: String) -> String? {
            let key = owner + "." + member
            let types = propertyTypes[key] ?? Set(propertyTypes.filter { $0.key.hasSuffix("." + key) }.values.flatMap { $0 })
            return types.count == 1 ? types.first : nil
        }
        func aliasTarget(_ owner: String, member: String) -> String? {
            var current = owner
            var visited: Set<String> = []
            while visited.insert(current).inserted {
                let type = current.replacingOccurrences(of: "<>", with: "")
                if declares(type, member: member) { return nil }
                guard let target = propertyType(type, member: "<alias>") else {
                    return current == owner ? nil : current
                }
                current = target
            }
            return nil
        }
        func isOwn(_ reference: ScopedName) -> Bool {
            let root = String(reference.name.prefix { $0 != "." && $0 != "<" })
            return topLevel.contains(root) || reference.enclosing.contains { nested[$0]?.contains(root) ?? false }
        }
        for file in files {
            tally.objcAttributes += file.objcAttributes
            tally.objcMembersAttributes += file.objcMembersAttributes
            tally.selectors += file.selectors
            tally.ifOSiOS += file.ifOSiOS
            tally.ifCanImportUIKit += file.ifCanImportUIKit
            tally.declaredMembers.formUnion(file.declaredMembers)
            tally.propertyTypes.merge(file.propertyTypes) { $0.union($1) }
            tally.imports.merge(file.imports, uniquingKeysWith: +)
            for (reference, count) in file.typeReferences where !isOwn(reference) {
                tally.types[reference.name, default: 0] += count
            }
            for (original, count) in file.memberReferences {
                var reference = original
                let expected = reference.name.hasPrefix("=")
                let bareExtension = reference.name.hasPrefix("~")
                let marker = expected ? "=" : bareExtension ? "~" : ""
                if expected || bareExtension { reference.name.removeFirst() }
                if bareExtension, let separator = reference.name.range(of: "..") {
                    let owner = String(reference.name[..<separator.lowerBound])
                    let member = String(reference.name[separator.upperBound...])
                    if declares(owner, member: member) { continue }
                    if let target = aliasTarget(owner, member: member) {
                        reference.name = target + ".." + member
                    }
                    if isOwn(reference) { continue }
                    tally.members[marker + reference.name, default: 0] += count
                    continue
                }
                if let separator = reference.name.range(of: "..") {
                    let owner = String(reference.name[..<separator.lowerBound])
                    var tail = reference.name[separator.upperBound...]
                    let rootType: String?
                    let bare = owner.first?.isLowercase == true && !owner.contains(".")
                    if bare {
                        let types = Set(reference.enclosing.compactMap { propertyType($0, member: owner) })
                        rootType = types.count == 1 ? types.first : nil
                    } else if tail.hasPrefix("."), !owner.contains("("), let dot = owner.lastIndex(of: ".") {
                        rootType = propertyType(String(owner[..<dot]), member: String(owner[owner.index(after: dot)...]))
                    } else {
                        rootType = nil
                    }
                    if var rootType {
                        if expected && (rootType.hasSuffix("?") || rootType.hasSuffix("!")) { rootType.removeLast() }
                        if bare && tail.hasPrefix(".") {
                            reference.name = rootType.split(separator: ".").joined(separator: ".") + "..." + tail.drop(while: { $0 == "." })
                        } else {
                            tail = tail.drop(while: { $0 == "." })
                            reference.name = rootType + ".." + tail
                        }
                    }
                }
                if let separator = reference.name.range(of: "..") {
                    let owner = String(reference.name[..<separator.lowerBound])
                    let tail = reference.name[separator.upperBound...]
                    let member = String(tail.drop(while: { $0 == "." }).prefix { $0 != "(" })
                    if let target = aliasTarget(owner, member: member) {
                        let directExtensionCall = reference.enclosing.contains(owner) && tail.hasPrefix(".") && !tail.hasPrefix("..")
                        reference.name = target + ".." + (directExtensionCall ? String(tail.dropFirst()) : String(tail))
                    }
                } else if let initializer = reference.name.range(of: ".init(") {
                    let owner = String(reference.name[..<initializer.lowerBound])
                    if let target = aliasTarget(owner, member: "init") {
                        reference.name = target.replacingOccurrences(of: "<>", with: "") + reference.name[initializer.lowerBound...]
                    }
                }
                let bareRoot = reference.name.components(separatedBy: "..").first ?? reference.name
                if bareRoot.first?.isLowercase == true, !bareRoot.contains("."), !bareRoot.contains("(") {
                    let suffix = String(reference.name.dropFirst(bareRoot.count))
                    let ownProperty = reference.enclosing.contains { declares($0, member: bareRoot) }
                    let attached = Set(reference.enclosing.flatMap { attributes[$0, default: []] })
                    if !ownProperty, attached.count == 1, let attribute = attached.first {
                        tally.members[marker + "@" + attribute + "." + bareRoot + suffix, default: 0] += count
                    } else if suffix.hasPrefix("..") {
                        let externalOwners = reference.enclosing.filter { owner in
                            !topLevel.contains(owner) && !nested.values.contains { $0.contains(owner) }
                        }
                        let tail = suffix.drop(while: { $0 == "." })
                        if !ownProperty, externalOwners.count == 1, let owner = externalOwners.first {
                            tally.members[marker + owner + "." + bareRoot + "..." + tail, default: 0] += count
                        } else {
                            tally.members[marker + "." + tail, default: 0] += count
                        }
                    } else if !ownProperty {
                        tally.members[marker + reference.name, default: 0] += count
                    }
                } else if reference.name.contains("..") && reference.name.components(separatedBy: "..").first?.contains("(") == true {
                    tally.members[marker + reference.name, default: 0] += count
                } else if isOwn(reference), let separator = reference.name.range(of: "..") {
                    let owner = String(reference.name[..<separator.lowerBound]).replacingOccurrences(of: "<>", with: "")
                    let bases = inherited[owner, default: []].subtracting(topLevel)
                    let tail = reference.name[separator.upperBound...]
                    if tail.hasPrefix("."), !tail.hasPrefix(".."), let dot = owner.firstIndex(of: ".") {
                        let root = String(owner[..<dot])
                        let property = String(owner[owner.index(after: dot)...].prefix { $0 != "." })
                        if propertyType(root, member: property) != nil {
                            // Retain the written chain when its first property has a known
                            // app declaration. The report can follow subsequent results.
                            tally.members[marker + reference.name, default: 0] += count
                            continue
                        }
                    }
                    let memberTail = tail.drop(while: { $0 == "." })
                    let member = String(memberTail.prefix { $0 != "(" })
                    let constructor = tail.hasPrefix("..")
                    let backingStorage = member.hasPrefix("_") && declares(owner, member: String(member.dropFirst()))
                        && propertyType(owner, member: member) != nil
                    if backingStorage && !expected && !tail.hasPrefix(".") && member == memberTail {
                        continue
                    }
                    let appMember = declares(owner, member: member) || bases.contains { declares($0, member: member) }
                        || (member.hasPrefix("_") && declares(owner, member: String(member.dropFirst())))
                    let prefix = !expected && (!tail.hasPrefix(".") || constructor) && bases.count == 1 && !appMember
                        ? bases.first! + (constructor ? "..." : ".") : ""
                    tally.members[marker + prefix + "." + memberTail, default: 0] += count
                } else if reference.name.hasPrefix(".") || !isOwn(reference) {
                    tally.members[marker + reference.name, default: 0] += count
                }
            }
        }
    }
}
