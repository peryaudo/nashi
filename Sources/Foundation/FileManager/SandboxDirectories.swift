// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import NashiRuntime

// The sandbox directory layout (docs/spec/Foundation/SandboxDirectories.md): the global path
// functions and the members of URL that the vendored value type declares only in Apple's
// framework build. Each page is https://developer.apple.com/documentation/foundation/<name>.

public func NSHomeDirectory() -> String {
    nashiUnimplemented("NSHomeDirectory()")
}

public func NSHomeDirectoryForUser(_ userName: String?) -> String? {
    nashiUnimplemented("NSHomeDirectoryForUser(_:)")
}

public func NSUserName() -> String {
    nashiUnimplemented("NSUserName()")
}

public func NSFullUserName() -> String {
    nashiUnimplemented("NSFullUserName()")
}

public func NSOpenStepRootDirectory() -> String {
    nashiUnimplemented("NSOpenStepRootDirectory()")
}

public func NSSearchPathForDirectoriesInDomains(
    _ directory: FileManager.SearchPathDirectory,
    _ domainMask: FileManager.SearchPathDomainMask,
    _ expandTilde: Bool
) -> [String] {
    nashiUnimplemented("NSSearchPathForDirectoriesInDomains(_:_:_:)")
}

extension URL {
    @available(iOS 16.0, *)
    public init(
        for directory: FileManager.SearchPathDirectory,
        in domain: FileManager.SearchPathDomainMask,
        appropriateFor url: URL? = nil,
        create shouldCreate: Bool = false
    ) throws {
        nashiUnimplemented("URL.init(for:in:appropriateFor:create:)")
    }

    @available(iOS 16.0, *)
    public static var applicationDirectory: URL {
        nashiUnimplemented("URL.applicationDirectory")
    }

    @available(iOS 16.0, *)
    public static var applicationSupportDirectory: URL {
        nashiUnimplemented("URL.applicationSupportDirectory")
    }

    @available(iOS 16.0, *)
    public static var cachesDirectory: URL {
        nashiUnimplemented("URL.cachesDirectory")
    }

    @available(iOS 16.0, *)
    public static var desktopDirectory: URL {
        nashiUnimplemented("URL.desktopDirectory")
    }

    @available(iOS 16.0, *)
    public static var documentsDirectory: URL {
        nashiUnimplemented("URL.documentsDirectory")
    }

    @available(iOS 16.0, *)
    public static var downloadsDirectory: URL {
        nashiUnimplemented("URL.downloadsDirectory")
    }

    @available(iOS 16.0, *)
    public static var libraryDirectory: URL {
        nashiUnimplemented("URL.libraryDirectory")
    }

    @available(iOS 16.0, *)
    public static var moviesDirectory: URL {
        nashiUnimplemented("URL.moviesDirectory")
    }

    @available(iOS 16.0, *)
    public static var musicDirectory: URL {
        nashiUnimplemented("URL.musicDirectory")
    }

    @available(iOS 16.0, *)
    public static var picturesDirectory: URL {
        nashiUnimplemented("URL.picturesDirectory")
    }

    @available(iOS 16.0, *)
    public static var sharedPublicDirectory: URL {
        nashiUnimplemented("URL.sharedPublicDirectory")
    }

    @available(iOS 16.0, *)
    public static var trashDirectory: URL {
        nashiUnimplemented("URL.trashDirectory")
    }

    @available(iOS 16.0, *)
    public static var userDirectory: URL {
        nashiUnimplemented("URL.userDirectory")
    }
}
