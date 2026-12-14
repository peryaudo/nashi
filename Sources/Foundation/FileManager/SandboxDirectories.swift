// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

// The sandbox directory layout (docs/spec/Foundation/SandboxDirectories.md): the global path
// functions and the members of URL that the vendored value type declares only in Apple's
// framework build. Each page is https://developer.apple.com/documentation/foundation/<name>.

public func NSHomeDirectory() -> String {
    SandboxPaths.home
}

public func NSHomeDirectoryForUser(_ userName: String?) -> String? {
    NSHomeDirectory()
}

public func NSUserName() -> String {
    ""
}

public func NSFullUserName() -> String {
    ""
}

public func NSOpenStepRootDirectory() -> String {
    "/"
}

public func NSSearchPathForDirectoriesInDomains(
    _ directory: FileManager.SearchPathDirectory,
    _ domainMask: FileManager.SearchPathDomainMask,
    _ expandTilde: Bool
) -> [String] {
    SandboxPaths.search(directory, in: domainMask, expandTilde: expandTilde,
                        api: "NSSearchPathForDirectoriesInDomains(_:_:_:)")
}

extension URL {
    @available(iOS 16.0, *)
    public init(
        for directory: FileManager.SearchPathDirectory,
        in domain: FileManager.SearchPathDomainMask,
        appropriateFor url: URL? = nil,
        create shouldCreate: Bool = false
    ) throws {
        self = try FileManager.default.url(for: directory, in: domain, appropriateFor: url, create: shouldCreate)
    }

    @available(iOS 16.0, *)
    public static var applicationDirectory: URL {
        FileManager.default.urls(for: .applicationDirectory, in: .localDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var applicationSupportDirectory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var cachesDirectory: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var desktopDirectory: URL {
        FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var downloadsDirectory: URL {
        FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var libraryDirectory: URL {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var moviesDirectory: URL {
        FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var musicDirectory: URL {
        FileManager.default.urls(for: .musicDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var picturesDirectory: URL {
        FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var sharedPublicDirectory: URL {
        FileManager.default.urls(for: .sharedPublicDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var trashDirectory: URL {
        FileManager.default.urls(for: .trashDirectory, in: .userDomainMask).first!
    }

    @available(iOS 16.0, *)
    public static var userDirectory: URL {
        FileManager.default.urls(for: .userDirectory, in: .localDomainMask).first!
    }
}
