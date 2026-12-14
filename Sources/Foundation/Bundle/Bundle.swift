// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/Bundle (docs/spec/Foundation/Bundle.md), from
// https://developer.apple.com/documentation/foundation/bundle and the pages of its members.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSBundle)
open class Bundle: NSObject {
    // MARK: Standard bundle object and creation

    open class var main: Bundle {
        nashiUnimplemented("Bundle.main")
    }

    public init?(path: String) {
        nashiUnimplemented("Bundle.init(path:)")
    }

    public convenience init?(url: URL) {
        nashiUnimplemented("Bundle.init(url:)")
    }

    public init(for aClass: AnyClass) {
        nashiUnimplemented("Bundle.init(for:)")
    }

    // MARK: Bundle information

    open var bundleIdentifier: String? {
        nashiUnimplemented("Bundle.bundleIdentifier")
    }

    open var bundlePath: String {
        nashiUnimplemented("Bundle.bundlePath")
    }

    open var bundleURL: URL {
        nashiUnimplemented("Bundle.bundleURL")
    }

    open var infoDictionary: [String: Any]? {
        nashiUnimplemented("Bundle.infoDictionary")
    }

    open var localizedInfoDictionary: [String: Any]? {
        nashiUnimplemented("Bundle.localizedInfoDictionary")
    }

    open func object(forInfoDictionaryKey key: String) -> Any? {
        nashiUnimplemented("Bundle.object(forInfoDictionaryKey:)")
    }

    // MARK: Standard bundle directories

    open var resourcePath: String? {
        nashiUnimplemented("Bundle.resourcePath")
    }

    open var resourceURL: URL? {
        nashiUnimplemented("Bundle.resourceURL")
    }

    open var executablePath: String? {
        nashiUnimplemented("Bundle.executablePath")
    }

    open var executableURL: URL? {
        nashiUnimplemented("Bundle.executableURL")
    }

    open var privateFrameworksPath: String? {
        nashiUnimplemented("Bundle.privateFrameworksPath")
    }

    open var privateFrameworksURL: URL? {
        nashiUnimplemented("Bundle.privateFrameworksURL")
    }

    open var sharedFrameworksPath: String? {
        nashiUnimplemented("Bundle.sharedFrameworksPath")
    }

    open var sharedFrameworksURL: URL? {
        nashiUnimplemented("Bundle.sharedFrameworksURL")
    }

    open var sharedSupportPath: String? {
        nashiUnimplemented("Bundle.sharedSupportPath")
    }

    open var sharedSupportURL: URL? {
        nashiUnimplemented("Bundle.sharedSupportURL")
    }

    open var builtInPlugInsPath: String? {
        nashiUnimplemented("Bundle.builtInPlugInsPath")
    }

    open var builtInPlugInsURL: URL? {
        nashiUnimplemented("Bundle.builtInPlugInsURL")
    }

    open func path(forAuxiliaryExecutable executableName: String) -> String? {
        nashiUnimplemented("Bundle.path(forAuxiliaryExecutable:)")
    }

    open func url(forAuxiliaryExecutable executableName: String) -> URL? {
        nashiUnimplemented("Bundle.url(forAuxiliaryExecutable:)")
    }

    // MARK: Finding resource files (URLs)

    open func url(forResource name: String?, withExtension ext: String?) -> URL? {
        nashiUnimplemented("Bundle.url(forResource:withExtension:)")
    }

    open func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?) -> URL? {
        nashiUnimplemented("Bundle.url(forResource:withExtension:subdirectory:)")
    }

    open func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?,
                  localization localizationName: String?) -> URL? {
        nashiUnimplemented("Bundle.url(forResource:withExtension:subdirectory:localization:)")
    }

    open func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?) -> [URL]? {
        nashiUnimplemented("Bundle.urls(forResourcesWithExtension:subdirectory:)")
    }

    open func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?,
                   localization localizationName: String?) -> [URL]? {
        nashiUnimplemented("Bundle.urls(forResourcesWithExtension:subdirectory:localization:)")
    }

    open class func url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?,
                        in bundleURL: URL) -> URL? {
        nashiUnimplemented("Bundle.url(forResource:withExtension:subdirectory:in:)")
    }

    open class func urls(forResourcesWithExtension ext: String?, subdirectory subpath: String?,
                         in bundleURL: URL) -> [URL]? {
        nashiUnimplemented("Bundle.urls(forResourcesWithExtension:subdirectory:in:)")
    }

    // MARK: Finding resource files (paths)

    open func path(forResource name: String?, ofType ext: String?) -> String? {
        nashiUnimplemented("Bundle.path(forResource:ofType:)")
    }

    open func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?) -> String? {
        nashiUnimplemented("Bundle.path(forResource:ofType:inDirectory:)")
    }

    open func path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?,
                   forLocalization localizationName: String?) -> String? {
        nashiUnimplemented("Bundle.path(forResource:ofType:inDirectory:forLocalization:)")
    }

    open func paths(forResourcesOfType ext: String?, inDirectory subpath: String?) -> [String] {
        nashiUnimplemented("Bundle.paths(forResourcesOfType:inDirectory:)")
    }

    open func paths(forResourcesOfType ext: String?, inDirectory subpath: String?,
                    forLocalization localizationName: String?) -> [String] {
        nashiUnimplemented("Bundle.paths(forResourcesOfType:inDirectory:forLocalization:)")
    }

    open class func path(forResource name: String?, ofType ext: String?, inDirectory bundlePath: String) -> String? {
        nashiUnimplemented("Bundle.path(forResource:ofType:inDirectory:)")
    }

    open class func paths(forResourcesOfType ext: String?, inDirectory bundlePath: String) -> [String] {
        nashiUnimplemented("Bundle.paths(forResourcesOfType:inDirectory:)")
    }

    // MARK: Localization information

    open var localizations: [String] {
        nashiUnimplemented("Bundle.localizations")
    }

    open var preferredLocalizations: [String] {
        nashiUnimplemented("Bundle.preferredLocalizations")
    }

    open var developmentLocalization: String? {
        nashiUnimplemented("Bundle.developmentLocalization")
    }

    open class func preferredLocalizations(from localizationsArray: [String]) -> [String] {
        nashiUnimplemented("Bundle.preferredLocalizations(from:)")
    }

    open class func preferredLocalizations(from localizationsArray: [String],
                                           forPreferences preferencesArray: [String]?) -> [String] {
        nashiUnimplemented("Bundle.preferredLocalizations(from:forPreferences:)")
    }
}

extension Bundle: @unchecked Sendable {}
