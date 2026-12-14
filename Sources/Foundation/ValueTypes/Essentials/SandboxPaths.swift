// SPDX-License-Identifier: Apache-2.0

@preconcurrency import Glibc

// Directory layout and domain ordering are documented in the SandboxDirectories memo.
package enum SandboxPaths {
    package typealias Directory = FileManager.SearchPathDirectory
    package typealias Domain = FileManager.SearchPathDomainMask

    private static let container: (root: URL, home: String) = {
        let manager = FileManager.default
        let parent = URL(filePath: String.temporaryDirectoryPath, directoryHint: .isDirectory)
        let root = parent.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        let home = root.appending(path: "Containers/Data/Application/" + UUID().uuidString,
                                  directoryHint: .isDirectory)
        do {
            try manager.createDirectory(at: root, withIntermediateDirectories: false,
                                        attributes: [.posixPermissions: 0o700])
            do {
                for path in ["Documents", "Library/Caches", "Library/Preferences", "tmp", "SystemData"] {
                    try manager.createDirectory(at: home.appending(path: path, directoryHint: .isDirectory),
                                                withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o755])
                }
            } catch {
                try? manager.removeItem(at: root)
                throw error
            }
        } catch {
            preconditionFailure("Unable to initialize the application data container: \(error)")
        }
        atexit { try? FileManager.default.removeItem(at: SandboxPaths.container.root) }
        return (root, home.path)
    }()

    package static var home: String { container.home }
    static var temporary: String { home + "/tmp/" }

    private struct Locations {
        var user: [String] = []
        var local: [String] = []
        var network: [String] = []
        var system: [String] = []
        var allDomainSystem: [String]? = nil

        init(user: [String] = [], local: [String] = [], network: [String] = [],
             system: [String] = [], allDomainSystem: [String]? = nil) {
            self.user = user
            self.local = local
            self.network = network
            self.system = system
            self.allDomainSystem = allDomainSystem
        }

        init(_ path: String, local: Bool = false, network: Bool = false,
             system: [String] = [], allDomainSystem: [String]? = nil) {
            self.init(user: ["~/" + path], local: local ? ["/" + path] : [],
                      network: network ? ["/Network/" + path] : [],
                      system: system, allDomainSystem: allDomainSystem)
        }
    }

    private static func locations(for directory: Directory) -> Locations {
        let system = "/System"
        let cryptex = "/System/Cryptexes/OS"
        switch directory {
        case .applicationDirectory:
            return Locations("Applications", local: true, network: true,
                             system: ["/Applications", system + "/Applications"],
                             allDomainSystem: [cryptex + "/System/Applications", system + "/Applications"])
        case .adminApplicationDirectory:
            return Locations("Applications/Utilities", local: true, network: true,
                             system: ["/Applications/Utilities", system + "/Applications/Utilities"],
                             allDomainSystem: [cryptex + "/System/Applications/Utilities",
                                               system + "/Applications/Utilities"])
        case .developerApplicationDirectory:
            return Locations("Developer/Applications", local: true, network: true,
                             system: ["/Developer/Applications"], allDomainSystem: [])
        case .demoApplicationDirectory:
            return Locations("Applications/Demos", local: true, network: true,
                             system: ["/Applications/Demos"], allDomainSystem: [])
        case .allApplicationsDirectory:
            let paths = ["Applications", "Applications/Utilities", "Developer/Applications",
                         "Applications/Demos"]
            return Locations(user: paths.map { "~/" + $0 }, local: paths.map { "/" + $0 },
                             network: paths.map { "/Network/" + $0 },
                             system: paths.map { "/" + $0 } + paths.map { system + "/" + $0 },
                             allDomainSystem: paths.map { cryptex + "/System/" + $0 }
                                 + paths.map { system + "/" + $0 })
        case .libraryDirectory:
            return Locations("Library", local: true, network: true,
                             system: [system + "/Library", cryptex + "/System/Library"],
                             allDomainSystem: ["/System/Cryptexes/App/System/Library",
                                               cryptex + "/System/Library", system + "/Library"])
        case .developerDirectory:
            return Locations("Developer", local: true, network: true, system: ["/Developer"], allDomainSystem: [])
        case .allLibrariesDirectory:
            return Locations(user: ["~/Library", "~/Developer"], local: ["/Library", "/Developer"],
                             network: ["/Network/Library", "/Network/Developer"],
                             system: [system + "/Library", "/Developer",
                                      cryptex + "/System/Library", system + "/Developer"],
                             allDomainSystem: [cryptex + "/System/Library", cryptex + "/System/Developer",
                                               system + "/Library", system + "/Developer",
                                               system + "/Library", "/Developer"])
        case .userDirectory:
            return Locations(local: ["/Users"], network: ["/Network/Users"])
        case .documentationDirectory:
            return libraryLocations("Documentation", network: true)
        case .coreServiceDirectory:
            return libraryLocations("CoreServices", user: false, local: false)
        case .inputMethodsDirectory:
            return libraryLocations("Input Methods", network: true)
        case .preferencePanesDirectory:
            return libraryLocations("PreferencePanes")
        case .printerDescriptionDirectory:
            return libraryLocations("Printers/PPDs", user: false, local: false)
        case .applicationSupportDirectory:
            return Locations("Library/Application Support", local: true, network: true,
                             system: [system + "/Library/Application Support"], allDomainSystem: [])
        case .cachesDirectory:
            return Locations("Library/Caches", local: true, system: [system + "/Library/Caches"])
        case .autosavedInformationDirectory: return Locations("Library/Autosave Information")
        case .documentDirectory: return Locations("Documents")
        case .desktopDirectory: return Locations("Desktop")
        case .downloadsDirectory: return Locations("Downloads")
        case .moviesDirectory: return Locations("Movies")
        case .musicDirectory: return Locations("Music")
        case .picturesDirectory: return Locations("Pictures")
        case .sharedPublicDirectory: return Locations("Public")
        default: return Locations()
        }
    }

    private static func libraryLocations(
        _ name: String, user: Bool = true, local: Bool = true, network: Bool = false
    ) -> Locations {
        let path = "/Library/" + name
        let base = "/System" + path
        let overlay = "/System/Cryptexes/OS/System" + path
        return Locations(user: user ? ["~" + path] : [], local: local ? [path] : [],
                         network: network ? ["/Network" + path] : [],
                         system: [base, overlay], allDomainSystem: ["/System/Cryptexes/App/System" + path, overlay, base])
    }

    package static func search(_ directory: Directory, in domain: Domain, expandTilde: Bool) -> [String] {
        let paths = locations(for: directory)
        var result: [String] = []
        if domain.contains(.userDomainMask) {
            result += expandTilde ? paths.user.map { home + $0.dropFirst() } : paths.user
        }
        if domain.contains(.localDomainMask) { result += paths.local }
        if domain.contains(.networkDomainMask) { result += paths.network }
        if domain.contains(.systemDomainMask) {
            result += domain == .allDomainsMask ? paths.allDomainSystem ?? paths.system : paths.system
        }
        return result
    }

    static func replacementDirectory(for reference: URL, using manager: FileManager) throws -> URL {
        guard reference.isFileURL else { throw CocoaError(.fileReadUnsupportedScheme) }

        var location = reference.path
        while !location.isEmpty, location != "/", !manager.fileExists(atPath: location) {
            location = location.deletingLastPathComponent()
        }
        let temporaryDirectory = URL(filePath: temporary, directoryHint: .isDirectory)
        let referenceVolume = try manager.attributesOfFileSystem(forPath: location)[.systemNumber] as? UInt
        let temporaryVolume = try manager.attributesOfFileSystem(forPath: temporaryDirectory.path)[.systemNumber] as? UInt
        guard let referenceVolume, referenceVolume == temporaryVolume else {
            throw CocoaError.errorWithFilePath(.fileWriteNoPermission, location)
        }

        let directory = temporaryDirectory.appending(component: UUID().uuidString, directoryHint: .isDirectory)
        try manager.createDirectory(at: directory, withIntermediateDirectories: false,
                                    attributes: [.posixPermissions: 0o700])
        return directory
    }

    static func systemLookup(_ directory: Directory) -> String? {
        switch directory {
        case .allApplicationsDirectory: return locations(for: .demoApplicationDirectory).system.last
        case .allLibrariesDirectory: return locations(for: .developerDirectory).system.last
        default: return locations(for: directory).system.first
        }
    }
}
