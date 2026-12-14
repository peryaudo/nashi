// SPDX-License-Identifier: Apache-2.0

@preconcurrency import Glibc
internal import NashiRuntime

// Directory layout and domain ordering are documented in the SandboxDirectories memo.
package enum SandboxPaths {
    package typealias Directory = FileManager.SearchPathDirectory
    package typealias Domain = FileManager.SearchPathDomainMask

    private static let container: (home: String, standaloneRoot: URL?) = {
        let manager = FileManager.default
        let configuredPath = Platform.getEnvSecure("NASHI_DATA_CONTAINER")
        let temporaryRoot: URL?
        let home: URL
        if let configuredPath {
            precondition(configuredPath.hasPrefix("/"), "NASHI_DATA_CONTAINER must be absolute")
            temporaryRoot = nil
            home = URL(filePath: configuredPath, directoryHint: .isDirectory)
        } else {
            let parent = URL(filePath: String.temporaryDirectoryPath, directoryHint: .isDirectory)
            let root = parent.appending(component: UUID().uuidString, directoryHint: .isDirectory)
            temporaryRoot = root
            home = root.appending(path: "Containers/Data/Application/" + UUID().uuidString,
                                  directoryHint: .isDirectory)
        }
        do {
            if let temporaryRoot {
                try manager.createDirectory(at: temporaryRoot, withIntermediateDirectories: false,
                                            attributes: [.posixPermissions: 0o700])
            }
            for path in ["Documents", "Library/Caches", "Library/Preferences", "tmp", "SystemData"] {
                try manager.createDirectory(at: home.appending(path: path, directoryHint: .isDirectory),
                                            withIntermediateDirectories: true,
                                            attributes: [.posixPermissions: 0o755])
            }
        } catch {
            preconditionFailure("Unable to initialize the application data container: \(error)")
        }
        if temporaryRoot != nil {
            atexit { SandboxPaths.cleanStandaloneContainer() }
        }
        return (home.path, temporaryRoot)
    }()

    private static func cleanStandaloneContainer() {
        if let root = container.standaloneRoot {
            try? FileManager.default.removeItem(at: root)
        }
    }

    package static var home: String { container.home }
    static var temporary: String { home + "/tmp/" }

    private struct PartialMasks {
        var localSystem: [String]? = nil
        var allPublic: [String]? = nil
    }

    private struct Locations {
        var user: [String] = []
        var local: [String] = []
        var network: [String] = []
        var system: [String] = []
        var partialMasks: PartialMasks?
        var allDomainSystem: [String]?

        init(user: [String] = [], local: [String] = [], network: [String] = [],
             system: [String] = [], partialMasks: PartialMasks? = nil,
             allDomainSystem: [String]? = nil) {
            self.user = user
            self.local = local
            self.network = network
            self.system = system
            self.partialMasks = partialMasks
            self.allDomainSystem = allDomainSystem
        }

        init(_ path: String, local: Bool = false, network: Bool = false,
             system: [String] = [], partialMasks: PartialMasks? = nil,
             allDomainSystem: [String]? = nil) {
            self.init(user: ["~/" + path], local: local ? ["/" + path] : [],
                      network: network ? ["/Network/" + path] : [],
                      system: system, partialMasks: partialMasks, allDomainSystem: allDomainSystem)
        }
    }

    private static func locations(for directory: Directory) -> Locations? {
        let system = "/System"
        let app = "/System/Cryptexes/App/System"
        let os = "/System/Cryptexes/OS/System"
        switch directory {
        case .applicationDirectory:
            return Locations("Applications", local: true, network: true,
                             system: ["/Applications", app + "/Applications"],
                             partialMasks: PartialMasks(localSystem: [app + "/Applications"],
                                                        allPublic: [app + "/Applications"]),
                             allDomainSystem: [app + "/Applications", os + "/Applications"])
        case .adminApplicationDirectory:
            return Locations("Applications/Utilities", local: true, network: true,
                             system: ["/Applications/Utilities", app + "/Applications/Utilities"],
                             allDomainSystem: [app + "/Applications/Utilities",
                                               os + "/Applications/Utilities"])
        case .developerApplicationDirectory:
            return Locations("Developer/Applications", local: true, network: true,
                             system: ["/Developer/Applications"], allDomainSystem: [])
        case .demoApplicationDirectory:
            return Locations("Applications/Demos", local: true, network: true,
                             system: ["/Applications/Demos"], allDomainSystem: [])
        case .allApplicationsDirectory:
            let paths = ["Applications", "Applications/Utilities", "Developer/Applications",
                         "Applications/Demos"]
            let appPaths = paths.map { app + "/" + $0 }
            return Locations(user: paths.map { "~/" + $0 }, local: paths.map { "/" + $0 },
                             network: paths.map { "/Network/" + $0 },
                             system: paths.map { "/" + $0 } + appPaths,
                             partialMasks: PartialMasks(localSystem: appPaths, allPublic: appPaths),
                             allDomainSystem: appPaths + paths.map { os + "/" + $0 })
        case .libraryDirectory:
            return Locations("Library", local: true, network: true,
                             system: [system + "/Library", app + "/Library"], partialMasks: PartialMasks(),
                             allDomainSystem: [app + "/Library",
                                               os + "/Library", system + "/Library"])
        case .developerDirectory:
            return Locations("Developer", local: true, network: true, system: ["/Developer"],
                             partialMasks: PartialMasks(localSystem: [], allPublic: []), allDomainSystem: [])
        case .allLibrariesDirectory:
            return Locations(user: ["~/Library", "~/Developer"], local: ["/Library", "/Developer"],
                             network: ["/Network/Library", "/Network/Developer"],
                             system: [system + "/Library", "/Developer",
                                      app + "/Library", app + "/Developer"],
                             partialMasks: PartialMasks(),
                             allDomainSystem: [app + "/Library", app + "/Developer",
                                               os + "/Library", os + "/Developer",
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
                             system: ["/Library/Application Support"], allDomainSystem: [])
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
        case .itemReplacementDirectory, .trashDirectory: return Locations()
        default: return nil
        }
    }

    private static func libraryLocations(
        _ name: String, user: Bool = true, local: Bool = true, network: Bool = false
    ) -> Locations {
        let path = "/Library/" + name
        let base = "/System" + path
        let app = "/System/Cryptexes/App/System" + path
        let os = "/System/Cryptexes/OS/System" + path
        return Locations(user: user ? ["~" + path] : [], local: local ? [path] : [],
                         network: network ? ["/Network" + path] : [],
                         system: [base, app], allDomainSystem: [app, os, base])
    }

    private static let unrecordedUserLocal: Set<Directory> = [
        .applicationDirectory, .allApplicationsDirectory, .libraryDirectory,
        .allLibrariesDirectory, .developerDirectory,
    ]

    package static func search(
        _ directory: Directory, in domain: Domain, expandTilde: Bool, api: String
    ) -> [String] {
        let recordedPaths = locations(for: directory)
        let paths = recordedPaths ?? Locations()
        let system: [String]
        switch domain {
        case [], .userDomainMask, .localDomainMask, .networkDomainMask:
            system = []
        case .systemDomainMask:
            system = paths.system
        case .allDomainsMask:
            system = paths.allDomainSystem ?? paths.system
        case [.userDomainMask, .localDomainMask]:
            guard recordedPaths != nil, !unrecordedUserLocal.contains(directory) else { nashiUnimplemented(api) }
            system = []
        case [.localDomainMask, .networkDomainMask]:
            guard recordedPaths != nil else { nashiUnimplemented(api) }
            system = []
        case [.userDomainMask, .systemDomainMask]:
            guard recordedPaths != nil else { nashiUnimplemented(api) }
            system = paths.system
        default:
            guard let partialMasks = paths.partialMasks else { nashiUnimplemented(api) }
            switch domain {
            case [.userDomainMask, .networkDomainMask]:
                system = []
            case [.networkDomainMask, .systemDomainMask]:
                system = paths.system
            case [.localDomainMask, .systemDomainMask]:
                system = partialMasks.localSystem ?? paths.system
            case [.userDomainMask, .localDomainMask, .networkDomainMask, .systemDomainMask]:
                system = partialMasks.allPublic ?? paths.system
            default:
                nashiUnimplemented(api)
            }
        }

        var result: [String] = []
        if domain.contains(.userDomainMask) {
            result += expandTilde ? paths.user.map { home + $0.dropFirst() } : paths.user
        }
        if domain.contains(.localDomainMask) { result += paths.local }
        if domain.contains(.networkDomainMask) { result += paths.network }
        return result + system
    }

    static func replacementDirectory(for reference: URL, using manager: FileManager) throws -> URL {
        guard reference.isFileURL else { unsupportedLookup() }

        var location = reference.path
        while !location.isEmpty, location != "/", !manager.fileExists(atPath: location) {
            location = location.deletingLastPathComponent()
        }
        let temporaryDirectory = URL(filePath: temporary, directoryHint: .isDirectory)
        let referenceVolume = try manager.attributesOfFileSystem(forPath: location)[.systemNumber] as? UInt
        let temporaryVolume = try manager.attributesOfFileSystem(forPath: temporaryDirectory.path)[.systemNumber] as? UInt
        guard let referenceVolume, referenceVolume == temporaryVolume else {
            unsupportedLookup()
        }

        let directory = temporaryDirectory.appending(component: UUID().uuidString, directoryHint: .isDirectory)
        try manager.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }

    static func unsupportedLookup() -> Never {
        nashiUnimplemented("FileManager.url(for:in:appropriateFor:create:)")
    }

    static func systemLookup(_ directory: Directory) -> String? {
        switch directory {
        case .allApplicationsDirectory: return locations(for: .demoApplicationDirectory)?.system.last
        case .allLibrariesDirectory: return locations(for: .developerDirectory)?.system.last
        default: return locations(for: directory)?.system.first
        }
    }
}
