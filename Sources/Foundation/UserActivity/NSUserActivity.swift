// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/NSUserActivity (docs/spec/Foundation/NSUserActivity.md),
// from https://developer.apple.com/documentation/foundation/nsuseractivity,
// https://developer.apple.com/documentation/foundation/nsuseractivitydelegate and the pages of
// their members. The Objective-C selectors are the ones those pages give for Objective-C.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public typealias NSUserActivityPersistentIdentifier = String

public var NSUserActivityTypeBrowsingWeb: String {
    nashiUnimplemented("NSUserActivityTypeBrowsingWeb")
}

@objc public protocol NSUserActivityDelegate: NSObjectProtocol {
    @objc(userActivityWillSave:)
    optional func userActivityWillSave(_ userActivity: NSUserActivity)

    @objc(userActivityWasContinued:)
    optional func userActivityWasContinued(_ userActivity: NSUserActivity)

    @objc(userActivity:didReceiveInputStream:outputStream:)
    optional func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream)
}

@objc(NSUserActivity)
open class NSUserActivity: NSObject {
    @objc(initWithActivityType:)
    public init(activityType: String) {
        nashiUnimplemented("NSUserActivity.init(activityType:)")
    }

    @available(iOS, introduced: 8.0, deprecated: 10.0)
    public convenience override init() {
        nashiUnimplemented("NSUserActivity.init()")
    }

    open var delegate: (any NSUserActivityDelegate)? {
        get { nashiUnimplemented("NSUserActivity.delegate") }
        set { nashiUnimplemented("NSUserActivity.delegate") }
    }

    open var activityType: String {
        nashiUnimplemented("NSUserActivity.activityType")
    }

    open var title: String? {
        get { nashiUnimplemented("NSUserActivity.title") }
        set { nashiUnimplemented("NSUserActivity.title") }
    }

    open var keywords: Set<String> {
        get { nashiUnimplemented("NSUserActivity.keywords") }
        set { nashiUnimplemented("NSUserActivity.keywords") }
    }

    open var persistentIdentifier: NSUserActivityPersistentIdentifier? {
        get { nashiUnimplemented("NSUserActivity.persistentIdentifier") }
        set { nashiUnimplemented("NSUserActivity.persistentIdentifier") }
    }

    open var isEligibleForHandoff: Bool {
        get { nashiUnimplemented("NSUserActivity.isEligibleForHandoff") }
        set { nashiUnimplemented("NSUserActivity.isEligibleForHandoff") }
    }

    open var isEligibleForSearch: Bool {
        get { nashiUnimplemented("NSUserActivity.isEligibleForSearch") }
        set { nashiUnimplemented("NSUserActivity.isEligibleForSearch") }
    }

    open var isEligibleForPublicIndexing: Bool {
        get { nashiUnimplemented("NSUserActivity.isEligibleForPublicIndexing") }
        set { nashiUnimplemented("NSUserActivity.isEligibleForPublicIndexing") }
    }

    open var isEligibleForPrediction: Bool {
        get { nashiUnimplemented("NSUserActivity.isEligibleForPrediction") }
        set { nashiUnimplemented("NSUserActivity.isEligibleForPrediction") }
    }

    open var expirationDate: Date? {
        get { nashiUnimplemented("NSUserActivity.expirationDate") }
        set { nashiUnimplemented("NSUserActivity.expirationDate") }
    }

    open var targetContentIdentifier: String? {
        get { nashiUnimplemented("NSUserActivity.targetContentIdentifier") }
        set { nashiUnimplemented("NSUserActivity.targetContentIdentifier") }
    }

    open var webpageURL: URL? {
        get { nashiUnimplemented("NSUserActivity.webpageURL") }
        set { nashiUnimplemented("NSUserActivity.webpageURL") }
    }

    open var referrerURL: URL? {
        get { nashiUnimplemented("NSUserActivity.referrerURL") }
        set { nashiUnimplemented("NSUserActivity.referrerURL") }
    }

    open var userInfo: [AnyHashable: Any]? {
        get { nashiUnimplemented("NSUserActivity.userInfo") }
        set { nashiUnimplemented("NSUserActivity.userInfo") }
    }

    @objc(addUserInfoEntriesFromDictionary:)
    open func addUserInfoEntries(from otherDictionary: [AnyHashable: Any]) {
        nashiUnimplemented("NSUserActivity.addUserInfoEntries(from:)")
    }

    open var requiredUserInfoKeys: Set<String>? {
        get { nashiUnimplemented("NSUserActivity.requiredUserInfoKeys") }
        set { nashiUnimplemented("NSUserActivity.requiredUserInfoKeys") }
    }

    open func becomeCurrent() {
        nashiUnimplemented("NSUserActivity.becomeCurrent()")
    }

    open func resignCurrent() {
        nashiUnimplemented("NSUserActivity.resignCurrent()")
    }

    open func invalidate() {
        nashiUnimplemented("NSUserActivity.invalidate()")
    }

    open var needsSave: Bool {
        get { nashiUnimplemented("NSUserActivity.needsSave") }
        set { nashiUnimplemented("NSUserActivity.needsSave") }
    }

    open var supportsContinuationStreams: Bool {
        get { nashiUnimplemented("NSUserActivity.supportsContinuationStreams") }
        set { nashiUnimplemented("NSUserActivity.supportsContinuationStreams") }
    }
}
