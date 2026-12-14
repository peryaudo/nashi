// SPDX-License-Identifier: Apache-2.0
// UserDefaults (docs/spec/Foundation/UserDefaults.md, "Scope"). Declared from
// https://developer.apple.com/documentation/foundation/userdefaults and the pages of its members;
// every body is unimplemented.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSUserDefaults)
open class UserDefaults: NSObject {
    // MARK: Creating a user defaults object

    open class var standard: UserDefaults {
        nashiUnimplemented("UserDefaults.standard")
    }

    public convenience override init() {
        nashiUnimplemented("UserDefaults.init()")
    }

    public init?(suiteName suitename: String?) {
        nashiUnimplemented("UserDefaults.init(suiteName:)")
    }

    @available(iOS, deprecated: 7.0)
    public convenience init?(user username: String) {
        nashiUnimplemented("UserDefaults.init(user:)")
    }

    open class func resetStandardUserDefaults() {
        nashiUnimplemented("UserDefaults.resetStandardUserDefaults()")
    }

    // MARK: Registering default settings

    open func register(defaults registrationDictionary: [String: Any]) {
        nashiUnimplemented("UserDefaults.register(defaults:)")
    }

    // MARK: Getting the value of a key

    open func object(forKey defaultName: String) -> Any? {
        nashiUnimplemented("UserDefaults.object(forKey:)")
    }

    open func bool(forKey defaultName: String) -> Bool {
        nashiUnimplemented("UserDefaults.bool(forKey:)")
    }

    open func integer(forKey defaultName: String) -> Int {
        nashiUnimplemented("UserDefaults.integer(forKey:)")
    }

    open func float(forKey defaultName: String) -> Float {
        nashiUnimplemented("UserDefaults.float(forKey:)")
    }

    open func double(forKey defaultName: String) -> Double {
        nashiUnimplemented("UserDefaults.double(forKey:)")
    }

    open func url(forKey defaultName: String) -> URL? {
        nashiUnimplemented("UserDefaults.url(forKey:)")
    }

    open func string(forKey defaultName: String) -> String? {
        nashiUnimplemented("UserDefaults.string(forKey:)")
    }

    open func stringArray(forKey defaultName: String) -> [String]? {
        nashiUnimplemented("UserDefaults.stringArray(forKey:)")
    }

    open func data(forKey defaultName: String) -> Data? {
        nashiUnimplemented("UserDefaults.data(forKey:)")
    }

    open func array(forKey defaultName: String) -> [Any]? {
        nashiUnimplemented("UserDefaults.array(forKey:)")
    }

    open func dictionary(forKey defaultName: String) -> [String: Any]? {
        nashiUnimplemented("UserDefaults.dictionary(forKey:)")
    }

    open func dictionaryRepresentation() -> [String: Any] {
        nashiUnimplemented("UserDefaults.dictionaryRepresentation()")
    }

    // MARK: Setting the value for a key

    open func set(_ value: Bool, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    open func set(_ value: Int, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    open func set(_ value: Float, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    open func set(_ value: Double, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    open func set(_ url: URL?, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    open func set(_ value: Any?, forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.set(_:forKey:)")
    }

    // MARK: Removing settings values

    open func removeObject(forKey defaultName: String) {
        nashiUnimplemented("UserDefaults.removeObject(forKey:)")
    }

    // MARK: Adding and removing search domains

    open func addSuite(named suiteName: String) {
        nashiUnimplemented("UserDefaults.addSuite(named:)")
    }

    open func removeSuite(named suiteName: String) {
        nashiUnimplemented("UserDefaults.removeSuite(named:)")
    }

    // MARK: Getting the domain names

    public class var argumentDomain: String {
        nashiUnimplemented("UserDefaults.argumentDomain")
    }

    public class var globalDomain: String {
        nashiUnimplemented("UserDefaults.globalDomain")
    }

    public class var registrationDomain: String {
        nashiUnimplemented("UserDefaults.registrationDomain")
    }

    open var volatileDomainNames: [String] {
        nashiUnimplemented("UserDefaults.volatileDomainNames")
    }

    // MARK: Managing domain-specific values

    open func persistentDomain(forName domainName: String) -> [String: Any]? {
        nashiUnimplemented("UserDefaults.persistentDomain(forName:)")
    }

    open func setPersistentDomain(_ domain: [String: Any], forName domainName: String) {
        nashiUnimplemented("UserDefaults.setPersistentDomain(_:forName:)")
    }

    open func volatileDomain(forName domainName: String) -> [String: Any] {
        nashiUnimplemented("UserDefaults.volatileDomain(forName:)")
    }

    open func setVolatileDomain(_ domain: [String: Any], forName domainName: String) {
        nashiUnimplemented("UserDefaults.setVolatileDomain(_:forName:)")
    }

    open func removePersistentDomain(forName domainName: String) {
        nashiUnimplemented("UserDefaults.removePersistentDomain(forName:)")
    }

    open func removeVolatileDomain(forName domainName: String) {
        nashiUnimplemented("UserDefaults.removeVolatileDomain(forName:)")
    }

    @available(iOS, deprecated: 7.0)
    open func persistentDomainNames() -> [Any] {
        nashiUnimplemented("UserDefaults.persistentDomainNames()")
    }

    // MARK: Checking for managed keys

    open func objectIsForced(forKey key: String) -> Bool {
        nashiUnimplemented("UserDefaults.objectIsForced(forKey:)")
    }

    open func objectIsForced(forKey key: String, inDomain domain: String) -> Bool {
        nashiUnimplemented("UserDefaults.objectIsForced(forKey:inDomain:)")
    }

    // MARK: Saving

    open func synchronize() -> Bool {
        nashiUnimplemented("UserDefaults.synchronize()")
    }

    // MARK: Notifications

    public class var didChangeNotification: NSNotification.Name {
        nashiUnimplemented("UserDefaults.didChangeNotification")
    }

    public class var sizeLimitExceededNotification: NSNotification.Name {
        nashiUnimplemented("UserDefaults.sizeLimitExceededNotification")
    }

    @available(iOS, deprecated: 9.3)
    public class var completedInitialCloudSyncNotification: NSNotification.Name {
        nashiUnimplemented("UserDefaults.completedInitialCloudSyncNotification")
    }

    @available(iOS, deprecated: 9.3)
    public class var didChangeCloudAccountsNotification: NSNotification.Name {
        nashiUnimplemented("UserDefaults.didChangeCloudAccountsNotification")
    }

    @available(iOS, deprecated: 9.3)
    public class var noCloudAccountNotification: NSNotification.Name {
        nashiUnimplemented("UserDefaults.noCloudAccountNotification")
    }
}
